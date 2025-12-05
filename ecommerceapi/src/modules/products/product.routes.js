import express from 'express';
import {
  createProduct,
  listProducts,
  getProductById,
  updateProduct,
  deleteProduct,
} from './product.controller.js';
import { protect, isAdmin } from '../../middlewares/auth.middleware.js';

const router = express.Router();

router.post('/', protect, isAdmin, createProduct);
router.put('/:id', protect, isAdmin, updateProduct); 
router.delete('/:id', protect, isAdmin, deleteProduct); 

router.get('/', listProducts);
router.get('/:id', getProductById); 

export default router;