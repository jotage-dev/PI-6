import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminProductService {
  final String _baseUrl = 'http://localhost:3000';

  // Buscar todos os produtos (rota pública)
  Future<List<dynamic>> getAllProducts() async {
    final url = Uri.parse('$_baseUrl/products');

    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody as List<dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao buscar produtos');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  // Criar produto (Admin)
  Future<Map<String, dynamic>> createProduct(
    String token,
    Map<String, dynamic> productData,
  ) async {
    final url = Uri.parse('$_baseUrl/products');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(productData),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao criar produto');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  // Atualizar produto (Admin)
  Future<Map<String, dynamic>> updateProduct(
    String token,
    String productId,
    Map<String, dynamic> productData,
  ) async {
    final url = Uri.parse('$_baseUrl/products/$productId');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(productData),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao atualizar produto');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  // Deletar produto (Admin)
  Future<void> deleteProduct(String token, String productId) async {
    final url = Uri.parse('$_baseUrl/products/$productId');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        final responseBody = jsonDecode(response.body);
        throw Exception(responseBody['error'] ?? 'Falha ao deletar produto');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }
}
