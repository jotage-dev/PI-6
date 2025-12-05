
import express from 'express';
import { addItemToCart, getCart,updateItemQuantity, removeItemFromCart} from './cart.controller.js';
import { protect } from '../../middlewares/auth.middleware.js';

const router = express.Router();

router.post('/', protect, addItemToCart);
router.get('/', protect, getCart); 
router.put('/:itemId', protect, updateItemQuantity);
router.delete('/:itemId', protect, removeItemFromCart); 


export default router;