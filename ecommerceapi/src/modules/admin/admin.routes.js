import express from "express";
import {
  listAllOrders,
  updateOrderStatus,
  getDashboardKpis,
  getMonthlyRevenueChart,
  createInventoryEntry,
  getInventoryLevels,
  getMonthlyFinancialSummary
} from "./admin.controller.js";
import { protect, isAdmin } from "../../middlewares/auth.middleware.js";

const router = express.Router();

router.get("/orders", protect, isAdmin, listAllOrders);
router.put("/orders/:id", protect, isAdmin, updateOrderStatus);
router.get("/dashboard-kpis", protect, isAdmin, getDashboardKpis);
router.get("/monthly-revenue-chart", protect, isAdmin, getMonthlyRevenueChart);
router.post("/inventory/entry", protect, isAdmin, createInventoryEntry);
router.get('/inventory-levels', protect, isAdmin, getInventoryLevels);
router.get('/monthly-financial-summary', protect, isAdmin, getMonthlyFinancialSummary);
export default router;
