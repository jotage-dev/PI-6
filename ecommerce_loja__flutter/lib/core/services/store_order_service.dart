import 'dart:convert';
import 'package:http/http.dart' as http;

class StoreOrderService {
  final String _baseUrl = 'http://localhost:3000';

  // Criar Pedido (Checkout)
  Future<Map<String, dynamic>> createOrder(
      String token, String addressId) async {
    final url = Uri.parse('$_baseUrl/orders');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'shippingAddressId': addressId,
          'shippingFee': 15.00, // Frete fixo por enquanto
        }),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return responseBody;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao criar pedido');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  Future<List<dynamic>> getMyOrders(String token) async {
    final url = Uri.parse('$_baseUrl/orders');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Falha ao buscar pedidos');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }
}
