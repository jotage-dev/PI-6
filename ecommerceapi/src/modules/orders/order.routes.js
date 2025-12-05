
import express from "express";
import { createOrder, listOrders, getOrderById } from "./order.controller.js";
import { protect } from "../../middlewares/auth.middleware.js";

const router = express.Router();

router.post("/", protect, createOrder);

router.get("/", protect, listOrders);
router.get("/:id", protect, getOrderById);

export default router;
