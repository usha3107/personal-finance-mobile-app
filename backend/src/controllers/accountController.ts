import { Response } from 'express';
import { z } from 'zod';
import prisma from '../utils/prisma';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const createAccountSchema = z.object({
  account_name: z.string().min(1, 'Account name is required'),
  account_type: z.string().min(1, 'Account type is required'),
  balance: z.number().optional().default(0),
  color: z.string().min(1),
  icon: z.string().min(1),
  is_primary: z.boolean().optional().default(false),
});

const updateAccountSchema = z.object({
  account_name: z.string().min(1).optional(),
  account_type: z.string().min(1).optional(),
  color: z.string().min(1).optional(),
  icon: z.string().min(1).optional(),
  is_primary: z.boolean().optional(),
});

export async function getAccounts(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const accounts = await prisma.account.findMany({
      where: { user_id: req.userId },
      orderBy: { created_at: 'desc' },
    });

    res.status(200).json({
      success: true,
      data: accounts,
      message: 'Accounts retrieved successfully',
    });
  } catch (error) {
    console.error('Get accounts error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function getAccount(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { accountId } = req.params;
    const account = await prisma.account.findFirst({
      where: { id: accountId, user_id: req.userId },
    });

    if (!account) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Account not found' });
      return;
    }

    res.status(200).json({ success: true, data: account, message: 'Account retrieved successfully' });
  } catch (error) {
    console.error('Get account error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function createAccount(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = createAccountSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const account = await prisma.account.create({
      data: { user_id: req.userId!, ...validation.data },
    });

    res.status(201).json({ success: true, data: account, message: 'Account created successfully' });
  } catch (error) {
    console.error('Create account error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function updateAccount(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { accountId } = req.params;
    const existing = await prisma.account.findFirst({ where: { id: accountId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Account not found' });
      return;
    }

    const validation = updateAccountSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const account = await prisma.account.update({ where: { id: accountId }, data: validation.data });
    res.status(200).json({ success: true, data: account, message: 'Account updated successfully' });
  } catch (error) {
    console.error('Update account error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function deleteAccount(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { accountId } = req.params;
    const existing = await prisma.account.findFirst({ where: { id: accountId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Account not found' });
      return;
    }

    await prisma.account.delete({ where: { id: accountId } });
    res.status(200).json({ success: true, data: null, message: 'Account deleted successfully' });
  } catch (error) {
    console.error('Delete account error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function getBalanceHistory(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { accountId } = req.params;
    const account = await prisma.account.findFirst({ where: { id: accountId, user_id: req.userId } });
    if (!account) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Account not found' });
      return;
    }

    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    const transactions = await prisma.transaction.findMany({
      where: {
        account_id: accountId,
        transaction_date: { gte: thirtyDaysAgo },
      },
      orderBy: { transaction_date: 'asc' },
    });

    // Group by date
    const dailyMap = new Map<string, { income: number; expense: number }>();
    for (const txn of transactions) {
      const dateKey = txn.transaction_date.toISOString().split('T')[0];
      const existing = dailyMap.get(dateKey) || { income: 0, expense: 0 };
      if (txn.transaction_type === 'income') {
        existing.income += txn.amount;
      } else {
        existing.expense += txn.amount;
      }
      dailyMap.set(dateKey, existing);
    }

    const history = Array.from(dailyMap.entries()).map(([date, data]) => ({
      date,
      income: data.income,
      expense: data.expense,
      net: data.income - data.expense,
    }));

    res.status(200).json({ success: true, data: history, message: 'Balance history retrieved successfully' });
  } catch (error) {
    console.error('Get balance history error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}
