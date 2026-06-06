import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/auth/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('fromJson creates correct model', () {
      final json = {
        'id': 'test-user-id',
        'email': 'test@example.com',
        'full_name': 'John Doe',
        'currency_code': 'INR',
        'avatar_url': null,
        'monthly_income': 50000.0,
        'is_verified': true,
      };

      final user = UserModel.fromJson(json);

      expect(user.id, 'test-user-id');
      expect(user.email, 'test@example.com');
      expect(user.fullName, 'John Doe');
      expect(user.currencyCode, 'INR');
      expect(user.monthlyIncome, 50000.0);
      expect(user.isVerified, true);
    });

    test('toJson produces correct map', () {
      const user = UserModel(
        id: 'test-id',
        email: 'test@example.com',
        fullName: 'Jane Smith',
        currencyCode: 'USD',
        monthlyIncome: 100000,
      );

      final json = user.toJson();

      expect(json['id'], 'test-id');
      expect(json['email'], 'test@example.com');
      expect(json['full_name'], 'Jane Smith');
      expect(json['currency_code'], 'USD');
      expect(json['monthly_income'], 100000);
    });

    test('firstName returns first part of fullName', () {
      const user = UserModel(
        id: '1', email: 'a@b.com', fullName: 'John Doe', currencyCode: 'INR',
      );
      expect(user.firstName, 'John');
    });

    test('copyWith creates new instance with updated fields', () {
      const user = UserModel(
        id: '1', email: 'a@b.com', fullName: 'John Doe', currencyCode: 'INR',
      );

      final updated = user.copyWith(fullName: 'Jane Doe', monthlyIncome: 75000);

      expect(updated.fullName, 'Jane Doe');
      expect(updated.monthlyIncome, 75000);
      expect(updated.id, '1');
      expect(updated.email, 'a@b.com');
    });

    test('two instances with same data are equal (Equatable)', () {
      const u1 = UserModel(id: '1', email: 'a@b.com', fullName: 'John', currencyCode: 'INR');
      const u2 = UserModel(id: '1', email: 'a@b.com', fullName: 'John', currencyCode: 'INR');

      expect(u1, equals(u2));
    });

    test('fromJson handles missing optional fields with defaults', () {
      final json = {
        'id': 'test-id',
        'email': 'test@example.com',
        'full_name': 'Test User',
      };

      final user = UserModel.fromJson(json);

      expect(user.currencyCode, 'INR');
      expect(user.avatarUrl, isNull);
      expect(user.monthlyIncome, 0);
      expect(user.isVerified, false);
    });
  });
}
