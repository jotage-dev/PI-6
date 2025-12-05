import 'package:flutter/material.dart';
import 'package:meu_erp_flutter/core/providers/auth_provider.dart';
import 'package:meu_erp_flutter/core/services/admin_inventory_service.dart';
import 'package:meu_erp_flutter/core/services/admin_product_service.dart';
import 'package:provider/provider.dart';

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  final AdminProductService _productService = AdminProductService();
  final AdminInventoryService _inventoryService = AdminInventoryService();

  final _formKey = GlobalKey<FormState>();
  String? _selectedProductId;
  final _quantityController = TextEditingController();
  final _totalCostController = TextEditingController();
  bool _isLoading = false;

  late Future<List<dynamic>> _productsFuture;
  String? _token;

  @override
  void initState() {
    super.initState();
    _token = Provider.of<AuthProvider>(context, listen: false).token;
    _productsFuture = _productService.getAllProducts();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _totalCostController.dispose();
    super.dispose();
  }

  Future<void> _saveStockEntry() async {
    if (_token == null || !_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _inventoryService.createInventoryEntry(
        token: _token!,
        productId: _selectedProductId!,
        quantity: int.parse(_quantityController.text),
        totalCost: double.parse(_totalCostController.text),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Entrada de estoque registrada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
        _formKey.currentState!.reset();
        _quantityController.clear();
        _totalCostController.clear();
        setState(() {
          _selectedProductId = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Erro: ${e.toString().replaceAll("Exception: ", "")}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão de Estoque'),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(
                child: Text('Erro ao carregar produtos: ${snapshot.error}'));
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return const Center(
                child: Text('Nenhum produto cadastrado para dar entrada.'));

          final products = snapshot.data!;

          return Center(
            child: SizedBox(
              width: 500,
              child: Card(
                elevation: 4.0,
                margin: const EdgeInsets.all(16.0),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Registrar Entrada de Estoque',
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        DropdownButtonFormField<String>(
                          value: _selectedProductId,
                          hint: const Text('Selecione um Produto *'),
                          isExpanded: true,
                          items: products.map((product) {
                            return DropdownMenuItem<String>(
                              value: product['id'] as String,
                              child: Text(product['name'] as String),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedProductId = newValue;
                            });
                          },
                          validator: (value) =>
                              (value == null) ? 'Selecione um produto' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _quantityController,
                          decoration: const InputDecoration(
                              labelText: 'Quantidade Recebida *'),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Campo obrigatório';
                            if (int.tryParse(value) == null ||
                                int.parse(value) <= 0)
                              return 'Deve ser um número positivo';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _totalCostController,
                          decoration: const InputDecoration(
                              labelText: 'Custo Total (R\$) * (ex: 15000.00)'),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Campo obrigatório';
                            if (double.tryParse(value) == null)
                              return 'Formato inválido (use . para decimal)';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _saveStockEntry,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            backgroundColor: Colors.brown,
                            foregroundColor: Colors.white,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.0),
                                )
                              : const Text('Salvar Entrada',
                                  style: TextStyle(fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
