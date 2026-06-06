import { Response } from 'express';
import { z } from 'zod';
import prisma from '../utils/prisma';
import { AuthenticatedRequest } from '../middleware/authMiddleware';
import { calculateAccountBalance, updateAccountBalance } from '../services/transactionService';

const createTransactionSchema = z.object({
  account_id: z.string().uuid(),
  category_id: z.string().uuid(),
  amount: z.number().positive('Amount must be positive'),
  transaction_type: z.enum(['income', 'expense'], {
    errorMap: () => ({ message: 'transaction_type must be either "income" or "expense"' }),
  }),
  description: z.string().optional(),
  transaction_date: z.string().transform(val => new Date(val)),
  is_recurring: z.boolean().optional().default(false),
  recurrence_rule: z.string().optional(),
});

const updateTransactionSchema = z.object({
  account_id: z.string().uuid().optional(),
  category_id: z.string().uuid().optional(),
  amount: z.number().positive('Amount must be positive').optional(),
  transaction_type: z.enum(['income', 'expense'], {
    errorMap: () => ({ message: 'transaction_type must be either "income" or "expense"' }),
  }).optional(),
  description: z.string().optional(),
  transaction_date: z.string().transform(val => new Date(val)).optional(),
  is_recurring: z.boolean().optional(),
  recurrence_rule: z.string().optional(),
});

