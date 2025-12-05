import 'dart:convert';
import 'package:http/http.dart' as http;

class StoreAuthService {
  final String _baseUrl = 'http://localhost:3000';

  // Login de Cliente
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/users/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha no login');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }

  // Registro de Novo Cliente
  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final url = Uri.parse('$_baseUrl/users/register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha no registro');
      }
    } catch (e) {
      throw Exception('Erro de conexão: $e');
    }
  }
}
