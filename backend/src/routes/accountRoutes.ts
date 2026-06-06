import { Router } from 'express';
import { getAccounts, getAccount, createAccount, updateAccount, deleteAccount, getBalanceHistory } from '../controllers/accountController';
import authenticate from '../middleware/authMiddleware';

const router = Router();

router.use(authenticate);

router.get('/', getAccounts);
router.post('/', createAccount);
router.get('/:accountId', getAccount);
router.patch('/:accountId', updateAccount);
router.delete('/:accountId', deleteAccount);
router.get('/:accountId/balance-history', getBalanceHistory);

export default router;
