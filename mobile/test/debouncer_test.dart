import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/core/utils/debounce_utils.dart';

void main() {
  group('Debouncer', () {
    test('runs action after delay', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 100));
      int counter = 0;

      debouncer.run(() => counter++);

      // Action should NOT have run yet
      expect(counter, 0);

      // Wait for debounce delay
      await Future.delayed(const Duration(milliseconds: 150));

      expect(counter, 1);

      debouncer.dispose();
    });

    test('cancels previous action when called multiple times rapidly', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 100));
      int counter = 0;

      debouncer.run(() => counter++);
      debouncer.run(() => counter++);
      debouncer.run(() => counter++);

      await Future.delayed(const Duration(milliseconds: 150));

      // Only the last call should have executed
      expect(counter, 1);

      debouncer.dispose();
    });

    test('dispose cancels pending actions', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 100));
      int counter = 0;

      debouncer.run(() => counter++);
      debouncer.dispose();

      await Future.delayed(const Duration(milliseconds: 150));

      expect(counter, 0);
    });
  });
}
