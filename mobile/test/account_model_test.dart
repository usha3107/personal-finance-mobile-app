import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/dashboard/models/account_model.dart';

void main() {
  group('AccountModel', () {
    test('fromJson creates correct model', () {
      final json = {
        'id': 'acc-1',
        'user_id': 'u1',
        'account_name': 'Savings',
        'account_type': 'savings',
        'balance': 25000.50,
        'color': '#4CAF50',
        'icon': 'savings',
        'is_primary': true,
        'created_at': '2024-01-01T00:00:00.000Z',
      };

      final account = AccountModel.fromJson(json);

      expect(account.id, 'acc-1');
      expect(account.accountName, 'Savings');
      expect(account.accountType, 'savings');
      expect(account.balance, 25000.50);
      expect(account.isPrimary, true);
    });

    test('toJson produces correct map', () {
      const account = AccountModel(
        id: 'acc-1',
        userId: 'u1',
        accountName: 'Checking',
        accountType: 'checking',
        balance: 10000,
        color: '#2196F3',
        icon: 'account_balance',
        isPrimary: false,
      );

      final json = account.toJson();
      expect(json['account_name'], 'Checking');
      expect(json['account_type'], 'checking');
      expect(json['balance'], 10000);
      expect(json['is_primary'], false);
    });

    test('fromJson handles missing optional fields', () {
      final json = {
        'id': 'acc-1',
        'user_id': 'u1',
        'account_name': 'Cash',
        'account_type': 'cash',
        'color': '#FF9800',
        'icon': 'money',
      };

      final account = AccountModel.fromJson(json);
      expect(account.balance, 0);
      expect(account.isPrimary, false);
      expect(account.createdAt, isNull);
    });

    test('two identical accounts are equal (Equatable)', () {
      const a1 = AccountModel(id: '1', userId: 'u1', accountName: 'A', accountType: 'savings', color: '#000', icon: 'x');
      const a2 = AccountModel(id: '1', userId: 'u1', accountName: 'A', accountType: 'savings', color: '#000', icon: 'x');

      expect(a1, equals(a2));
    });
  });
}
