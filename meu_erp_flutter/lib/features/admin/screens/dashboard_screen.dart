import 'package:flutter/material.dart';
import 'package:meu_erp_flutter/core/providers/auth_provider.dart';
import 'package:meu_erp_flutter/core/services/dashboard_service.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardService _dashboardService = DashboardService();
  late Future<DashboardData> _dashboardDataFuture;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token;

    if (token != null) {
      _dashboardDataFuture = _loadDashboardData(token);
    } else {
      _dashboardDataFuture = Future.error('Token não encontrado.');
    }
  }

  Future<DashboardData> _loadDashboardData(String token) async {
    try {
      final kpisFuture = _dashboardService.getKpis(token);
      final revenueChartFuture = _dashboardService.getMonthlyRevenue(token);
      final financialSummaryFuture =
          _dashboardService.getMonthlyFinancialSummary(token);
      final inventoryLevelsFuture = _dashboardService.getInventoryLevels(token);

      final results = await Future.wait([
        kpisFuture,
        revenueChartFuture,
        financialSummaryFuture,
        inventoryLevelsFuture,
      ]);

      return DashboardData(
        kpis: results[0] as Map<String, dynamic>,
        monthlyRevenue: results[1] as List<dynamic>,
        financialSummary: results[2] as Map<String, dynamic>,
        inventoryLevels: results[3] as List<dynamic>,
      );
    } catch (e) {
      throw Exception('Erro ao carregar dados do painel: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = Provider.of<AuthProvider>(context).user?.name ?? "Admin";

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard - $userName'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DashboardData>(
        future: _dashboardDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro ao carregar o painel: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (snapshot.hasData) {
            final data = snapshot.data!;
            final kpis = data.kpis;
            final revenueChartData = data.monthlyRevenue;
            final financialSummaryData =
                data.financialSummary['chartData'] as List<dynamic>;
            final inventoryData = data.inventoryLevels;

            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildKpiGrid(kpis),
                const SizedBox(height: 24),
                _buildRevenueChart(revenueChartData),
                const SizedBox(height: 24),
                _buildFinancialSummaryChart(financialSummaryData),
                const SizedBox(height: 24),
                _buildInventoryList(inventoryData),
              ],
            );
          }

          return const Center(child: Text('Nenhum dado encontrado.'));
        },
      ),
    );
  }

  Widget _buildKpiGrid(Map<String, dynamic> kpis) {
    final totalRevenue = double.parse(kpis['totalRevenue'].toString());
    final totalOrders = (kpis['totalOrders'] as int);
    final totalCustomers = (kpis['totalCustomers'] as int);
    final pendingOrders = (kpis['pendingOrders'] as int);

    return GridView.count(
      crossAxisCount: 4,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      childAspectRatio: 2.0,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildKpiCard(
          'Receita Total',
          'R\$ ${totalRevenue.toStringAsFixed(2)}',
          Icons.monetization_on,
          Colors.green,
        ),
        _buildKpiCard(
          'Total de Pedidos',
          totalOrders.toString(),
          Icons.shopping_cart,
          Colors.blue,
        ),
        _buildKpiCard(
          'Total de Clientes',
          totalCustomers.toString(),
          Icons.people,
          Colors.orange,
        ),
        _buildKpiCard(
          'Pedidos Pendentes',
          pendingOrders.toString(),
          Icons.pending_actions,
          Colors.red,
        ),
      ],
    );
  }

  Widget _buildKpiCard(
      String title, String value, IconData icon, MaterialColor color) {
    return Card(
      elevation: 4.0,
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: color, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    color: color.shade900,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color.shade900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(List<dynamic> chartData) {
    return SizedBox(
      height: 300,
      child: Card(
        elevation: 4.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Receita Mensal (Ano Atual)',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: _calculateMaxY(chartData),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final data = chartData[value.toInt()];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(data['month']),
                            );
                          },
                          reservedSize: 30,
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData:
                        const FlGridData(show: true, drawVerticalLine: false),
                    barGroups: chartData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      final revenue = (data['revenue'] as num).toDouble();

                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: revenue,
                            color: Colors.deepPurple,
                            width: 15,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(4),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateMaxY(List<dynamic> chartData) {
    double maxRevenue = 0;
    for (var data in chartData) {
      final revenue = (data['revenue'] as num).toDouble();
      if (revenue > maxRevenue) {
        maxRevenue = revenue;
      }
    }
    if (maxRevenue == 0) return 100;
    return maxRevenue * 1.2;
  }

  Widget _buildFinancialSummaryChart(List<dynamic> summaryData) {
    return SizedBox(
      height: 300,
      child: Card(
        elevation: 4.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resumo Financeiro (Receita vs. Custo)',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: _calculateMaxFinancialY(summaryData),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final data = summaryData[value.toInt()];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(data['month']),
                            );
                          },
                          reservedSize: 30,
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData:
                        const FlGridData(show: true, drawVerticalLine: false),
                    barGroups: summaryData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      final revenue = (data['revenue'] as num).toDouble();
                      final costs = (data['costs'] as num).toDouble();

                      return BarChartGroupData(
                        x: index,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: revenue,
                            color: Colors.green,
                            width: 10,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(4),
                            ),
                          ),
                          BarChartRodData(
                            toY: costs,
                            color: Colors.red,
                            width: 10,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(4),
                              topRight: Radius.circular(4),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateMaxFinancialY(List<dynamic> summaryData) {
    double maxValue = 0;
    for (var data in summaryData) {
      final revenue = (data['revenue'] as num).toDouble();
      final costs = (data['costs'] as num).toDouble();
      if (revenue > maxValue) maxValue = revenue;
      if (costs > maxValue) maxValue = costs;
    }
    if (maxValue == 0) return 100;
    return maxValue * 1.2;
  }

  Widget _buildInventoryList(List<dynamic> inventoryData) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Níveis de Estoque Atuais',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Produto (SKU)')),
                  DataColumn(label: Text('Estoque Atual'), numeric: true),
                ],
                rows: inventoryData.map((item) {
                  final name = item['name'] as String;
                  final sku = item['sku'] as String;
                  final stock = item['currentStock'] as int;

                  return DataRow(cells: [
                    DataCell(Text('$name ($sku)')),
                    DataCell(Text(
                      stock.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: stock <= 0 ? Colors.red : Colors.green,
                      ),
                    )),
                  ]);
                }).toList(),
              ),
            ),
            if (inventoryData.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Nenhum item com movimentação de estoque.'),
                ),
              )
          ],
        ),
      ),
    );
  }
}

class DashboardData {
  final Map<String, dynamic> kpis;
  final List<dynamic> monthlyRevenue;
  final Map<String, dynamic> financialSummary;
  final List<dynamic> inventoryLevels;

  DashboardData({
    required this.kpis,
    required this.monthlyRevenue,
    required this.financialSummary,
    required this.inventoryLevels,
  });
}
