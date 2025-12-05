import express from "express";
import {
  createAddress,
  listAddresses,
  deleteAddress,
} from "./address.controller.js";
import { protect } from "../../middlewares/auth.middleware.js";

const router = express.Router();

router.post("/", protect, createAddress);
router.get("/", protect, listAddresses);
router.delete("/:id", protect, deleteAddress);

export default router;
