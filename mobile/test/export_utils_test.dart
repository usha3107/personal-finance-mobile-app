import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/core/utils/export_utils.dart';
import 'package:fintrack/features/transactions/models/transaction_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<TransactionModel> testTransactions;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'getApplicationDocumentsDirectory') {
          return '.';
        }
        return null;
      },
    );

    testTransactions = [
      TransactionModel(
        id: 'txn-1',
        userId: 'user-1',
        accountId: 'acc-1',
        categoryId: 'cat-1',
        amount: 150.00,
        transactionType: 'expense',
        description: 'Groceries',
        transactionDate: DateTime(2024, 6, 1),
        accountName: 'Checking',
        categoryName: 'Food',
        syncStatus: 'synced',
      ),
      TransactionModel(
        id: 'txn-2',
        userId: 'user-1',
        accountId: 'acc-1',
        categoryId: 'cat-2',
        amount: 2500.00,
        transactionType: 'income',
        description: 'Salary',
        transactionDate: DateTime(2024, 6, 2),
        accountName: 'Checking',
        categoryName: 'Job',
        syncStatus: 'synced',
      ),
    ];
  });

  group('exportTransactionsToCSV', () {
    test('The returned file path ends with .csv', () async {
      final path = await exportTransactionsToCSV(testTransactions, 'USD');
      expect(path.endsWith('.csv'), true);

      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    });

    test('The CSV content contains the header row with columns in the correct order', () async {
      final path = await exportTransactionsToCSV(testTransactions, 'USD');
      final file = File(path);
      final lines = await file.readAsLines();

      expect(lines.isNotEmpty, true);
      expect(lines[0], 'date,description,category,type,amount,account,currency');

      if (await file.exists()) {
        await file.delete();
      }
    });

    test('The CSV contains the correct number of data rows matching the input list length', () async {
      final path = await exportTransactionsToCSV(testTransactions, 'USD');
      final file = File(path);
      final lines = await file.readAsLines();

      expect(lines.length, testTransactions.length + 1);
      expect(lines[1].contains('Groceries'), true);
      expect(lines[2].contains('Salary'), true);

      if (await file.exists()) {
        await file.delete();
      }
    });
  });
}
