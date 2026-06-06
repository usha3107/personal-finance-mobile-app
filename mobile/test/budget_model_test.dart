import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/budgets/models/budget_model.dart';

void main() {
  group('BudgetModel', () {
    test('percentage is calculated correctly', () {
      final budget = BudgetModel(
        id: '1',
        userId: 'u1',
        categoryId: 'c1',
        budgetName: 'Food',
        amountLimit: 10000,
        spentAmount: 7500,
        periodType: 'monthly',
        startDate: DateTime(2024, 6, 1),
        endDate: DateTime(2024, 6, 30),
        alertThreshold: 80,
      );

      expect(budget.percentage, 75.0);
    });

    test('remainingAmount is correct', () {
      final budget = BudgetModel(
        id: '1',
        userId: 'u1',
        categoryId: 'c1',
        budgetName: 'Food',
        amountLimit: 10000,
        spentAmount: 7500,
        periodType: 'monthly',
        startDate: DateTime(2024, 6, 1),
        endDate: DateTime(2024, 6, 30),
      );

      expect(budget.remainingAmount, 2500);
    });

    test('percentage clamps at 100 when overspent', () {
      final budget = BudgetModel(
        id: '1',
        userId: 'u1',
        categoryId: 'c1',
        budgetName: 'Food',
        amountLimit: 10000,
        spentAmount: 15000,
        periodType: 'monthly',
        startDate: DateTime(2024, 6, 1),
        endDate: DateTime(2024, 6, 30),
      );

      expect(budget.percentage, 100.0);
    });

    test('remainingAmount is 0 when overspent', () {
      final budget = BudgetModel(
        id: '1',
        userId: 'u1',
        categoryId: 'c1',
        budgetName: 'Food',
        amountLimit: 10000,
        spentAmount: 15000,
        periodType: 'monthly',
        startDate: DateTime(2024, 6, 1),
        endDate: DateTime(2024, 6, 30),
      );

      expect(budget.remainingAmount, 0);
    });

    test('percentage returns 0 when amountLimit is 0', () {
      final budget = BudgetModel(
        id: '1',
        userId: 'u1',
        categoryId: 'c1',
        budgetName: 'Food',
        amountLimit: 0,
        spentAmount: 0,
        periodType: 'monthly',
        startDate: DateTime(2024, 6, 1),
        endDate: DateTime(2024, 6, 30),
      );

      expect(budget.percentage, 0);
    });

    test('fromJson creates correct model', () {
      final json = {
        'id': 'budget-1',
        'user_id': 'u1',
        'category_id': 'c1',
        'budget_name': 'Monthly Food',
        'amount_limit': 15000,
        'spent_amount': 8000,
        'period_type': 'monthly',
        'start_date': '2024-06-01T00:00:00.000Z',
        'end_date': '2024-06-30T00:00:00.000Z',
        'is_active': true,
        'alert_threshold': 80,
      };

      final budget = BudgetModel.fromJson(json);
      expect(budget.budgetName, 'Monthly Food');
      expect(budget.amountLimit, 15000);
      expect(budget.spentAmount, 8000);
    });
  });
}
