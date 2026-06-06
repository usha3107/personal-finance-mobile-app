import { Router } from 'express';
import { getGoals, getGoal, createGoal, updateGoal, deleteGoal, contributeToGoal } from '../controllers/goalController';
import authenticate from '../middleware/authMiddleware';

const router = Router();

router.use(authenticate);

router.get('/', getGoals);
router.post('/', createGoal);
router.get('/:goalId', getGoal);
router.patch('/:goalId', updateGoal);
router.delete('/:goalId', deleteGoal);
router.post('/:goalId/contribute', contributeToGoal);

export default router;
