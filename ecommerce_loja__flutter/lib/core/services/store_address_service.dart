import 'dart:convert';
import 'package:http/http.dart' as http;

class StoreAddressService {
  final String _baseUrl = 'http://localhost:3000';

  // Listar endereços do utilizador
  Future<List<dynamic>> getAddresses(String token) async {
    final url = Uri.parse('$_baseUrl/address');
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
        return [];
      }
    } catch (e) {
      throw Exception('Erro ao buscar endereços: $e');
    }
  }

  // Criar novo endereço
  Future<Map<String, dynamic>> createAddress(
      String token, Map<String, dynamic> addressData) async {
    final url = Uri.parse('$_baseUrl/address');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(addressData),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Falha ao criar endereço');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: $e');
    }
  }
}
