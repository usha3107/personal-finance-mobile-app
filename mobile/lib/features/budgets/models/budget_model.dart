import 'package:equatable/equatable.dart';

class BudgetModel extends Equatable {
  final String id;
  final String userId;
  final String categoryId;
  final String budgetName;
  final double amountLimit;
  final double spentAmount;
  final String periodType;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final double alertThreshold;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.budgetName,
    required this.amountLimit,
    this.spentAmount = 0,
    required this.periodType,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.alertThreshold = 80,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>?;
    return BudgetModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String,
      budgetName: json['budget_name'] as String,
      amountLimit: (json['amount_limit'] as num).toDouble(),
      spentAmount: (json['spent_amount'] as num?)?.toDouble() ?? 0,
      periodType: json['period_type'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      isActive: json['is_active'] as bool? ?? true,
      alertThreshold: (json['alert_threshold'] as num?)?.toDouble() ?? 80,
      categoryName: category?['category_name'] as String?,
      categoryIcon: category?['icon'] as String?,
      categoryColor: category?['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'category_id': categoryId,
    'budget_name': budgetName,
    'amount_limit': amountLimit,
    'period_type': periodType,
    'start_date': startDate.toIso8601String(),
    'end_date': endDate.toIso8601String(),
    'alert_threshold': alertThreshold,
  };

  double get percentage => amountLimit > 0 ? (spentAmount / amountLimit * 100).clamp(0, 100) : 0;
  double get remainingAmount => (amountLimit - spentAmount).clamp(0, double.infinity);
  int get daysRemaining => endDate.difference(DateTime.now()).inDays.clamp(0, 999);

  @override
  List<Object?> get props => [id, userId, categoryId, budgetName, amountLimit, spentAmount, isActive];
}
