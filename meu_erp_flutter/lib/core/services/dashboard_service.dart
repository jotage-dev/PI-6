import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardService {
  final String _baseUrl = 'http://localhost:3000';

  Future<Map<String, dynamic>> getKpis(String token) async {
    final url = Uri.parse('$_baseUrl/admin/dashboard-kpis');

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
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao buscar KPIs');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  Future<List<dynamic>> getMonthlyRevenue(String token) async {
    final url = Uri.parse('$_baseUrl/admin/monthly-revenue-chart');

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
        throw Exception(responseBody['error'] ?? 'Falha ao buscar gráfico');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getMonthlyFinancialSummary(String token) async {
    final url = Uri.parse('$_baseUrl/admin/monthly-financial-summary');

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
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(responseBody['error'] ?? 'Falha ao buscar resumo');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }

  Future<List<dynamic>> getInventoryLevels(String token) async {
    final url = Uri.parse('$_baseUrl/admin/inventory-levels');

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
        throw Exception(responseBody['error'] ?? 'Falha ao buscar estoque');
      }
    } catch (e) {
      throw Exception('Erro ao conectar: ${e.toString()}');
    }
  }
}
