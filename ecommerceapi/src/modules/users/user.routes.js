import express from "express";
import { register, login } from "./user.controller.js";
import { protect, isAdmin } from "../../middlewares/auth.middleware.js";

const router = express.Router();

router.post("/register", register);
router.post("/login", login);

router.get("/me", protect, (req, res) => {
  res.status(200).json(req.user);
});

router.get("/admin-area", protect, isAdmin, (req, res) => {
  res.status(200).json({
    message: "Bem-vindo à área de admin!",
    user: req.user,
  });
});

export default router;
