import jwt from "jsonwebtoken";
import { prisma } from "../config/db.js";

export const protect = async (req, res, next) => {
  let token;
  const authHeader = req.headers.authorization;

  if (authHeader && authHeader.startsWith("Bearer ")) {
    try {
      token = authHeader.split(" ")[1];
      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      req.user = await prisma.user.findUnique({
        where: { id: decoded.userId },
        select: {
          id: true,
          email: true,
          name: true,
          role: true,
        },
      });
      if (!req.user) {
        return res.status(401).json({ error: "Usuário não encontrado." });
      }
      next();
    } catch (error) {
      console.error(error);
      if (error.name === "TokenExpiredError") {
        return res.status(401).json({ error: "Token expirou." });
      }
      return res.status(401).json({ error: "Não autorizado, token inválido." });
    }
  }

  if (!token) {
    return res.status(401).json({ error: "Não autorizado, sem token." });
  }
};

/*
 * @desc Middleware para verificar permissão de ADMIN (AUTORIZAÇÃO)
 * Este middleware DEVE rodar DEPOIS do 'protect'
 */
export const isAdmin = (req, res, next) => {
  if (req.user && req.user.role === "ADMIN") {
    next();
  } else {
    res
      .status(403)
      .json({ error: "Acesso negado. Requer permissão de Administrador." });
  }
};
