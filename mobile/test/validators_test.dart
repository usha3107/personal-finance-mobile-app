import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/core/utils/validators.dart';
import 'package:reactive_forms/reactive_forms.dart';

void main() {
  group('AppValidators', () {
    group('passwordStrength', () {
      test('returns null for a valid password with uppercase, number, special char', () {
        final control = FormControl<String>(value: 'Password1!');
        final result = AppValidators.passwordStrength(control);
        expect(result, isNull);
      });

      test('returns error when missing uppercase', () {
        final control = FormControl<String>(value: 'password1!');
        final result = AppValidators.passwordStrength(control);
        expect(result, isNotNull);
        expect(result!['passwordStrength']['uppercase'], true);
      });

      test('returns error when missing number', () {
        final control = FormControl<String>(value: 'Password!');
        final result = AppValidators.passwordStrength(control);
        expect(result, isNotNull);
        expect(result!['passwordStrength']['number'], true);
      });

      test('returns error when missing special character', () {
        final control = FormControl<String>(value: 'Password1');
        final result = AppValidators.passwordStrength(control);
        expect(result, isNotNull);
        expect(result!['passwordStrength']['specialCharacter'], true);
      });

      test('returns null for empty string', () {
        final control = FormControl<String>(value: '');
        final result = AppValidators.passwordStrength(control);
        expect(result, isNull);
      });

      test('returns null for null value', () {
        final control = FormControl<String>(value: null);
        final result = AppValidators.passwordStrength(control);
        expect(result, isNull);
      });
    });

    group('mustMatch', () {
      test('returns null when fields match', () {
        final form = FormGroup({
          'password': FormControl<String>(value: 'Password1!'),
          'confirm': FormControl<String>(value: 'Password1!'),
        }, validators: [AppValidators.mustMatch('password', 'confirm')]);

        form.markAllAsTouched();
        expect(form.valid, true);
      });

      test('returns error when fields do not match', () {
        final form = FormGroup({
          'password': FormControl<String>(value: 'Password1!'),
          'confirm': FormControl<String>(value: 'Different1!'),
        }, validators: [AppValidators.mustMatch('password', 'confirm')]);

        form.markAllAsTouched();
        expect(form.hasErrors, true);
      });
    });
  });
}
