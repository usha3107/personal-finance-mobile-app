import { Router } from 'express';
import { register, login, refreshToken, logout, getMe, updateMe, savePushToken } from '../controllers/authController';
import authenticate from '../middleware/authMiddleware';

const router = Router();

router.post('/register', register);
router.post('/login', login);
router.post('/refresh', refreshToken);
router.post('/logout', authenticate, logout);
router.get('/me', authenticate, getMe);
router.patch('/me', authenticate, updateMe);
router.post('/push-token', authenticate, savePushToken);

export default router;
