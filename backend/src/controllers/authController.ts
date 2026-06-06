import { Response } from 'express';
import bcrypt from 'bcryptjs';
import { z } from 'zod';
import prisma from '../utils/prisma';
import { generateAccessToken, generateRefreshToken } from '../utils/tokenUtils';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const DEFAULT_CATEGORIES = [
  { category_name: 'Food & Dining', category_type: 'expense', icon: 'restaurant', color: '#FF6B6B' },
  { category_name: 'Transportation', category_type: 'expense', icon: 'car', color: '#4ECDC4' },
  { category_name: 'Shopping', category_type: 'expense', icon: 'shopping-bag', color: '#45B7D1' },
  { category_name: 'Entertainment', category_type: 'expense', icon: 'film', color: '#96CEB4' },
  { category_name: 'Healthcare', category_type: 'expense', icon: 'heart', color: '#FF8B94' },
  { category_name: 'Utilities', category_type: 'expense', icon: 'zap', color: '#DDA0DD' },
  { category_name: 'Salary', category_type: 'income', icon: 'briefcase', color: '#88D8A4' },
  { category_name: 'Freelance', category_type: 'income', icon: 'code', color: '#F7DC6F' },
  { category_name: 'Investment', category_type: 'income', icon: 'trending-up', color: '#82E0AA' },
];

const registerSchema = z.object({
  email: z.string().email('Invalid email format'),
  password: z.string().min(8, 'Password must be at least 8 characters'),
  full_name: z.string().min(2, 'Full name must be at least 2 characters').max(50),
  currency_code: z.string().length(3).optional(),
});

const loginSchema = z.object({
  email: z.string().email('Invalid email format'),
  password: z.string().min(1, 'Password is required'),
});

const updateProfileSchema = z.object({
  full_name: z.string().min(2).max(50).optional(),
  monthly_income: z.number().min(0).optional(),
  currency_code: z.string().length(3).optional(),
  avatar_url: z.string().url().optional(),
});

export async function register(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = registerSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: validation.error.errors.map(e => e.message).join(', '),
      });
      return;
    }

    const { email, password, full_name, currency_code } = validation.data;

    const existingUser = await prisma.user.findUnique({ where: { email } });
    if (existingUser) {
      res.status(409).json({
        success: false,
        error: 'EMAIL_EXISTS',
        message: 'An account with this email already exists',
      });
      return;
    }

    const password_hash = await bcrypt.hash(password, 12);

    const user = await prisma.user.create({
      data: {
        email,
        password_hash,
        full_name,
        currency_code: currency_code || 'INR',
      },
    });

    // Create 9 default categories for the new user
    await prisma.category.createMany({
      data: DEFAULT_CATEGORIES.map(cat => ({
        user_id: user.id,
        ...cat,
        is_default: true,
      })),
    });

    const access_token = generateAccessToken(user.id);
    const refresh_token = generateRefreshToken();

    // Store refresh token with 7-day expiry
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 7);

    await prisma.refreshToken.create({
      data: {
        user_id: user.id,
        token: refresh_token,
        expires_at: expiresAt,
      },
    });

    res.status(201).json({
      success: true,
      data: {
        user: {
          id: user.id,
          email: user.email,
          full_name: user.full_name,
          currency_code: user.currency_code,
        },
        access_token,
        refresh_token,
      },
      message: 'Registration successful',
    });
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred during registration',
    });
  }
}