export async function getTransactions(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const {
      account_id,
      category_id,
      transaction_type,
      start_date,
      end_date,
      page = '1',
      limit = '20',
    } = req.query;

    const pageNum = parseInt(page as string, 10);
    const limitNum = parseInt(limit as string, 10);
    const skip = (pageNum - 1) * limitNum;

    const where: any = { user_id: req.userId };

    if (account_id) where.account_id = account_id as string;
    if (category_id) where.category_id = category_id as string;
    if (transaction_type) where.transaction_type = transaction_type as string;
    if (start_date || end_date) {
      where.transaction_date = {};
      if (start_date) where.transaction_date.gte = new Date(start_date as string);
      if (end_date) where.transaction_date.lte = new Date(end_date as string);
    }

    const [transactions, total] = await Promise.all([
      prisma.transaction.findMany({
        where,
        include: {
          account: { select: { id: true, account_name: true, icon: true, color: true } },
          category: { select: { id: true, category_name: true, icon: true, color: true, category_type: true } },
        },
        orderBy: { transaction_date: 'desc' },
        skip,
        take: limitNum,
      }),
      prisma.transaction.count({ where }),
    ]);

    res.status(200).json({
      success: true,
      data: {
        transactions,
        pagination: {
          page: pageNum,
          limit: limitNum,
          total,
          total_pages: Math.ceil(total / limitNum),
        },
      },
      message: 'Transactions retrieved successfully',
    });
  } catch (error) {
    console.error('Get transactions error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function getTransaction(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { transactionId } = req.params;

    const transaction = await prisma.transaction.findFirst({
      where: { id: transactionId, user_id: req.userId },
      include: {
        account: { select: { id: true, account_name: true, icon: true, color: true } },
        category: { select: { id: true, category_name: true, icon: true, color: true, category_type: true } },
      },
    });

    if (!transaction) {
      res.status(404).json({
        success: false,
        error: 'NOT_FOUND',
        message: 'Transaction not found',
      });
      return;
    }

    res.status(200).json({
      success: true,
      data: transaction,
      message: 'Transaction retrieved successfully',
    });
  } catch (error) {
    console.error('Get transaction error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function createTransaction(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = createTransactionSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: validation.error.errors.map(e => e.message).join(', '),
      });
      return;
    }

    const data = validation.data;

    // Verify account belongs to user
    const account = await prisma.account.findFirst({
      where: { id: data.account_id, user_id: req.userId },
    });
    if (!account) {
      res.status(404).json({
        success: false,
        error: 'NOT_FOUND',
        message: 'Account not found',
      });
      return;
    }

    // Verify category belongs to user
    const category = await prisma.category.findFirst({
      where: { id: data.category_id, user_id: req.userId },
    });
    if (!category) {
      res.status(404).json({
        success: false,
        error: 'NOT_FOUND',
        message: 'Category not found',
      });
      return;
    }

    const transaction = await prisma.transaction.create({
      data: {
        user_id: req.userId!,
        account_id: data.account_id,
        category_id: data.category_id,
        amount: data.amount,
        transaction_type: data.transaction_type,
        description: data.description,
        transaction_date: data.transaction_date,
        is_recurring: data.is_recurring,
        recurrence_rule: data.recurrence_rule,
      },
      include: {
        account: { select: { id: true, account_name: true, icon: true, color: true } },
        category: { select: { id: true, category_name: true, icon: true, color: true, category_type: true } },
      },
    });

    // Update account balance
    await updateAccountBalance(data.account_id);

    // Update budget spent_amount if expense
    if (data.transaction_type === 'expense') {
      const activeBudgets = await prisma.budget.findMany({
        where: {
          user_id: req.userId,
          category_id: data.category_id,
          is_active: true,
          start_date: { lte: data.transaction_date },
          end_date: { gte: data.transaction_date },
        },
      });

      for (const budget of activeBudgets) {
        await prisma.budget.update({
          where: { id: budget.id },
          data: { spent_amount: { increment: data.amount } },
        });
      }
    }

    res.status(201).json({
      success: true,
      data: transaction,
      message: 'Transaction created successfully',
    });
  } catch (error) {
    console.error('Create transaction error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function updateTransaction(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { transactionId } = req.params;

    const existingTransaction = await prisma.transaction.findFirst({
      where: { id: transactionId, user_id: req.userId },
    });

    if (!existingTransaction) {
      res.status(404).json({
        success: false,
        error: 'NOT_FOUND',
        message: 'Transaction not found',
      });
      return;
    }

    const validation = updateTransactionSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: validation.error.errors.map(e => e.message).join(', '),
      });
      return;
    }

    const transaction = await prisma.transaction.update({
      where: { id: transactionId },
      data: validation.data,
      include: {
        account: { select: { id: true, account_name: true, icon: true, color: true } },
        category: { select: { id: true, category_name: true, icon: true, color: true, category_type: true } },
      },
    });

    // Recalculate account balance(s)
    await updateAccountBalance(transaction.account_id);
    if (existingTransaction.account_id !== transaction.account_id) {
      await updateAccountBalance(existingTransaction.account_id);
    }

    res.status(200).json({
      success: true,
      data: transaction,
      message: 'Transaction updated successfully',
    });
  } catch (error) {
    console.error('Update transaction error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function deleteTransaction(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { transactionId } = req.params;

    const transaction = await prisma.transaction.findFirst({
      where: { id: transactionId, user_id: req.userId },
    });

    if (!transaction) {
      res.status(404).json({
        success: false,
        error: 'NOT_FOUND',
        message: 'Transaction not found',
      });
      return;
    }

    await prisma.transaction.delete({ where: { id: transactionId } });

    // Recalculate account balance
    await updateAccountBalance(transaction.account_id);

    res.status(200).json({
      success: true,
      data: null,
      message: 'Transaction deleted successfully',
    });
  } catch (error) {
    console.error('Delete transaction error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function getMonthlySummary(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { month } = req.query; // format: YYYY-MM

    if (!month || typeof month !== 'string' || !/^\d{4}-\d{2}$/.test(month)) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: 'month query parameter is required in YYYY-MM format',
      });
      return;
    }

    const [year, mon] = month.split('-').map(Number);
    const startDate = new Date(year, mon - 1, 1);
    const endDate = new Date(year, mon, 0, 23, 59, 59, 999);

    const transactions = await prisma.transaction.findMany({
      where: {
        user_id: req.userId,
        transaction_date: {
          gte: startDate,
          lte: endDate,
        },
      },
    });

    let total_income = 0;
    let total_expense = 0;

    for (const txn of transactions) {
      if (txn.transaction_type === 'income') {
        total_income += txn.amount;
      } else if (txn.transaction_type === 'expense') {
        total_expense += txn.amount;
      }
    }

    res.status(200).json({
      success: true,
      data: {
        total_income,
        total_expense,
        net_savings: total_income - total_expense,
      },
      message: 'Monthly summary retrieved successfully',
    });
  } catch (error) {
    console.error('Get monthly summary error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function getCategoryBreakdown(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { start_date, end_date } = req.query;

    if (!start_date || !end_date) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: 'start_date and end_date query parameters are required',
      });
      return;
    }

    const transactions = await prisma.transaction.findMany({
      where: {
        user_id: req.userId,
        transaction_type: 'expense',
        transaction_date: {
          gte: new Date(start_date as string),
          lte: new Date(end_date as string),
        },
      },
      include: {
        category: {
          select: {
            id: true,
            category_name: true,
            color: true,
            icon: true,
          },
        },
      },
    });

    const categoryMap = new Map<string, { category_id: string; category_name: string; total: number; color: string; icon: string }>();

    for (const txn of transactions) {
      const existing = categoryMap.get(txn.category_id);
      if (existing) {
        existing.total += txn.amount;
      } else {
        categoryMap.set(txn.category_id, {
          category_id: txn.category_id,
          category_name: txn.category.category_name,
          total: txn.amount,
          color: txn.category.color,
          icon: txn.category.icon,
        });
      }
    }

    res.status(200).json({
      success: true,
      data: Array.from(categoryMap.values()),
      message: 'Category breakdown retrieved successfully',
    });
  } catch (error) {
    console.error('Get category breakdown error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}
