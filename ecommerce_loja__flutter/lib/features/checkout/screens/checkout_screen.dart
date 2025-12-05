import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_auth_provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_cart_provider.dart';
import 'package:ecommerce_loja__flutter/core/services/store_address_service.dart';
import 'package:ecommerce_loja__flutter/core/services/store_order_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final StoreAddressService _addressService = StoreAddressService();
  final StoreOrderService _orderService = StoreOrderService();

  // Controladores para novo endereço
  final _streetController = TextEditingController();
  final _numberController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();

  List<dynamic> _addresses = [];
  String? _selectedAddressId;
  bool _isLoading = true;
  bool _isCreatingOrder = false;
  bool _showAddressForm = false;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final token = Provider.of<StoreAuthProvider>(context, listen: false).token;
    if (token != null) {
      try {
        final data = await _addressService.getAddresses(token);
        setState(() {
          _addresses = data;
          if (data.isNotEmpty) _selectedAddressId = data[0]['id'];
          _isLoading = false;
          if (data.isEmpty) _showAddressForm = true;
        });
      } catch (e) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveAddress() async {
    final token = Provider.of<StoreAuthProvider>(context, listen: false).token;
    if (token == null) return;

    setState(() => _isLoading = true);
    try {
      final newAddress = {
        'street': _streetController.text,
        'number': _numberController.text,
        'city': _cityController.text,
        'zipCode': _zipController.text,
        'state': 'SP',
      };

      await _addressService.createAddress(token, newAddress);

      await _loadAddresses();
      setState(() => _showAddressForm = false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro: $e')));
      setState(() => _isLoading = false);
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedAddressId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Selecione um endereço')));
      return;
    }

    setState(() => _isCreatingOrder = true);
    final token = Provider.of<StoreAuthProvider>(context, listen: false).token!;

    try {
      await _orderService.createOrder(token, _selectedAddressId!);

      if (mounted) {
        Provider.of<StoreCartProvider>(context, listen: false).clearLocalCart();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Pedido realizado com sucesso!'),
              backgroundColor: Colors.green),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isCreatingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Checkout'),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Endereço de Entrega',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_showAddressForm) ...[
                    // Formulário de Novo Endereço
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            TextField(
                                controller: _streetController,
                                decoration:
                                    const InputDecoration(labelText: 'Rua')),
                            TextField(
                                controller: _numberController,
                                decoration:
                                    const InputDecoration(labelText: 'Número')),
                            TextField(
                                controller: _cityController,
                                decoration:
                                    const InputDecoration(labelText: 'Cidade')),
                            TextField(
                                controller: _zipController,
                                decoration:
                                    const InputDecoration(labelText: 'CEP')),
                            const SizedBox(height: 10),
                            ElevatedButton(
                                onPressed: _saveAddress,
                                child: const Text('Salvar Endereço')),
                            if (_addresses.isNotEmpty)
                              TextButton(
                                  onPressed: () =>
                                      setState(() => _showAddressForm = false),
                                  child: const Text('Cancelar'))
                          ],
                        ),
                      ),
                    )
                  ] else ...[
                    // Lista de Seleção
                    Expanded(
                      child: ListView.builder(
                        itemCount: _addresses.length,
                        itemBuilder: (context, index) {
                          final addr = _addresses[index];
                          final isSelected = addr['id'] == _selectedAddressId;
                          return Card(
                            color: isSelected
                                ? Colors.indigo.withOpacity(0.1)
                                : null,
                            shape: isSelected
                                ? RoundedRectangleBorder(
                                    side: const BorderSide(
                                        color: Colors.indigo, width: 2),
                                    borderRadius: BorderRadius.circular(4))
                                : null,
                            child: ListTile(
                              title:
                                  Text('${addr['street']}, ${addr['number']}'),
                              subtitle:
                                  Text('${addr['city']} - ${addr['zipCode']}'),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle,
                                      color: Colors.indigo)
                                  : const Icon(Icons.circle_outlined),
                              onTap: () => setState(
                                  () => _selectedAddressId = addr['id']),
                            ),
                          );
                        },
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _showAddressForm = true),
                      icon: const Icon(Icons.add),
                      label: const Text('Usar outro endereço'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Divider(),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white),
                      onPressed: _isCreatingOrder ? null : _placeOrder,
                      child: _isCreatingOrder
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('CONFIRMAR PEDIDO',
                              style: TextStyle(fontSize: 18)),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
