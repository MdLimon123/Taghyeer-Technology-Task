import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spend_arc/core/theme/app_theme.dart';
import 'package:spend_arc/features/transactions/domain/entities/transaction_entity.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_bloc.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_event.dart';
import 'package:spend_arc/features/transactions/presentation/bloc/transaction_state.dart';
import 'package:spend_arc/features/transactions/presentation/pages/transactions_page.dart';

class MockTransactionBloc
    extends MockBloc<TransactionEvent, TransactionState>
    implements TransactionBloc {}

void main() {
  late MockTransactionBloc mockBloc;

  setUp(() {
    mockBloc = MockTransactionBloc();
  });

  Widget createPage() {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: BlocProvider<TransactionBloc>.value(
        value: mockBloc,
        child: const Scaffold(body: TransactionsPage()),
      ),
    );
  }

  // Widget Test 2: TransactionsPage shows loading and list states
  testWidgets('shows CircularProgressIndicator when loading',
      (WidgetTester tester) async {
    when(() => mockBloc.state).thenReturn(TransactionLoading());

    await tester.pumpWidget(createPage());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows transaction list when loaded',
      (WidgetTester tester) async {
    final transactions = [
      TransactionEntity(
        id: '1',
        title: 'Coffee',
        amount: 150,
        category: 'Food',
        date: DateTime(2026, 5, 21),
        type: TransactionType.expense,
      ),
    ];

    when(() => mockBloc.state).thenReturn(
      TransactionLoaded(transactions: transactions),
    );

    await tester.pumpWidget(createPage());
    await tester.pump();

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Transactions'), findsOneWidget);
  });

  testWidgets('shows empty state when no transactions',
      (WidgetTester tester) async {
    when(() => mockBloc.state).thenReturn(
      const TransactionLoaded(transactions: []),
    );

    await tester.pumpWidget(createPage());
    await tester.pump();

    expect(find.text('No transactions yet'), findsOneWidget);
  });
}
