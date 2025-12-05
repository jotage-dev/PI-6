import { prisma } from "../../config/db.js";
import { Prisma } from "@prisma/client";

// --- CORREÇÃO AQUI ---
// Esta função agora busca os pedidos e envia uma resposta.
export const listAllOrders = async (req, res) => {
  try {
    const orders = await prisma.order.findMany({
      orderBy: {
        createdAt: "desc", // Pedidos mais recentes primeiro
      },
      include: {
        // Inclui o nome e email do usuário que fez o pedido
        user: {
          select: {
            id: true,
            name: true,
            email: true,
          },
        },
        // Inclui o endereço também
        shippingAddress: true,
      },
    });

    // Envia a resposta de volta
    res.status(200).json(orders);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar todos os pedidos." });
  }
};
// --- FIM DA CORREÇÃO ---

export const updateOrderStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const allowedStatus = [
      "PENDING_PAYMENT",
      "PAID",
      "SHIPPED",
      "DELIVERED",
      "CANCELLED",
    ];

    if (!status || !allowedStatus.includes(status)) {
      return res.status(400).json({
        error: "Status inválido.",
        allowed: allowedStatus,
      });
    }

    const updatedOrder = await prisma.$transaction(async (tx) => {
      const order = await tx.order.findUnique({
        where: { id: id },
        include: { items: true },
      });

      if (!order) {
        throw new Error("Pedido não encontrado.");
      }

      const updatedOrder = await tx.order.update({
        where: { id: id },
        data: { status: status },
      });

      if (status === "PAID" && order.status !== "PAID") {
        await tx.financialTransaction.create({
          data: {
            description: `Receita do Pedido #${order.id}`,
            amount: order.totalAmount,
            type: "REVENUE_SALE",
            referenceId: order.id,
            referenceType: "Order",
          },
        });
      }

      if (status === "SHIPPED" && order.status !== "SHIPPED") {
        const inventoryMovements = order.items.map((item) => ({
          productId: item.productId,
          quantity: -item.quantity,
          type: "SALE_EXIT",
        }));

        await tx.inventoryMovement.createMany({
          data: inventoryMovements,
        });
      }

      return updatedOrder;
    });

    res.status(200).json(updatedOrder);
  } catch (error) {
    console.error(error);
    if (error.message === "Pedido não encontrado.") {
      return res.status(404).json({ error: error.message });
    }
    if (error.code === "P2025" || error.code === "P2023") {
      return res.status(404).json({ error: "Pedido não encontrado." });
    }
    res.status(500).json({ error: "Erro ao atualizar o status do pedido." });
  }
};

