import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminInventoryService {
  final String _baseUrl = 'http://localhost:3000';

  // Registro de entrada de estoque (requer token Admin)
  Future<void> createInventoryEntry({
    required String token,
    required String productId,
    required int quantity,
    required double totalCost,
  }) async {
    final url = Uri.parse('$_baseUrl/admin/inventory/entry');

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
          'totalCost': totalCost,
        }),
      );

      if (response.statusCode != 201) {
        final responseBody = jsonDecode(response.body);
        throw Exception(responseBody['error'] ?? 'Falha ao registrar entrada');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }
}
