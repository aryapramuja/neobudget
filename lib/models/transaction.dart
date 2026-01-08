import 'package:intl/intl.dart';

class Transaction {
  int? id;
  String title;
  double amount;
  String type; 
  String category;
  String description;
  DateTime date;
  int userId;

  Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.description = '',
    required this.date,
    required this.userId,
  });

  String get formattedDate {
    return DateFormat('dd MMM yyyy').format(date);
  }

  String get formattedTime {
    return DateFormat('HH:mm').format(date);
  }

  String get formattedDateTime {
    return DateFormat('dd MMM yyyy HH:mm').format(date);
  }

  String get formattedAmount {
    return 'Rp ${NumberFormat('#,##0', 'id_ID').format(amount)}';
  }

  String get formattedAmountWithoutSymbol {
    return NumberFormat('#,##0', 'id_ID').format(amount);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
      'user_id': userId,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      title: map['title'],
      amount: map['amount'].toDouble(),
      type: map['type'],
      category: map['category'],
      description: map['description'] ?? '',
      date: DateTime.parse(map['date']),
      userId: map['user_id'],
    );
  }

  Transaction copyWith({
    int? id,
    String? title,
    double? amount,
    String? type,
    String? category,
    String? description,
    DateTime? date,
    int? userId,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      userId: userId ?? this.userId,
    );
  }
}