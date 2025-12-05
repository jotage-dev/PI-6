import 'package:flutter/material.dart';
import 'package:meu_erp_flutter/core/providers/auth_provider.dart';
import 'package:meu_erp_flutter/core/services/admin_order_service.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  final AdminOrderService _orderService = AdminOrderService();
  late Future<List<dynamic>> _ordersFuture;
  String? _token;

  final List<String> _orderStatusOptions = [
    'PENDING_PAYMENT',
    'PAID',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED'
  ];

  @override
  void initState() {
    super.initState();
    _token = Provider.of<AuthProvider>(context, listen: false).token;
    _refreshOrders();
  }

  void _refreshOrders() {
    if (_token != null) {
      setState(() {
        _ordersFuture = _orderService.getAllOrders(_token!);
      });
    } else {
      _ordersFuture = Future.error('Token não encontrado.');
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

  // Pop-up para atualizar o status
  Future<void> _showUpdateStatusDialog(
      String orderId, String currentStatus) async {
    await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        String? statusInDialog = currentStatus;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                  'Atualizar Status (Pedido ...${orderId.substring(0, 8)})'),
              content: DropdownButton<String>(
                value: statusInDialog,
                isExpanded: true,
                items: _orderStatusOptions.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setDialogState(() {
                    statusInDialog = newValue;
                  });
                },
              ),
              actions: [
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
                ElevatedButton(
                  child: const Text('Salvar'),
                  onPressed: () async {
                    if (_token == null || statusInDialog == null) return;

                    try {
                      await _orderService.updateOrderStatus(
                          _token!, orderId, statusInDialog!);

                      if (mounted) Navigator.of(dialogContext).pop();

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Status atualizado com sucesso!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }

                      _refreshOrders();
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Erro ao atualizar: ${e.toString().replaceAll("Exception: ", "")}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão de Pedidos'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar pedidos: ${snapshot.error.toString().replaceAll("Exception: ", "")}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (snapshot.hasData) {
            final orders = snapshot.data!;

            if (orders.isEmpty) {
              return const Center(
                child: Text('Nenhum pedido encontrado.',
                    style: TextStyle(fontSize: 18)),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: DataTable(
                    headingRowColor:
                        MaterialStateProperty.all(Colors.blueGrey[100]),
                    border: TableBorder.all(color: Colors.grey[300]!),
                    columns: const [
                      DataColumn(label: Text('ID do Pedido')),
                      DataColumn(label: Text('Cliente')),
                      DataColumn(label: Text('Data')),
                      DataColumn(label: Text('Total')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Ações')),
                    ],
                    rows: orders.map((order) {
                      final user = order['user'] ?? {};
                      final total =
                          double.parse(order['totalAmount'].toString());
                      final status = order['status'] as String;
                      final orderId = order['id'] as String;

                      return DataRow(cells: [
                        DataCell(Text(orderId.substring(0, 8) + '...')),
                        DataCell(
                            Text(user['name'] ?? 'Cliente não encontrado')),
                        DataCell(Text(_formatDate(order['createdAt']))),
                        DataCell(Text('R\$ ${total.toStringAsFixed(2)}')),
                        DataCell(
                          Chip(
                            label: Text(status),
                            backgroundColor: _getStatusColor(status),
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                        ),
                        DataCell(
                          IconButton(
                            icon:
                                const Icon(Icons.edit, color: Colors.blueGrey),
                            onPressed: () {
                              _showUpdateStatusDialog(orderId, status);
                            },
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            );
          }

          return const Center(child: Text('Nenhum dado encontrado.'));
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PAID':
        return Colors.green;
      case 'SHIPPED':
        return Colors.blue;
      case 'DELIVERED':
        return Colors.grey[700]!;
      case 'PENDING_PAYMENT':
        return Colors.orange;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
