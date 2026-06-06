import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final String id;
  final String userId;
  final String accountId;
  final String categoryId;
  final double amount;
  final String transactionType;
  final String? description;
  final DateTime transactionDate;
  final bool isRecurring;
  final String? recurrenceRule;
  final String? accountName;
  final String? accountIcon;
  final String? accountColor;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String syncStatus;
  final DateTime? createdAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.transactionType,
    this.description,
    required this.transactionDate,
    this.isRecurring = false,
    this.recurrenceRule,
    this.accountName,
    this.accountIcon,
    this.accountColor,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.syncStatus = 'synced',
    this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final account = json['account'] as Map<String, dynamic>?;
    final category = json['category'] as Map<String, dynamic>?;
    return TransactionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      accountId: json['account_id'] as String,
      categoryId: json['category_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      transactionType: json['transaction_type'] as String,
      description: json['description'] as String?,
      transactionDate: DateTime.parse(json['transaction_date'] as String),
      isRecurring: json['is_recurring'] as bool? ?? false,
      recurrenceRule: json['recurrence_rule'] as String?,
      accountName: account?['account_name'] as String?,
      accountIcon: account?['icon'] as String?,
      accountColor: account?['color'] as String?,
      categoryName: category?['category_name'] as String?,
      categoryIcon: category?['icon'] as String?,
      categoryColor: category?['color'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account_id': accountId,
      'category_id': categoryId,
      'amount': amount,
      'transaction_type': transactionType,
      'description': description,
      'transaction_date': transactionDate.toIso8601String(),
      'is_recurring': isRecurring,
      'recurrence_rule': recurrenceRule,
    };
  }

  bool get isIncome => transactionType == 'income';
  bool get isExpense => transactionType == 'expense';

  @override
  List<Object?> get props => [id, userId, accountId, categoryId, amount, transactionType, transactionDate, syncStatus];
}

class CreateTransactionData {
  final String accountId;
  final String categoryId;
  final double amount;
  final String transactionType;
  final String? description;
  final DateTime transactionDate;
  final bool isRecurring;
  final String? recurrenceRule;

  const CreateTransactionData({
    required this.accountId,
    required this.categoryId,
    required this.amount,
    required this.transactionType,
    this.description,
    required this.transactionDate,
    this.isRecurring = false,
    this.recurrenceRule,
  });

  Map<String, dynamic> toJson() => {
    'account_id': accountId,
    'category_id': categoryId,
    'amount': amount,
    'transaction_type': transactionType,
    'description': description,
    'transaction_date': transactionDate.toIso8601String(),
    'is_recurring': isRecurring,
    'recurrence_rule': recurrenceRule,
  };
}

class UpdateTransactionData {
  final String? accountId;
  final String? categoryId;
  final double? amount;
  final String? transactionType;
  final String? description;
  final DateTime? transactionDate;
  final bool? isRecurring;
  final String? recurrenceRule;

  const UpdateTransactionData({
    this.accountId,
    this.categoryId,
    this.amount,
    this.transactionType,
    this.description,
    this.transactionDate,
    this.isRecurring,
    this.recurrenceRule,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (accountId != null) map['account_id'] = accountId;
    if (categoryId != null) map['category_id'] = categoryId;
    if (amount != null) map['amount'] = amount;
    if (transactionType != null) map['transaction_type'] = transactionType;
    if (description != null) map['description'] = description;
    if (transactionDate != null) map['transaction_date'] = transactionDate!.toIso8601String();
    if (isRecurring != null) map['is_recurring'] = isRecurring;
    if (recurrenceRule != null) map['recurrence_rule'] = recurrenceRule;
    return map;
  }
}

class TransactionFilter {
  final String? accountId;
  final String? categoryId;
  final String? transactionType;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? searchQuery;

  const TransactionFilter({
    this.accountId,
    this.categoryId,
    this.transactionType,
    this.startDate,
    this.endDate,
    this.searchQuery,
  });
}
