import { Router } from 'express';
import {
  getTransactions, getTransaction, createTransaction,
  updateTransaction, deleteTransaction, getMonthlySummary, getCategoryBreakdown,
} from '../controllers/transactionController';
import authenticate from '../middleware/authMiddleware';

const router = Router();

router.use(authenticate);

router.get('/', getTransactions);
router.post('/', createTransaction);
router.get('/summary/monthly', getMonthlySummary);
router.get('/summary/category-breakdown', getCategoryBreakdown);
router.get('/:transactionId', getTransaction);
router.patch('/:transactionId', updateTransaction);
router.delete('/:transactionId', deleteTransaction);

export default router;
