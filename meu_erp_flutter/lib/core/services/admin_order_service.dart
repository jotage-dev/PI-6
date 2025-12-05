import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminOrderService {
  final String _baseUrl = 'http://localhost:3000';

  // Buscar todos os pedidos (Admin)
  Future<List<dynamic>> getAllOrders(String token) async {
    final url = Uri.parse('$_baseUrl/admin/orders');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody as List<dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao buscar pedidos');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  // Atualizar status de um pedido
  Future<Map<String, dynamic>> updateOrderStatus(
    String token,
    String orderId,
    String status,
  ) async {
    final url = Uri.parse('$_baseUrl/admin/orders/$orderId');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'status': status,
        }),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao atualizar status');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }
}
