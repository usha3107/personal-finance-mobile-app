import { Response } from 'express';
import { z } from 'zod';
import prisma from '../utils/prisma';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const createGoalSchema = z.object({
  goal_name: z.string().min(1, 'Goal name is required'),
  target_amount: z.number().positive('Target amount must be positive'),
  target_date: z.string().transform(val => new Date(val)),
  goal_color: z.string().min(1),
  goal_icon: z.string().min(1),
});

const updateGoalSchema = z.object({
  goal_name: z.string().min(1).optional(),
  target_amount: z.number().positive().optional(),
  target_date: z.string().transform(val => new Date(val)).optional(),
  goal_color: z.string().min(1).optional(),
  goal_icon: z.string().min(1).optional(),
  is_completed: z.boolean().optional(),
});

const contributeSchema = z.object({
  amount: z.number().positive('Contribution amount must be positive'),
});

export async function getGoals(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const goals = await prisma.financialGoal.findMany({
      where: { user_id: req.userId },
      orderBy: { created_at: 'desc' },
    });

    res.status(200).json({ success: true, data: goals, message: 'Goals retrieved successfully' });
  } catch (error) {
    console.error('Get goals error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function getGoal(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { goalId } = req.params;
    const goal = await prisma.financialGoal.findFirst({
      where: { id: goalId, user_id: req.userId },
    });

    if (!goal) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Goal not found' });
      return;
    }

    res.status(200).json({ success: true, data: goal, message: 'Goal retrieved successfully' });
  } catch (error) {
    console.error('Get goal error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function createGoal(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = createGoalSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const goal = await prisma.financialGoal.create({
      data: { user_id: req.userId!, ...validation.data },
    });

    res.status(201).json({ success: true, data: goal, message: 'Goal created successfully' });
  } catch (error) {
    console.error('Create goal error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function updateGoal(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { goalId } = req.params;
    const existing = await prisma.financialGoal.findFirst({ where: { id: goalId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Goal not found' });
      return;
    }

    const validation = updateGoalSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const goal = await prisma.financialGoal.update({ where: { id: goalId }, data: validation.data });
    res.status(200).json({ success: true, data: goal, message: 'Goal updated successfully' });
  } catch (error) {
    console.error('Update goal error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function deleteGoal(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { goalId } = req.params;
    const existing = await prisma.financialGoal.findFirst({ where: { id: goalId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Goal not found' });
      return;
    }

    await prisma.financialGoal.delete({ where: { id: goalId } });
    res.status(200).json({ success: true, data: null, message: 'Goal deleted successfully' });
  } catch (error) {
    console.error('Delete goal error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function contributeToGoal(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { goalId } = req.params;
    const existing = await prisma.financialGoal.findFirst({ where: { id: goalId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Goal not found' });
      return;
    }

    const validation = contributeSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const newSavedAmount = existing.saved_amount + validation.data.amount;
    const isCompleted = newSavedAmount >= existing.target_amount;

    const goal = await prisma.financialGoal.update({
      where: { id: goalId },
      data: {
        saved_amount: newSavedAmount,
        is_completed: isCompleted,
      },
    });

    res.status(200).json({ success: true, data: goal, message: 'Contribution added successfully' });
  } catch (error) {
    console.error('Contribute to goal error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}
