import { prisma } from "../../config/db.js";

// ==========================================
// ÁREA DO CLIENTE
// ==========================================

export const createOrder = async (req, res) => {
  try {
    const userId = req.user.id;
    const { shippingAddressId, shippingFee } = req.body;

    if (!shippingAddressId || shippingFee === undefined) {
      return res
        .status(400)
        .json({ error: "ID do endereço e taxa de frete são obrigatórios." });
    }

    const cart = await prisma.cart.findUnique({
      where: { userId: userId },
      include: { items: { include: { product: true } } },
    });

    if (!cart || cart.items.length === 0) {
      return res.status(400).json({ error: "Seu carrinho está vazio." });
    }

    const address = await prisma.address.findUnique({ where: { id: shippingAddressId } });

    if (!address || address.userId !== userId) {
      return res.status(403).json({ error: "Endereço inválido." });
    }

    let itemsTotal = 0;
    cart.items.forEach((item) => {
      itemsTotal += Number(item.product.price) * item.quantity;
    });

    const totalAmount = itemsTotal + Number(shippingFee);

    const newOrder = await prisma.$transaction(async (tx) => {
      const order = await tx.order.create({
        data: {
          userId: userId,
          shippingAddressId: shippingAddressId,
          shippingFee: shippingFee,
          totalAmount: totalAmount,
          status: "PENDING_PAYMENT",
        },
      });

      const orderItemsData = cart.items.map((item) => ({
        orderId: order.id,
        productId: item.productId,
        quantity: item.quantity,
        priceAtTimeOfPurchase: item.product.price,
      }));

      await tx.orderItem.createMany({ data: orderItemsData });
      await tx.cartItem.deleteMany({ where: { cartId: cart.id } });

      return order;
    });

    const orderDetails = await prisma.order.findUnique({
      where: { id: newOrder.id },
      include: { items: { include: { product: true } } },
    });

    res.status(201).json(orderDetails);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao criar o pedido." });
  }
};

export const listOrders = async (req, res) => {
  try {
    const userId = req.user.id;

    const orders = await prisma.order.findMany({
      where: { userId: userId },
      include: {
        shippingAddress: true,
        // --- A CORREÇÃO ESTÁ AQUI ---
        items: {
          include: {
            product: true, // Inclui os detalhes do produto (nome, imagem)
          },
        },
        // ----------------------------
      },
      orderBy: {
        createdAt: "desc",
      },
    });

    res.status(200).json(orders);
  } catch (error) {
    console.error(error); // Bom para debug
    res.status(500).json({ error: "Erro ao buscar pedidos." });
  }
};

export const getOrderById = async (req, res) => {
  try {
    const { id } = req.params;
    const userId = req.user.id;

    const order = await prisma.order.findUnique({
      where: { id: id },
      include: { items: { include: { product: true } }, shippingAddress: true },
    });

    if (!order) return res.status(404).json({ error: "Pedido não encontrado." });
    if (order.userId !== userId) return res.status(403).json({ error: "Acesso negado." });

    res.status(200).json(order);
  } catch (error) {
    res.status(500).json({ error: "Erro ao buscar o pedido." });
  }
};

// ==========================================
// ÁREA DO ADMIN (VERSÃO DEBUG / DIAGNÓSTICO)
// ==========================================

export const listAllOrders = async (req, res) => {
  try {
    const orders = await prisma.order.findMany({
      include: {
        user: { select: { name: true, email: true } },
        shippingAddress: true,
      },
      orderBy: { createdAt: "desc" },
    });
    res.status(200).json(orders);
  } catch (error) {
    res.status(500).json({ error: "Erro ao buscar todos os pedidos." });
  }
};

/*
 * @route   PUT /orders/:id/status
 */
export const updateOrderStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body; 

    console.log(`\n--- INICIANDO ATUALIZAÇÃO PEDIDO ${id} ---`);
    console.log(`1. Recebido status novo: "${status}"`);

    // 1. Busca pedido atual
    const currentOrder = await prisma.order.findUnique({
      where: { id },
      include: { items: true },
    });

    if (!currentOrder) {
      console.log("ERRO: Pedido não encontrado.");
      return res.status(404).json({ error: "Pedido não encontrado." });
    }

    console.log(`2. Status atual no banco: "${currentOrder.status}"`);

    // Usamos Transação
    await prisma.$transaction(async (tx) => {
      
      // --- LOGICA FINANCEIRA ---
      
      // Teste PAID
      if (status === 'PAID' && currentOrder.status !== 'PAID' && currentOrder.status !== 'SHIPPED') {
        console.log(">>> ENTROU NA LOGICA FINANCEIRA: RECEITA (PAID)");
        await tx.financialTransaction.create({
          data: {
            description: `Receita Pedido #${currentOrder.id.substring(0, 8)}`,
            amount: currentOrder.totalAmount, 
            type: "REVENUE_SALE",
            referenceId: currentOrder.id,
            referenceType: "Order",
          },
        });
      } else {
        console.log(`--- Não entrou no IF de Receita (PAID). Condição: ${status === 'PAID'} && ${currentOrder.status !== 'PAID'}`);
      }

      // Teste CANCELLED (Estorno)
      if (status === 'CANCELLED' && (currentOrder.status === 'PAID' || currentOrder.status === 'SHIPPED')) {
        console.log(">>> ENTROU NA LOGICA FINANCEIRA: ESTORNO (CANCELLED)");
        await tx.financialTransaction.create({
          data: {
            description: `Estorno Pedido #${currentOrder.id.substring(0,8)}`,
            amount: Number(currentOrder.totalAmount) * -1, 
            type: "REVENUE_SALE",
            referenceId: currentOrder.id,
            referenceType: "Order",
          },
        });
      }

      // --- LOGICA DE ESTOQUE ---

      // Teste SHIPPED (Baixa)
      if (status === "SHIPPED" && currentOrder.status !== "SHIPPED") {
        console.log(">>> ENTROU NA LOGICA DE ESTOQUE: BAIXA (SHIPPED)");
        for (const item of currentOrder.items) {
          await tx.inventoryMovement.create({
            data: {
              productId: item.productId,
              quantity: -item.quantity, 
              type: "SALE_EXIT",
              unitCost: item.priceAtTimeOfPurchase,
            },
          });
          console.log(`Item ${item.productId}: Baixado ${item.quantity}`);
        }
      } else {
        console.log(`--- Não entrou no IF de Estoque (SHIPPED). Condição: ${status === 'SHIPPED'} && ${currentOrder.status !== 'SHIPPED'}`);
      }

      // Teste Devolução (CANCELLED após SHIPPED)
      if (status === "CANCELLED" && currentOrder.status === "SHIPPED") {
        console.log(">>> ENTROU NA LOGICA DE ESTOQUE: DEVOLUÇÃO (CANCELLED)");
        for (const item of currentOrder.items) {
          await tx.inventoryMovement.create({
            data: {
              productId: item.productId,
              quantity: item.quantity, 
              type: "ADJUSTMENT",
            },
          });
        }
      }

      // 3. Atualiza o status
      await tx.order.update({
        where: { id },
        data: { status },
      });
      console.log(`3. Status do pedido atualizado no banco para ${status}`);
    });

    console.log(`--- FIM DA OPERAÇÃO ---\n`);
    res.status(200).json({ message: "Atualizado com sucesso." });

  } catch (error) {
    console.error("ERRO NO CATCH:", error);
    res.status(500).json({ error: "Erro ao atualizar pedido." });
  }
};