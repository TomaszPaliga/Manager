import 'json_reader.dart';
import 'transaction.dart';

// Spending limit for one category
class Budget {
  const Budget({
    required this.id,
    required this.category,
    required this.limit,
  });

  final String id;
  final TransactionCategory category;
  final double limit;

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: readField<String>(json, 'id'),
      category: readEnum(json, 'category', TransactionCategory.values),
      limit: readDouble(json, 'limit'),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'category': category.name, 'limit': limit};
  }

  Budget copyWith({
    String? id,
    TransactionCategory? category,
    double? limit,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Budget &&
        other.id == id &&
        other.category == category &&
        other.limit == limit;
  }

  @override
  int get hashCode => Object.hash(id, category, limit);
}
