import { prisma } from "../../config/db.js";

export const addItemToCart = async (req, res) => {
  try {
    const { productId, quantity } = req.body;
    const userId = req.user.id;

    if (!productId || !quantity || quantity <= 0) {
      return res
        .status(400)
        .json({
          error: "ID do produto e quantidade (maior que 0) são obrigatórios.",
        });
    }
    const product = await prisma.product.findUnique({
      where: { id: productId },
    });
    if (!product) {
      return res.status(404).json({ error: "Produto não encontrado." });
    }
    const cart = await prisma.cart.upsert({
      where: { userId: userId },
      update: {},
      create: { userId: userId },
    });
    const existingCartItem = await prisma.cartItem.findFirst({
      where: {
        cartId: cart.id,
        productId: productId,
      },
    });
    let updatedCartItem;
    if (existingCartItem) {
      updatedCartItem = await prisma.cartItem.update({
        where: { id: existingCartItem.id },
        data: {
          quantity: existingCartItem.quantity + quantity,
        },
      });
    } else {
      updatedCartItem = await prisma.cartItem.create({
        data: {
          cartId: cart.id,
          productId: productId,
          quantity: quantity,
        },
      });
    }
    res.status(201).json(updatedCartItem);
  } catch (error) {
    console.error(error);
    if (error.code === "P2023") {
      return res
        .status(400)
        .json({ error: "Formato de ID do produto inválido." });
    }
    res.status(500).json({ error: "Erro ao adicionar item ao carrinho." });
  }
};

export const getCart = async (req, res) => {
  try {
    const userId = req.user.id;

    const cart = await prisma.cart.findUnique({
      where: { userId: userId },
      include: {
        items: {
          include: {
            product: true,
          },
          orderBy: {
            createdAt: "asc",
          },
        },
      },
    });

    if (!cart) {
      return res.status(200).json({ items: [], totalAmount: 0 });
    }

    let totalAmount = 0;
    cart.items.forEach((item) => {
      totalAmount += Number(item.product.price) * item.quantity;
    });

    res.status(200).json({
      ...cart,
      totalAmount: totalAmount,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar o carrinho." });
  }
};

export const updateItemQuantity = async (req, res) => {
  try {
    const { itemId } = req.params;
    const { quantity } = req.body;
    const userId = req.user.id;

    if (!quantity || quantity <= 0) {
      return res
        .status(400)
        .json({ error: "Quantidade (maior que 0) é obrigatória." });
    }

    const cartItem = await prisma.cartItem.findUnique({
      where: { id: itemId },
    });

    if (!cartItem) {
      return res
        .status(404)
        .json({ error: "Item do carrinho não encontrado." });
    }

    const userCart = await prisma.cart.findUnique({
      where: { userId: userId },
    });

    if (!userCart || cartItem.cartId !== userCart.id) {
      return res
        .status(403)
        .json({
          error: "Acesso negado. Este item não pertence ao seu carrinho.",
        });
    }

    const updatedItem = await prisma.cartItem.update({
      where: { id: itemId },
      data: {
        quantity: quantity,
      },
    });

    res.status(200).json(updatedItem);
  } catch (error) {
    console.error(error);
    if (error.code === "P2023") {
      return res.status(400).json({ error: "Formato de ID do item inválido." });
    }
    res.status(500).json({ error: "Erro ao atualizar item do carrinho." });
  }
};

export const removeItemFromCart = async (req, res) => {
  try {
    const { itemId } = req.params;
    const userId = req.user.id;

    const cartItem = await prisma.cartItem.findUnique({
      where: { id: itemId },
    });

    if (!cartItem) {
      return res
        .status(404)
        .json({ error: "Item do carrinho não encontrado." });
    }

    const userCart = await prisma.cart.findUnique({
      where: { userId: userId },
    });

    if (!userCart || cartItem.cartId !== userCart.id) {
      return res
        .status(403)
        .json({
          error: "Acesso negado. Este item não pertence ao seu carrinho.",
        });
    }

    await prisma.cartItem.delete({
      where: { id: itemId },
    });

    res.status(200).json({ message: "Item removido do carrinho com sucesso." });
  } catch (error) {
    console.error(error);
    if (error.code === "P2023" || error.code === "P2025") {
      return res
        .status(404)
        .json({ error: "Item do carrinho não encontrado." });
    }
    res.status(500).json({ error: "Erro ao remover item do carrinho." });
  }
};
