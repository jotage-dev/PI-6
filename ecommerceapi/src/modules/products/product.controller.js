import { prisma } from "../../config/db.js";

/*
 * @route   POST /products
 * @desc    Cadastra um novo produto (com imagem)
 * @access  Private (Admin)
 */
export const createProduct = async (req, res) => {
  try {
    const {
      name,
      description,
      price,
      sku,
      weightInGrams,
      lengthInCm,
      widthInCm,
      heightInCm,
      imageUrl, // <--- Recebe a URL da imagem
    } = req.body;

    // Validação básica
    if (!name || !description || !price || !sku) {
      return res
        .status(400)
        .json({ error: "Campos obrigatórios estão faltando." });
    }

    // Verificar se SKU já existe
    const existingSku = await prisma.product.findUnique({
      where: { sku: sku },
    });

    if (existingSku) {
      return res.status(400).json({ error: "Este SKU já está em uso." });
    }

    // Criar o produto no banco
    const newProduct = await prisma.product.create({
      data: {
        name,
        description,
        price,
        sku,
        imageUrl: imageUrl || "", // <--- Salva a URL (ou string vazia se não vier)
        weightInGrams: weightInGrams || 0,
        lengthInCm: lengthInCm || 0,
        widthInCm: widthInCm || 0,
        heightInCm: heightInCm || 0,
      },
    });

    res.status(201).json(newProduct);
  } catch (error) {
    console.error(error);
    if (
      error.code === "P2022" ||
      error.message.includes("Invalid format for decimal")
    ) {
      return res.status(400).json({ error: "Formato de preço inválido." });
    }
    res
      .status(500)
      .json({ error: "Erro ao criar produto.", details: error.message });
  }
};

/*
 * @route   GET /products
 * @desc    Lista todos os produtos
 * @access  Public
 */
export const listProducts = async (req, res) => {
  try {
    const products = await prisma.product.findMany({
      orderBy: {
        name: "asc",
      },
    });
    res.status(200).json(products);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Erro ao buscar produtos." });
  }
};

/*
 * @route   GET /products/:id
 * @desc    Busca um produto específico pelo ID
 * @access  Public
 */
export const getProductById = async (req, res) => {
  try {
    const { id } = req.params;

    const product = await prisma.product.findUnique({
      where: { id: id },
    });

    if (!product) {
      return res.status(404).json({ error: "Produto não encontrado." });
    }

    res.status(200).json(product);
  } catch (error) {
    console.error(error);
    if (error.code === "P2023") {
      return res.status(400).json({ error: "Formato de ID inválido." });
    }
    res.status(500).json({ error: "Erro ao buscar produto." });
  }
};

/*
 * @route   PUT /products/:id
 * @desc    Atualiza um produto existente (incluindo imagem)
 * @access  Private (Admin)
 */
export const updateProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const {
      name,
      description,
      price,
      sku,
      weightInGrams,
      lengthInCm,
      widthInCm,
      heightInCm,
      imageUrl, // <--- Recebe a nova URL (se houver)
    } = req.body;

    // Verifica se produto existe
    const existingProduct = await prisma.product.findUnique({
      where: { id: id },
    });

    if (!existingProduct) {
      return res.status(404).json({ error: "Produto não encontrado." });
    }

    // Se mudou o SKU, verifica se já existe
    if (sku && sku !== existingProduct.sku) {
      const existingSku = await prisma.product.findUnique({
        where: { sku: sku },
      });
      if (existingSku) {
        return res
          .status(400)
          .json({ error: "Este SKU já está em uso por outro produto." });
      }
    }

    // Atualiza o produto
    const updatedProduct = await prisma.product.update({
      where: { id: id },
      data: {
        name: name || existingProduct.name,
        description: description || existingProduct.description,
        price: price || existingProduct.price,
        sku: sku || existingProduct.sku,
        imageUrl: imageUrl || existingProduct.imageUrl, // <--- Atualiza a URL
        weightInGrams: weightInGrams || existingProduct.weightInGrams,
        lengthInCm: lengthInCm || existingProduct.lengthInCm,
        widthInCm: widthInCm || existingProduct.widthInCm,
        heightInCm: heightInCm || existingProduct.heightInCm,
      },
    });

    res.status(200).json(updatedProduct);
  } catch (error) {
    console.error(error);
    if (error.code === "P2023") {
      return res.status(400).json({ error: "Formato de ID inválido." });
    }
    res.status(500).json({ error: "Erro ao atualizar produto." });
  }
};

/*
 * @route   DELETE /products/:id
 * @desc    Deleta um produto
 * @access  Private (Admin)
 */
export const deleteProduct = async (req, res) => {
  try {
    const { id } = req.params;

    await prisma.product.delete({
      where: { id: id },
    });

    res.status(200).json({ message: "Produto deletado com sucesso." });
  } catch (error) {
    console.error(error);
    if (error.code === "P2025" || error.code === "P2023") {
      return res.status(404).json({ error: "Produto não encontrado." });
    }
    res.status(500).json({ error: "Erro ao deletar produto." });
  }
};