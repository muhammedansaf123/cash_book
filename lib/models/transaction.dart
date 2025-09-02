// lib/models/transaction.dart
import 'package:uuid/uuid.dart';

class Transaction {
  final String id;
  final String type;  // 'income' or 'expense'
  final String category;
  final double amount;
  final DateTime date;
  final String paymentMethod;  // 'cash' or 'online'

  Transaction({
    String? id,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.paymentMethod,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'category': category,
      'amount': amount,
      'date': date.toIso8601String(),
      'payment_method': paymentMethod,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      type: map['type'],
      category: map['category'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      paymentMethod: map['payment_method'],
    );
  }
}