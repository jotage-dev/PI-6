import { prisma } from "../../config/db.js";

export const createAddress = async (req, res) => {
  try {
    const { street, number, zipCode, city, state, type } = req.body;
    const userId = req.user.id;

    if (!street || !number || !zipCode || !city || !state) {
      return res
        .status(400)
        .json({
          error:
            "Todos os campos (rua, número, CEP, cidade, estado) são obrigatórios.",
        });
    }

    const newAddress = await prisma.address.create({
      data: {
        street,
        number,
        zipCode,
        city,
        state,
        type: type || "SHIPPING",
        userId: userId,
      },
    });

    res.status(201).json(newAddress);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao cadastrar endereço." });
  }
};

export const listAddresses = async (req, res) => {
  try {
    const userId = req.user.id;

    const addresses = await prisma.address.findMany({
      where: { userId: userId },
      orderBy: {
        createdAt: "desc",
      },
    });

    res.status(200).json(addresses);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar endereços." });
  }
};

export const deleteAddress = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const address = await prisma.address.findUnique({
      where: { id: id },
    });

    if (!address) {
      return res.status(404).json({ error: "Endereço não encontrado." });
    }

    if (address.userId !== userId) {
      return res
        .status(403)
        .json({ error: "Acesso negado. Este endereço não pertence a você." });
    }

    await prisma.address.delete({
      where: { id: id },
    });

    res.status(200).json({ message: "Endereço deletado com sucesso." });
  } catch (error) {
    console.error(error);
    if (error.code === "P2023" || error.code === "P2025") {
      return res.status(404).json({ error: "Endereço não encontrado." });
    }
    if (error.code === "P2003") {
      return res
        .status(400)
        .json({
          error:
            "Não é possível deletar este endereço, pois ele está vinculado a um pedido existente.",
        });
    }
    res.status(500).json({ error: "Erro ao deletar endereço." });
  }
};