export async function login(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = loginSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: validation.error.errors.map(e => e.message).join(', '),
      });
      return;
    }

    const { email, password } = validation.data;

    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) {
      res.status(401).json({
        success: false,
        error: 'INVALID_CREDENTIALS',
        message: 'Invalid email or password',
      });
      return;
    }

    const isPasswordValid = await bcrypt.compare(password, user.password_hash);
    if (!isPasswordValid) {
      res.status(401).json({
        success: false,
        error: 'INVALID_CREDENTIALS',
        message: 'Invalid email or password',
      });
      return;
    }

    const access_token = generateAccessToken(user.id);
    const refresh_token = generateRefreshToken();

    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 7);

    await prisma.refreshToken.create({
      data: {
        user_id: user.id,
        token: refresh_token,
        expires_at: expiresAt,
      },
    });

    res.status(200).json({
      success: true,
      data: {
        user: {
          id: user.id,
          email: user.email,
          full_name: user.full_name,
          currency_code: user.currency_code,
        },
        access_token,
        refresh_token,
      },
      message: 'Login successful',
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred during login',
    });
  }
}

export async function refreshToken(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { refresh_token } = req.body;

    if (!refresh_token) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: 'Refresh token is required',
      });
      return;
    }

    const storedToken = await prisma.refreshToken.findUnique({
      where: { token: refresh_token },
      include: { user: true },
    });

    if (!storedToken || storedToken.expires_at < new Date()) {
      if (storedToken) {
        await prisma.refreshToken.delete({ where: { id: storedToken.id } });
      }
      res.status(401).json({
        success: false,
        error: 'INVALID_TOKEN',
        message: 'Invalid or expired refresh token',
      });
      return;
    }

    // Delete old refresh token
    await prisma.refreshToken.delete({ where: { id: storedToken.id } });

    // Generate new tokens
    const newAccessToken = generateAccessToken(storedToken.user_id);
    const newRefreshToken = generateRefreshToken();

    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 7);

    await prisma.refreshToken.create({
      data: {
        user_id: storedToken.user_id,
        token: newRefreshToken,
        expires_at: expiresAt,
      },
    });

    res.status(200).json({
      success: true,
      data: {
        access_token: newAccessToken,
        refresh_token: newRefreshToken,
      },
      message: 'Token refreshed successfully',
    });
  } catch (error) {
    console.error('Token refresh error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred during token refresh',
    });
  }
}

export async function logout(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { refresh_token } = req.body;

    if (refresh_token) {
      await prisma.refreshToken.deleteMany({
        where: {
          token: refresh_token,
          user_id: req.userId,
        },
      });
    }

    res.status(200).json({
      success: true,
      data: null,
      message: 'Logged out successfully',
    });
  } catch (error) {
    console.error('Logout error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred during logout',
    });
  }
}

export async function getMe(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.userId },
      select: {
        id: true,
        email: true,
        full_name: true,
        avatar_url: true,
        currency_code: true,
        monthly_income: true,
        is_verified: true,
        created_at: true,
        updated_at: true,
      },
    });

    if (!user) {
      res.status(404).json({
        success: false,
        error: 'NOT_FOUND',
        message: 'User not found',
      });
      return;
    }

    res.status(200).json({
      success: true,
      data: user,
      message: 'User profile retrieved successfully',
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function updateMe(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = updateProfileSchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: validation.error.errors.map(e => e.message).join(', '),
      });
      return;
    }

    const user = await prisma.user.update({
      where: { id: req.userId },
      data: validation.data,
      select: {
        id: true,
        email: true,
        full_name: true,
        avatar_url: true,
        currency_code: true,
        monthly_income: true,
        is_verified: true,
        created_at: true,
        updated_at: true,
      },
    });

    res.status(200).json({
      success: true,
      data: user,
      message: 'Profile updated successfully',
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}

export async function savePushToken(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { push_token } = req.body;

    if (!push_token || typeof push_token !== 'string') {
      res.status(400).json({
        success: false,
        error: 'VALIDATION_ERROR',
        message: 'push_token is required and must be a string',
      });
      return;
    }

    await prisma.user.update({
      where: { id: req.userId },
      data: { push_token },
    });

    res.status(200).json({
      success: true,
      data: null,
      message: 'Push token saved successfully',
    });
  } catch (error) {
    console.error('Save push token error:', error);
    res.status(500).json({
      success: false,
      error: 'INTERNAL_ERROR',
      message: 'An unexpected error occurred',
    });
  }
}