export const getDashboardKpis = async (req, res) => {
  try {
    const [revenueResult, totalOrders, totalCustomers, pendingOrders] =
      await prisma.$transaction([
        prisma.financialTransaction.aggregate({
          _sum: { amount: true },
          where: { type: "REVENUE_SALE" },
        }),
        prisma.order.count(),
        prisma.user.count({
          where: { role: "CLIENT" },
        }),
        prisma.order.count({
          where: { status: "PENDING_PAYMENT" },
        }),
      ]);

    const totalRevenue = revenueResult._sum.amount || new Prisma.Decimal(0);

    res.status(200).json({
      totalRevenue: totalRevenue,
      totalOrders: totalOrders,
      totalCustomers: totalCustomers,
      pendingOrders: pendingOrders,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar KPIs do dashboard." });
  }
};

export const getMonthlyRevenueChart = async (req, res) => {
  try {
    const currentYear = new Date().getFullYear();

    const monthlyRevenue = await prisma.financialTransaction.groupBy({
      by: ["createdAt"],
      _sum: { amount: true },
      where: {
        type: "REVENUE_SALE",
        createdAt: {
          gte: new Date(`${currentYear}-01-01T00:00:00.000Z`),
          lte: new Date(`${currentYear}-12-31T23:59:59.999Z`),
        },
      },
      orderBy: {
        createdAt: "asc",
      },
    });

    const monthNames = [
      "Jan",
      "Fev",
      "Mar",
      "Abr",
      "Mai",
      "Jun",
      "Jul",
      "Ago",
      "Set",
      "Out",
      "Nov",
      "Dez",
    ];
    const revenueMap = new Map();
    monthNames.forEach((month) => revenueMap.set(month, 0));

    monthlyRevenue.forEach((item) => {
      const monthIndex = item.createdAt.getMonth();
      const monthName = monthNames[monthIndex];
      const total = Number(item._sum.amount);
      revenueMap.set(monthName, (revenueMap.get(monthName) || 0) + total);
    });

    const chartData = Array.from(revenueMap, ([month, revenue]) => ({
      month,
      revenue,
    }));

    res.status(200).json(chartData);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar dados do gráfico." });
  }
};

export const createInventoryEntry = async (req, res) => {
  try {
    const { productId, quantity, totalCost } = req.body;

    if (!productId || !quantity || !totalCost) {
      return res
        .status(400)
        .json({
          error: "ID do Produto, Quantidade e Custo Total são obrigatórios.",
        });
    }

    if (quantity <= 0) {
      return res.status(400).json({ error: "A quantidade deve ser positiva." });
    }

    const product = await prisma.product.findUnique({
      where: { id: productId },
    });
    if (!product) {
      return res.status(404).json({ error: "Produto não encontrado." });
    }

    const [inventoryMovement, financialTransaction] = await prisma.$transaction(
      async (tx) => {
        const unitCost = new Prisma.Decimal(totalCost).div(quantity);
        const movement = await tx.inventoryMovement.create({
          data: {
            productId: productId,
            quantity: quantity,
            type: "MANUAL_ENTRY",
            unitCost: unitCost,
          },
        });

        const transaction = await tx.financialTransaction.create({
          data: {
            description: `Compra de ${quantity}x ${product.name}`,
            amount: new Prisma.Decimal(totalCost).negated(),
            type: "SUPPLIER_COST",
            referenceId: movement.id,
            referenceType: "InventoryMovement",
          },
        });

        return [movement, transaction];
      }
    );

    res.status(201).json({ inventoryMovement, financialTransaction });
  } catch (error) {
    console.error(error);
    if (error.code === "P2023") {
      return res
        .status(400)
        .json({ error: "Formato de ID do produto inválido." });
    }
    res.status(500).json({ error: "Erro ao registrar entrada de estoque." });
  }
};

export const getInventoryLevels = async (req, res) => {
  try {
    const stockLevels = await prisma.inventoryMovement.groupBy({
      by: ["productId"],
      _sum: {
        quantity: true,
      },
    });

    const products = await prisma.product.findMany({
      where: {
        id: { in: stockLevels.map((item) => item.productId) },
      },
    });

    const inventoryReport = products.map((product) => {
      const stockInfo = stockLevels.find(
        (item) => item.productId === product.id
      );
      const currentStock = stockInfo ? stockInfo._sum.quantity || 0 : 0;

      return {
        productId: product.id,
        name: product.name,
        sku: product.sku,
        currentStock: currentStock,
      };
    });

    res.status(200).json(inventoryReport);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar níveis de estoque." });
  }
};

export const getMonthlyFinancialSummary = async (req, res) => {
  try {
    const currentYear = new Date().getFullYear();

    const transactions = await prisma.financialTransaction.findMany({
      where: {
        createdAt: {
          gte: new Date(`${currentYear}-01-01T00:00:00.000Z`),
          lte: new Date(`${currentYear}-12-31T23:59:59.999Z`),
        },
        type: {
          in: ["REVENUE_SALE", "SUPPLIER_COST"],
        },
      },
    });

    const monthNames = [
      "Jan",
      "Fev",
      "Mar",
      "Abr",
      "Mai",
      "Jun",
      "Jul",
      "Ago",
      "Set",
      "Out",
      "Nov",
      "Dez",
    ];
    const summaryMap = new Map();
    monthNames.forEach((month) => {
      summaryMap.set(month, { revenue: 0, costs: 0, profit: 0 });
    });

    transactions.forEach((item) => {
      const monthIndex = item.createdAt.getMonth();
      const monthName = monthNames[monthIndex];
      const monthData = summaryMap.get(monthName);
      const amount = Number(item.amount);

      if (item.type === "REVENUE_SALE") {
        monthData.revenue += amount;
      } else if (item.type === "SUPPLIER_COST") {
        monthData.costs += Math.abs(amount);
      }
    });

    let bestMonth = { month: "", profit: -Infinity };
    const chartData = [];

    summaryMap.forEach((data, month) => {
      data.profit = data.revenue - data.costs;
      chartData.push({ month, ...data });

      if (data.profit > bestMonth.profit) {
        bestMonth = { month, profit: data.profit };
      }
    });

    res.status(200).json({
      chartData: chartData,
      bestMonth: bestMonth,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar resumo financeiro." });
  }
};
