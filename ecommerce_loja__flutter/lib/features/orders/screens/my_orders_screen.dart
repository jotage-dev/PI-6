import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_auth_provider.dart';
import 'package:ecommerce_loja__flutter/core/services/store_order_service.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final StoreOrderService _orderService = StoreOrderService();
  late Future<List<dynamic>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    final token = Provider.of<StoreAuthProvider>(context, listen: false).token;
    if (token != null) {
      _ordersFuture = _orderService.getMyOrders(token);
    } else {
      _ordersFuture = Future.error('Você precisa estar logado.');
    }
  }

  String _formatDate(String isoDate) {
    try {
      final DateTime date = DateTime.parse(isoDate);
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (e) {
      return isoDate;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PAID':
        return Colors.green;
      case 'SHIPPED':
        return Colors.blue;
      case 'DELIVERED':
        return Colors.grey;
      case 'PENDING_PAYMENT':
        return Colors.orange;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  String _translateStatus(String status) {
    switch (status) {
      case 'PAID':
        return 'PAGO';
      case 'SHIPPED':
        return 'ENVIADO';
      case 'DELIVERED':
        return 'ENTREGUE';
      case 'PENDING_PAYMENT':
        return 'AGUARDANDO PAGAMENTO';
      case 'CANCELLED':
        return 'CANCELADO';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Pedidos'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Você ainda não fez nenhum pedido.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Começar a comprar'),
                  )
                ],
              ),
            );
          }

          final orders = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final total = double.parse(order['totalAmount'].toString());
              final status = order['status'];
              final items = order['items'] as List<dynamic>? ?? [];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ExpansionTile(
                  title: Text(
                    'Pedido #${order['id'].toString().substring(0, 8)}...',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatDate(order['createdAt'])),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            NumberFormat.currency(
                                    locale: 'pt_BR', symbol: 'R\$')
                                .format(total),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo),
                          ),
                          const Spacer(),
                          Chip(
                            label: Text(
                              _translateStatus(status),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: _getStatusColor(status),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                    ],
                  ),
                  children: [
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Itens:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...items.map((item) {
                            final product = item['product'];
                            final prodName =
                                product != null ? product['name'] : 'Produto';
                            final qty = item['quantity'];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('$qty x $prodName'),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
