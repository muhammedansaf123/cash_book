// lib/providers/transactions_provider.dart
import 'package:cash_book/helpers/db_helpers.dart';
import 'package:cash_book/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class TransactionsProvider with ChangeNotifier {
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => [..._transactions];

  Future<void> fetchAndSetTransactions() async {
    final dataList = await DBHelper.getAll();
    _transactions = dataList.map((item) => Transaction.fromMap(item)).toList();
    notifyListeners();
  }

  Future<void> addTransaction(Transaction tx) async {
    await DBHelper.insert(tx.toMap());
    _transactions.add(tx);
    notifyListeners();
  }

  Future<void> updateTransaction(Transaction tx) async {
    await DBHelper.update(tx.toMap());
    final index = _transactions.indexWhere((t) => t.id == tx.id);
    if (index >= 0) {
      _transactions[index] = tx;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await DBHelper.delete(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  List<Transaction> filter({
    DateTime? startDate,
    DateTime? endDate,
    String? category,
    String? type,
    String? paymentMethod,
  }) {
    return _transactions.where((tx) {
      bool matches = true;
      if (startDate != null) matches &= tx.date.isAfter(startDate.subtract(const Duration(days: 1)));
      if (endDate != null) matches &= tx.date.isBefore(endDate.add(const Duration(days: 1)));
      if (category != null) matches &= tx.category == category;
      if (type != null) matches &= tx.type == type;
      if (paymentMethod != null) matches &= tx.paymentMethod == paymentMethod;
      return matches;
    }).toList();
  }

  Map<String, double> getCategorySums(String typeFilter) {
    final filtered = _transactions.where((tx) => tx.type == typeFilter).toList();
    final Map<String, double> sums = {};
    for (var tx in filtered) {
      sums[tx.category] = (sums[tx.category] ?? 0) + tx.amount;
    }
    return sums;
  }

  Map<String, double> getMonthlySums(int year) {
    final Map<String, double> sums = {};
    for (int month = 1; month <= 12; month++) {
      final monthTxs = _transactions.where((tx) =>
          tx.date.year == year && tx.date.month == month).toList();
      double total = monthTxs.fold(0, (sum, tx) => sum + (tx.type == 'income' ? tx.amount : -tx.amount));
      sums[DateFormat('MMM').format(DateTime(year, month))] = total;
    }
    return sums;
  }

  Future<List<Transaction>> getTransactionsForMonth(int year, int month) async {
    final dataList = await DBHelper.getByMonth(year, month);
    return dataList.map((item) => Transaction.fromMap(item)).toList();
  }
}