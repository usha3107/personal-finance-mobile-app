import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/transactions/models/transaction_model.dart';

void main() {
  group('TransactionModel', () {
    final sampleJson = {
      'id': 'txn-1',
      'user_id': 'user-1',
      'account_id': 'acc-1',
      'category_id': 'cat-1',
      'amount': 1500.50,
      'transaction_type': 'expense',
      'description': 'Lunch at restaurant',
      'transaction_date': '2024-06-01T12:00:00.000Z',
      'is_recurring': false,
      'recurrence_rule': null,
      'created_at': '2024-06-01T12:00:00.000Z',
    };

    test('fromJson creates correct model', () {
      final txn = TransactionModel.fromJson(sampleJson);

      expect(txn.id, 'txn-1');
      expect(txn.userId, 'user-1');
      expect(txn.amount, 1500.50);
      expect(txn.transactionType, 'expense');
      expect(txn.description, 'Lunch at restaurant');
      expect(txn.isExpense, true);
      expect(txn.isIncome, false);
    });

    test('toJson produces correct map', () {
      final txn = TransactionModel.fromJson(sampleJson);
      final json = txn.toJson();

      expect(json['account_id'], 'acc-1');
      expect(json['category_id'], 'cat-1');
      expect(json['amount'], 1500.50);
      expect(json['transaction_type'], 'expense');
    });

    test('isIncome and isExpense work correctly', () {
      final income = TransactionModel.fromJson({...sampleJson, 'transaction_type': 'income'});
      final expense = TransactionModel.fromJson(sampleJson);

      expect(income.isIncome, true);
      expect(income.isExpense, false);
      expect(expense.isIncome, false);
      expect(expense.isExpense, true);
    });
  });

  group('CreateTransactionData', () {
    test('toJson produces correct map', () {
      final data = CreateTransactionData(
        accountId: 'acc-1',
        categoryId: 'cat-1',
        amount: 500,
        transactionType: 'expense',
        transactionDate: DateTime(2024, 6, 1),
        description: 'Test',
      );

      final json = data.toJson();
      expect(json['account_id'], 'acc-1');
      expect(json['amount'], 500);
      expect(json['transaction_type'], 'expense');
      expect(json['description'], 'Test');
    });
  });

  group('UpdateTransactionData', () {
    test('toJson only includes non-null fields', () {
      const data = UpdateTransactionData(amount: 1000);
      final json = data.toJson();

      expect(json.containsKey('amount'), true);
      expect(json['amount'], 1000);
      expect(json.containsKey('account_id'), false);
      expect(json.containsKey('category_id'), false);
    });
  });
}
