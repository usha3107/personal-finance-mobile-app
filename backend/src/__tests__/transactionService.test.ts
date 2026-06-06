// Mock Prisma client
jest.mock('../utils/prisma', () => {
  return {
    __esModule: true,
    default: {
      transaction: {
        findMany: jest.fn(),
      },
    },
  };
});

import prisma from '../utils/prisma';
import { calculateAccountBalance } from '../services/transactionService';

const mockFindMany = prisma.transaction.findMany as jest.MockedFunction<typeof prisma.transaction.findMany>;

describe('transactionService', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  describe('calculateAccountBalance', () => {
    const testAccountId = 'test-account-id-123';

    it('returns 0 for an account with no transactions', async () => {
      mockFindMany.mockResolvedValue([]);
      const balance = await calculateAccountBalance(testAccountId);
      expect(balance).toBe(0);
      expect(mockFindMany).toHaveBeenCalledWith({
        where: { account_id: testAccountId },
      });
    });

    it('correctly sums income transactions only', async () => {
      mockFindMany.mockResolvedValue([
        {
          id: '1', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 1000, transaction_type: 'income', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
        {
          id: '2', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 2000, transaction_type: 'income', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
      ] as any);

      const balance = await calculateAccountBalance(testAccountId);
      expect(balance).toBe(3000);
    });

    it('correctly subtracts expense transactions from income', async () => {
      mockFindMany.mockResolvedValue([
        {
          id: '1', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 500, transaction_type: 'expense', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
      ] as any);

      const balance = await calculateAccountBalance(testAccountId);
      expect(balance).toBe(-500);
    });

    it('returns correct balance with a mix of income and expense transactions', async () => {
      mockFindMany.mockResolvedValue([
        {
          id: '1', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 5000, transaction_type: 'income', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
        {
          id: '2', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 1500, transaction_type: 'expense', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
        {
          id: '3', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 3000, transaction_type: 'income', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
        {
          id: '4', user_id: 'u1', account_id: testAccountId, category_id: 'c1',
          amount: 2000, transaction_type: 'expense', description: null,
          transaction_date: new Date(), is_recurring: false, recurrence_rule: null,
          created_at: new Date(), updated_at: new Date(),
        },
      ] as any);

      const balance = await calculateAccountBalance(testAccountId);
      // income: 5000 + 3000 = 8000, expense: 1500 + 2000 = 3500, net = 4500
      expect(balance).toBe(4500);
    });
  });
});
