import 'package:cash_book/providers/transactions_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class ChartsScreen extends StatefulWidget {
  static const routeName = '/charts';

  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionsProvider>(context);
    final expenseSums = provider.getCategorySums('expense');
    final incomeSums = provider.getCategorySums('income');
    final monthlySums = provider.getMonthlySums(_selectedYear);

    final pieDataExpense =
        expenseSums.entries.map((e) => ChartData(e.key, e.value)).toList();
    final pieDataIncome =
        incomeSums.entries.map((e) => ChartData(e.key, e.value)).toList();
    final barData =
        monthlySums.entries.map((e) => ChartData(e.key, e.value)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.calendar_today),
            onSelected: (year) => setState(() => _selectedYear = year),
            itemBuilder:
                (context) => List.generate(5, (index) {
                  final year = DateTime.now().year - index;
                  return PopupMenuItem(
                    value: year,
                    child: Text(year.toString()),
                  );
                }),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Expenses'),
            Tab(text: 'Income'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFDC2626), Color(0xFFF8F9FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.3],
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Financial Overview $_selectedYear',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildChartView(
                      'Expense Categories',
                      pieDataExpense,
                      Colors.red.shade400,
                      true,
                    ),
                    _buildChartView(
                      'Income Categories',
                      pieDataIncome,
                      Colors.green.shade400,
                      true,
                    ),
                    _buildChartView(
                      'Monthly Balance',
                      barData,
                      const Color(0xFFDC2626),
                      false,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartView(
    String title,
    List<ChartData> data,
    Color color,
    bool isPieChart,
  ) {
    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No data available for $title',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add some transactions to see charts',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child:
                isPieChart
                    ? _buildPieChart(data, color)
                    : _buildBarChart(data, color),
          ),
          const SizedBox(height: 20),
          _buildLegend(data, color),
        ],
      ),
    );
  }

  Widget _buildPieChart(List<ChartData> data, Color baseColor) {
    return SfCircularChart(
      margin: const EdgeInsets.all(16),
      legend: const Legend(isVisible: false),
      series: <CircularSeries>[
        PieSeries<ChartData, String>(
          dataSource: data,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
          dataLabelSettings: const DataLabelSettings(
            isVisible: true,
            labelPosition: ChartDataLabelPosition.outside,
            textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          pointColorMapper: (ChartData data, index) {
            final colors = [
              baseColor,
              baseColor.withOpacity(0.8),
              baseColor.withOpacity(0.6),
              baseColor.withOpacity(0.4),
              baseColor.withOpacity(0.2),
            ];
            return colors[index % colors.length];
          },
          radius: '80%',
        ),
      ],
    );
  }

  Widget _buildBarChart(List<ChartData> data, Color color) {
    return SfCartesianChart(
      margin: const EdgeInsets.all(16),
      primaryXAxis: const CategoryAxis(labelStyle: TextStyle(fontSize: 12)),
      primaryYAxis: const NumericAxis(
        labelFormat: '₹{value}',
        labelStyle: TextStyle(fontSize: 12),
      ),
      series: <CartesianSeries>[
        ColumnSeries<ChartData, String>(
          dataSource: data,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          dataLabelSettings: const DataLabelSettings(
            isVisible: true,
            textStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(List<ChartData> data, Color baseColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            ...data.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final colors = [
                baseColor,
                baseColor.withOpacity(0.8),
                baseColor.withOpacity(0.6),
                baseColor.withOpacity(0.4),
                baseColor.withOpacity(0.2),
              ];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.x,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      '₹${item.y.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
                Text(
                  '₹${data.fold(0.0, (sum, item) => sum + item.y).toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: baseColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ChartData {
  ChartData(this.x, this.y);
  final String x;
  final double y;
}
