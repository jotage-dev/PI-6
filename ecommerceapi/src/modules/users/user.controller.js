import { prisma } from "../../config/db.js";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";

export const register = async (req, res) => {
  try {
    const { name, email, password } = req.body;

    if (!name || !email || !password) {
      return res
        .status(400)
        .json({ error: "Por favor, preencha todos os campos." });
    }

    const existingUser = await prisma.user.findUnique({
      where: { email: email },
    });

    if (existingUser) {
      return res.status(400).json({ error: "Este e-mail já está em uso." });
    }

    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(password, salt);

    const newUser = await prisma.user.create({
      data: {
        name: name,
        email: email,
        passwordHash: passwordHash,
      },
    });

    const userResponse = { ...newUser };
    delete userResponse.passwordHash;

    res.status(201).json(userResponse);
  } catch (error) {
    console.error(error);
    res
      .status(500)
      .json({ error: "Erro ao registrar usuário.", details: error.message });
  }
};

export const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res
        .status(400)
        .json({ error: "Por favor, forneça e-mail e senha." });
    }

    const user = await prisma.user.findUnique({
      where: { email: email },
    });

    if (!user) {
      return res.status(401).json({ error: "Credenciais inválidas." });
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);

    if (!isMatch) {
      return res.status(401).json({ error: "Credenciais inválidas." });
    }

    const payload = {
      userId: user.id,
      role: user.role,
    };

    const token = jwt.sign(payload, process.env.JWT_SECRET, {
      expiresIn: "7d",
    });

    const userResponse = { ...user };
    delete userResponse.passwordHash;

    res.status(200).json({
      token: token,
      user: userResponse,
    });
  } catch (error) {
    console.error(error);
    res
      .status(500)
      .json({ error: "Erro ao fazer login.", details: error.message });
  }
};
