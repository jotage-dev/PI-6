import 'package:flutter/material.dart';
import 'package:meu_erp_flutter/core/providers/auth_provider.dart';
import 'package:meu_erp_flutter/core/services/admin_product_service.dart';
import 'package:provider/provider.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  final AdminProductService _productService = AdminProductService();
  late Future<List<dynamic>> _productsFuture;
  String? _token;

  @override
  void initState() {
    super.initState();
    _token = Provider.of<AuthProvider>(context, listen: false).token;
    _refreshProducts();
  }

  void _refreshProducts() {
    setState(() {
      _productsFuture = _productService.getAllProducts();
    });
  }

  // Criar produto
  Future<void> _showCreateProductDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final skuController = TextEditingController();
    final imageController = TextEditingController();

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Adicionar Novo Produto'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nome *'),
                      validator: (v) => v!.isEmpty ? 'Obrigatório' : null),
                  TextFormField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Descrição *')),
                  TextFormField(
                      controller: priceController,
                      decoration: const InputDecoration(labelText: 'Preço *'),
                      keyboardType: TextInputType.number),
                  TextFormField(
                      controller: skuController,
                      decoration: const InputDecoration(labelText: 'SKU *')),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      labelText: 'URL da Imagem',
                      hintText: 'http://exemplo.com/foto.jpg',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.image),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                child: const Text('Cancelar'),
                onPressed: () => Navigator.pop(dialogContext)),
            ElevatedButton(
              child: const Text('Salvar'),
              onPressed: () async {
                if (_token == null || !formKey.currentState!.validate()) return;

                final productData = {
                  'name': nameController.text,
                  'description': descriptionController.text,
                  'price': double.parse(priceController.text),
                  'sku': skuController.text,
                  'imageUrl': imageController.text,
                  'weightInGrams': 0,
                  'lengthInCm': 0,
                  'widthInCm': 0,
                  'heightInCm': 0,
                };

                try {
                  await _productService.createProduct(_token!, productData);
                  if (mounted) Navigator.pop(dialogContext);
                  _refreshProducts();
                } catch (e) {}
              },
            ),
          ],
        );
      },
    );
  }

  // Editar produto
  Future<void> _showEditProductDialog(Map<String, dynamic> product) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: product['name']);
    final descriptionController =
        TextEditingController(text: product['description']);
    final priceController =
        TextEditingController(text: product['price'].toString());
    final skuController = TextEditingController(text: product['sku']);
    final imageController =
        TextEditingController(text: product['imageUrl'] ?? '');

    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Editar ${product['name']}'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nome *')),
                  TextFormField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Descrição *')),
                  TextFormField(
                      controller: priceController,
                      decoration: const InputDecoration(labelText: 'Preço *')),
                  TextFormField(
                      controller: skuController,
                      decoration: const InputDecoration(labelText: 'SKU *')),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      labelText: 'URL da Imagem',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.image),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                child: const Text('Cancelar'),
                onPressed: () => Navigator.pop(dialogContext)),
            ElevatedButton(
              child: const Text('Salvar Alterações'),
              onPressed: () async {
                if (_token == null) return;

                final productData = {
                  'name': nameController.text,
                  'description': descriptionController.text,
                  'price': double.parse(priceController.text),
                  'sku': skuController.text,
                  'imageUrl': imageController.text,
                };

                try {
                  await _productService.updateProduct(
                      _token!, product['id'], productData);
                  if (mounted) Navigator.pop(dialogContext);
                  _refreshProducts();
                } catch (e) {}
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão de Produtos'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
              icon: const Icon(Icons.add_circle),
              onPressed: _showCreateProductDialog),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return const Center(child: Text('Nenhum produto.'));

          final products = snapshot.data!;
          return SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Nome')),
                DataColumn(label: Text('Preço')),
                DataColumn(label: Text('Ações'))
              ],
              rows: products.map((product) {
                final price = double.parse(product['price'].toString());
                return DataRow(cells: [
                  DataCell(Text(product['name'])),
                  DataCell(Text(price.toString())),
                  DataCell(Row(children: [
                    IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditProductDialog(product)),
                  ])),
                ]);
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
