import { Response } from 'express';
import { z } from 'zod';
import prisma from '../utils/prisma';
import { AuthenticatedRequest } from '../middleware/authMiddleware';

const createCategorySchema = z.object({
  category_name: z.string().min(1, 'Category name is required'),
  category_type: z.enum(['income', 'expense']),
  color: z.string().min(1),
  icon: z.string().min(1),
});

const updateCategorySchema = z.object({
  category_name: z.string().min(1).optional(),
  category_type: z.enum(['income', 'expense']).optional(),
  color: z.string().min(1).optional(),
  icon: z.string().min(1).optional(),
});

export async function getCategories(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const categories = await prisma.category.findMany({
      where: { user_id: req.userId },
      orderBy: [{ is_default: 'desc' }, { category_name: 'asc' }],
    });

    res.status(200).json({ success: true, data: categories, message: 'Categories retrieved successfully' });
  } catch (error) {
    console.error('Get categories error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function createCategory(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const validation = createCategorySchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const category = await prisma.category.create({
      data: { user_id: req.userId!, ...validation.data, is_default: false },
    });

    res.status(201).json({ success: true, data: category, message: 'Category created successfully' });
  } catch (error) {
    console.error('Create category error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function updateCategory(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { categoryId } = req.params;
    const existing = await prisma.category.findFirst({ where: { id: categoryId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Category not found' });
      return;
    }

    const validation = updateCategorySchema.safeParse(req.body);
    if (!validation.success) {
      res.status(400).json({ success: false, error: 'VALIDATION_ERROR', message: validation.error.errors.map(e => e.message).join(', ') });
      return;
    }

    const category = await prisma.category.update({ where: { id: categoryId }, data: validation.data });
    res.status(200).json({ success: true, data: category, message: 'Category updated successfully' });
  } catch (error) {
    console.error('Update category error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}

export async function deleteCategory(req: AuthenticatedRequest, res: Response): Promise<void> {
  try {
    const { categoryId } = req.params;
    const existing = await prisma.category.findFirst({ where: { id: categoryId, user_id: req.userId } });
    if (!existing) {
      res.status(404).json({ success: false, error: 'NOT_FOUND', message: 'Category not found' });
      return;
    }

    if (existing.is_default) {
      res.status(400).json({ success: false, error: 'CANNOT_DELETE_DEFAULT', message: 'Cannot delete a default category' });
      return;
    }

    await prisma.category.delete({ where: { id: categoryId } });
    res.status(200).json({ success: true, data: null, message: 'Category deleted successfully' });
  } catch (error) {
    console.error('Delete category error:', error);
    res.status(500).json({ success: false, error: 'INTERNAL_ERROR', message: 'An unexpected error occurred' });
  }
}
