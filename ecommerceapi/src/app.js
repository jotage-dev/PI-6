import dotenv from "dotenv";
dotenv.config();

import express from "express";
import cors from "cors"; // <-- 1. Importar o CORS

import userRoutes from "./modules/users/user.routes.js";
import productRoutes from "./modules/products/product.routes.js";
import cartRoutes from "./modules/cart/cart.routes.js";
import addressRoutes from "./modules/address/address.routes.js";
import orderRoutes from "./modules/orders/order.routes.js";
import adminRoutes from "./modules/admin/admin.routes.js";

const app = express();
const PORT = process.env.PORT || 3000;


app.use(express.json());
app.use(cors()); 
app.get("/", (req, res) => {
  res.send("API do ERP e E-commerce modularizada no ar!");
});

app.use("/users", userRoutes);
app.use("/products", productRoutes);
app.use("/cart", cartRoutes);
app.use("/address", addressRoutes);
app.use("/orders", orderRoutes);
app.use("/admin", adminRoutes);

app.listen(PORT, () => {
  console.log(`🚀 Servidor rodando na porta ${PORT}`);
});
