import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro1/widgets/summary_card.dart';

void main() {
  testWidgets('summary card shows its label, value and caption', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SummaryCard(
            icon: Icons.shopping_cart_outlined,
            label: 'Total bought',
            value: r'$120.00',
            caption: '3 units purchased',
            color: Colors.deepOrange,
          ),
        ),
      ),
    );

    expect(find.text('Total bought'), findsOneWidget);
    expect(find.text(r'$120.00'), findsOneWidget);
    expect(find.text('3 units purchased'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);
  });
}
