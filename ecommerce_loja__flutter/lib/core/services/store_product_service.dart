import 'dart:convert';
import 'package:http/http.dart' as http;

class StoreProductService {
  final String _baseUrl = 'http://localhost:3000';

  Future<List<dynamic>> getAllProducts() async {
    final url = Uri.parse('$_baseUrl/products');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> products = jsonDecode(response.body);
        return products;
      } else {
        throw Exception('Falha ao carregar produtos');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }
}
