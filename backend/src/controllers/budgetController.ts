import { Response } from 'express';
import { z } from 'zod';
import prisma from '../utils/prisma';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const createBudgetSchema = z.object({
  category_id: z.string().uuid(),
  budget_name: z.string().min(1, 'Budget name is required'),
  amount_limit: z.number().positive('Amount limit must be positive'),
  period_type: z.string().min(1),
  start_date: z.string().transform(val => new Date(val)),
  end_date: z.string().transform(val => new Date(val)),
  alert_threshold: z.number().min(0).max(100).optional().default(80),
});

const updateBudgetSchema = z.object({
  budget_name: z.string().min(1).optional(),
  amount_limit: z.number().positive().optional(),
  period_type: z.string().min(1).optional(),
  start_date: z.string().transform(val => new Date(val)).optional(),
  end_date: z.string().transform(val => new Date(val)).optional(),
  is_active: z.boolean().optional(),
  alert_threshold: z.number().min(0).max(100).optional(),
});

export async function getBudgets(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const budgets = await prisma.budget.findMany({
      where: { user_id: req.userId },
      include: {
        category: { select: { id: true, category_name: true, icon: true, color: true } },
      },
      orderBy: { created_at: 'desc' },
    });

    // Recalculate spent_amount for each budget based on actual transactions
    const budgetsWithSpent = await Promise.all(
      budgets.map(async (budget) => {
        const spentResult = await prisma.transaction.aggregate({
          where: {
            user_id: req.userId,
            category_id: budget.category_id,
            transaction_type: 'expense',
            transaction_date: {
              gte: budget.start_date,
              lte: budget.end_date,
            },
          },
          _sum: { amount: true },
        });

        const spent_amount = spentResult._sum.amount || 0;

        // Update in database if different
        if (spent_amount !== budget.spent_amount) {
          await prisma.budget.update({
            where: { id: budget.id },
            data: { spent_amount },
          });
        }

        return { ...budget, spent_amount };
      })
    );

    res.status(200).json({ success: true, data: budgetsWithSpent, message: 'Budgets retrieved successfully' });
  } catch (error) {
    console.error('Get budgets error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function getBudget(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { budgetId } = req.params;
    const budget = await prisma.budget.findFirst({
      where: { id: budgetId, user_id: req.userId },
      include: {
        category: { select: { id: true, category_name: true, icon: true, color: true } },
      },
    });

    if (!budget) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Budget not found' });
      return;
    }

    // Get transactions for this budget's category within date range
    const transactions = await prisma.transaction.findMany({
      where: {
        user_id: req.userId,
        category_id: budget.category_id,
        transaction_type: 'expense',
        transaction_date: {
          gte: budget.start_date,
          lte: budget.end_date,
        },
      },
      orderBy: { transaction_date: 'desc' },
    });

    res.status(200).json({
      success: true,
      data: { ...budget, transactions },
      message: 'Budget retrieved successfully',
    });
  } catch (error) {
    console.error('Get budget error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function createBudget(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = createBudgetSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const data = validation.data;

    // Verify category belongs to user
    const category = await prisma.category.findFirst({ where: { id: data.category_id, user_id: req.userId } });
    if (!category) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Category not found' });
      return;
    }

    // Calculate current spent amount
    const spentResult = await prisma.transaction.aggregate({
      where: {
        user_id: req.userId,
        category_id: data.category_id,
        transaction_type: 'expense',
        transaction_date: { gte: data.start_date, lte: data.end_date },
      },
      _sum: { amount: true },
    });

    const budget = await prisma.budget.create({
      data: {
        user_id: req.userId!,
        category_id: data.category_id,
        budget_name: data.budget_name,
        amount_limit: data.amount_limit,
        spent_amount: spentResult._sum.amount || 0,
        period_type: data.period_type,
        start_date: data.start_date,
        end_date: data.end_date,
        alert_threshold: data.alert_threshold,
      },
      include: {
        category: { select: { id: true, category_name: true, icon: true, color: true } },
      },
    });

    res.status(201).json({ success: true, data: budget, message: 'Budget created successfully' });
  } catch (error) {
    console.error('Create budget error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function updateBudget(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { budgetId } = req.params;
    const existing = await prisma.budget.findFirst({ where: { id: budgetId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Budget not found' });
      return;
    }

    const validation = updateBudgetSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const budget = await prisma.budget.update({
      where: { id: budgetId },
      data: validation.data,
      include: {
        category: { select: { id: true, category_name: true, icon: true, color: true } },
      },
    });

    res.status(200).json({ success: true, data: budget, message: 'Budget updated successfully' });
  } catch (error) {
    console.error('Update budget error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function deleteBudget(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { budgetId } = req.params;
    const existing = await prisma.budget.findFirst({ where: { id: budgetId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Budget not found' });
      return;
    }

    await prisma.budget.delete({ where: { id: budgetId } });
    res.status(200).json({ success: true, data: null, message: 'Budget deleted successfully' });
  } catch (error) {
    console.error('Delete budget error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}
