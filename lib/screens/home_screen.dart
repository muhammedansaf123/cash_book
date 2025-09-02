import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/transactions_provider.dart';
import '../widgets/transaction_list.dart';
import 'add_transaction_screen.dart';
import 'charts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _categoryFilter;
  String? _typeFilter;
  String? _paymentFilter;
  late TabController _tabController;

  final List<String> categories = [
    'Food',
    'Entertainment',
    'Household',
    'Bike',
    'Travel',
    'Health',
    'Education',
    'Utilities',
    'Salary',
    'Investment',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Provider.of<TransactionsProvider>(context, listen: false).fetchAndSetTransactions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Filter Transactions',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    _buildFilterCard(
                      'Date Range',
                      Icons.date_range,
                      Column(
                        children: [
                          ListTile(
                            title: const Text('Start Date'),
                            subtitle: Text(
                              _startDate != null
                                  ? DateFormat.yMd().format(_startDate!)
                                  : 'Select start date',
                            ),
                            trailing: const Icon(Icons.calendar_today),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _startDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) setState(() => _startDate = picked);
                            },
                          ),
                          ListTile(
                            title: const Text('End Date'),
                            subtitle: Text(
                              _endDate != null
                                  ? DateFormat.yMd().format(_endDate!)
                                  : 'Select end date',
                            ),
                            trailing: const Icon(Icons.calendar_today),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _endDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) setState(() => _endDate = picked);
                            },
                          ),
                        ],
                      ),
                    ),
                    _buildFilterCard(
                      'Category',
                      Icons.category,
                      DropdownButtonFormField<String>(
                        value: _categoryFilter,
                        hint: const Text('Select category'),
                        items: categories
                            .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                            .toList(),
                        onChanged: (val) => setState(() => _categoryFilter = val),
                      ),
                    ),
                    _buildFilterCard(
                      'Type',
                      Icons.swap_vert,
                      DropdownButtonFormField<String>(
                        value: _typeFilter,
                        hint: const Text('Select type'),
                        items: ['income', 'expense']
                            .map((t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(t.capitalize()),
                                ))
                            .toList(),
                        onChanged: (val) => setState(() => _typeFilter = val),
                      ),
                    ),
                    _buildFilterCard(
                      'Payment Method',
                      Icons.payment,
                      DropdownButtonFormField<String>(
                        value: _paymentFilter,
                        hint: const Text('Select payment method'),
                        items: ['cash', 'online']
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.capitalize()),
                                ))
                            .toList(),
                        onChanged: (val) => setState(() => _paymentFilter = val),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                          _categoryFilter = null;
                          _typeFilter = null;
                          _paymentFilter = null;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text('Clear All'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterCard(String title, IconData icon, Widget child) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFFDC2626)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  void _exportMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: 'Select Month to Export',
    );
    if (picked == null) return;

    final provider = Provider.of<TransactionsProvider>(context, listen: false);
    final txs = await provider.getTransactionsForMonth(picked.year, picked.month);

    if (txs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No data for this month'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    List<List<dynamic>> rows = [
      ['ID', 'Type', 'Category', 'Amount', 'Date', 'Payment Method'],
    ];
    for (var tx in txs) {
      rows.add([
        tx.id,
        tx.type,
        tx.category,
        tx.amount,
        DateFormat.yMd().format(tx.date),
        tx.paymentMethod,
      ]);
    }

    final csvString = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/cashbook_export_${picked.year}_${picked.month}.csv';
    final file = File(path);
    await file.writeAsString(csvString);

    await Share.shareXFiles(
      [XFile(path)],
      text: 'CashBook Monthly Export - ${DateFormat.yMMMM().format(picked)}',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export successful!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionsProvider>(context);
    final filteredTxs = provider.filter(
      startDate: _startDate,
      endDate: _endDate,
      category: _categoryFilter,
      type: _typeFilter,
      paymentMethod: _paymentFilter,
    );

    // Calculate statistics
    final today = DateTime.now();
    final todayTxs = provider.transactions.where((tx) =>
        tx.date.year == today.year &&
        tx.date.month == today.month &&
        tx.date.day == today.day).toList();
    
    final thisMonth = provider.transactions.where((tx) =>
        tx.date.year == today.year && tx.date.month == today.month).toList();

    final todayIncome = todayTxs
        .where((tx) => tx.type == 'income')
        .map((tx) => tx.amount)
        .fold(0.0, (a, b) => a + b);
    
    final todayExpense = todayTxs
        .where((tx) => tx.type == 'expense')
        .map((tx) => tx.amount)
        .fold(0.0, (a, b) => a + b);

    final monthIncome = thisMonth
        .where((tx) => tx.type == 'income')
        .map((tx) => tx.amount)
        .fold(0.0, (a, b) => a + b);
    
    final monthExpense = thisMonth
        .where((tx) => tx.type == 'expense')
        .map((tx) => tx.amount)
        .fold(0.0, (a, b) => a + b);

    final allTimeIncome = provider.transactions
        .where((tx) => tx.type == 'income')
        .map((tx) => tx.amount)
        .fold(0.0, (a, b) => a + b);
    
    final allTimeExpense = provider.transactions
        .where((tx) => tx.type == 'expense')
        .map((tx) => tx.amount)
        .fold(0.0, (a, b) => a + b);

    final totalBalance = allTimeIncome - allTimeExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CashBook Pro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter Transactions',
          ),
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: _exportMonth,
            tooltip: 'Export Data',
          ),
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () => Navigator.pushNamed(context, ChartsScreen.routeName),
            tooltip: 'View Charts',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'This Month'),
            Tab(text: 'All Time'),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SizedBox(
              height: 120,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildStatsCard(
                    'Today',
                    DateFormat.yMMMd().format(today),
                    todayIncome,
                    todayExpense,
                  ),
                  _buildStatsCard(
                    'This Month',
                    DateFormat.yMMMM().format(today),
                    monthIncome,
                    monthExpense,
                  ),
                  _buildStatsCard(
                    'All Time',
                    'Total Balance',
                    allTimeIncome,
                    allTimeExpense,
                    showBalance: true,
                    balance: totalBalance,
                  ),
                ],
              ),
            ),
          ),
          if (_hasActiveFilters())
            Container(
              width: double.infinity,
              color: Colors.orange.shade50,
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Icon(Icons.filter_list, color: Colors.orange.shade700, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Filters active (${filteredTxs.length} transactions)',
                    style: TextStyle(color: Colors.orange.shade700),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _startDate = null;
                        _endDate = null;
                        _categoryFilter = null;
                        _typeFilter = null;
                        _paymentFilter = null;
                      });
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: TransactionList(filteredTxs),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AddTransactionScreen.routeName),
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),
    );
  }

  Widget _buildStatsCard(
    String title,
    String subtitle,
    double income,
    double expense, {
    bool showBalance = false,
    double balance = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Income', '₹${income.toStringAsFixed(2)}', Colors.green.shade300),
              _buildStatItem('Expense', '₹${expense.toStringAsFixed(2)}', Colors.red.shade300),
              if (showBalance)
                _buildStatItem(
                  'Balance',
                  '₹${balance.toStringAsFixed(2)}',
                  balance >= 0 ? Colors.green.shade300 : Colors.red.shade300,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  bool _hasActiveFilters() {
    return _startDate != null ||
        _endDate != null ||
        _categoryFilter != null ||
        _typeFilter != null ||
        _paymentFilter != null;
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
