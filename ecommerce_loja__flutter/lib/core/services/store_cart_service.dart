import 'dart:convert';
import 'package:http/http.dart' as http;

class StoreCartService {
  final String _baseUrl = 'http://localhost:3000';

  // Adicionar item ao carrinho
  Future<void> addToCart(String token, String productId, int quantity) async {
    final url = Uri.parse('$_baseUrl/cart');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'productId': productId,
          'quantity': quantity,
        }),
      );

      if (response.statusCode != 201) {
        final body = jsonDecode(response.body);
        throw Exception(body['error'] ?? 'Falha ao adicionar ao carrinho');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Buscar o carrinho completo
  Future<Map<String, dynamic>> getCart(String token) async {
    final url = Uri.parse('$_baseUrl/cart');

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
        return {'items': [], 'totalAmount': 0};
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  Future<void> updateItemQuantity(
      String token, String itemId, int quantity) async {
    final url = Uri.parse('$_baseUrl/cart/$itemId');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'quantity': quantity}),
      );

      if (response.statusCode != 200) {
        throw Exception('Falha ao atualizar quantidade');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Remover item
  Future<void> removeItem(String token, String itemId) async {
    final url = Uri.parse('$_baseUrl/cart/$itemId');
    await http.delete(url, headers: {'Authorization': 'Bearer $token'});
  }
}
