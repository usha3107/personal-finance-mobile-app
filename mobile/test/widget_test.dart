import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/widgets/common/empty_state_widget.dart';

void main() {
  testWidgets('EmptyStateWidget renders title, subtitle, and action button', (WidgetTester tester) async {
    bool isPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            title: 'No Data Available',
            subtitle: 'Try adding a new transaction to get started.',
            actionLabel: 'Add Transaction',
            onAction: () {
              isPressed = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('No Data Available'), findsOneWidget);
    expect(find.text('Try adding a new transaction to get started.'), findsOneWidget);

    expect(find.text('Add Transaction'), findsOneWidget);
    await tester.tap(find.text('Add Transaction'));
    await tester.pump();

    expect(isPressed, true);
  });
}
