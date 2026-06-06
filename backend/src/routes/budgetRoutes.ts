import { Router } from 'express';
import { getBudgets, getBudget, createBudget, updateBudget, deleteBudget } from '../controllers/budgetController';
import authenticate from '../middleware/authMiddleware';

const router = Router();

router.use(authenticate);

router.get('/', getBudgets);
router.post('/', createBudget);
router.get('/:budgetId', getBudget);
router.patch('/:budgetId', updateBudget);
router.delete('/:budgetId', deleteBudget);

export default router;
