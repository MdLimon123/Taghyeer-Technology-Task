import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:spend_arc/features/transactions/presentation/widgets/transaction_tile.dart';

void main() {
  // Widget Test 1: TransactionTile renders correctly
  testWidgets('TransactionTile displays transaction info correctly',
      (WidgetTester tester) async {
    final transaction = TransactionEntity(
      id: 'test-1',
      title: 'Test Lunch',
      amount: 250.0,
      category: 'Food',
      date: DateTime(2026, 5, 21),
      type: TransactionType.expense,
    );

    bool deleted = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: TransactionTile(
            transaction: transaction,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    // Verify title is rendered
    expect(find.text('Test Lunch'), findsOneWidget);

    // Verify amount is rendered with correct sign
    expect(find.text('-৳250'), findsOneWidget);

    // Verify category emoji is shown
    expect(find.text('🍔'), findsOneWidget);
  });

  testWidgets('TransactionTile shows income with + sign',
      (WidgetTester tester) async {
    final transaction = TransactionEntity(
      id: 'test-2',
      title: 'Salary',
      amount: 50000.0,
      category: 'Other',
      date: DateTime(2026, 5, 21),
      type: TransactionType.income,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: TransactionTile(
            transaction: transaction,
            onDelete: () {},
          ),
        ),
      ),
    );

    expect(find.text('+৳50000'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);
  });
}
