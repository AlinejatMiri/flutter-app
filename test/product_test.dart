import 'package:flutter_test/flutter_test.dart';
import 'package:pro1/models/product.dart';

void main() {
  group('Product', () {
    test('calculates totals from prices and quantities', () {
      const product = Product(
        name: 'Mouse',
        company: 'Logitech',
        buyPrice: 10,
        sellPrice: 25,
        quantity: 10,
        soldQuantity: 4,
      );

      expect(product.buyTotal, 100);
      expect(product.soldTotal, 100);
      expect(product.profit, 60);
      expect(product.remaining, 6);
      expect(product.isSoldOut, isFalse);
    });

    test('reports a loss when the sell price is lower than the buy price', () {
      const product = Product(
        name: 'Cable',
        company: 'Generic',
        buyPrice: 5,
        sellPrice: 3,
        quantity: 2,
        soldQuantity: 2,
      );

      expect(product.profit, -4);
      expect(product.remaining, 0);
      expect(product.isSoldOut, isTrue);
    });

    test('round-trips through a database map', () {
      final original = Product(
        name: 'Keyboard',
        company: 'Logitech',
        buyPrice: 20.5,
        sellPrice: 35,
        quantity: 3,
        soldQuantity: 1,
        createdAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
      );

      final restored = Product.fromMap({
        'id': 7,
        ...original.toMap(),
        'created_at': original.createdAt!.toIso8601String(),
        'updated_at': original.createdAt!.toIso8601String(),
      });

      expect(restored.id, 7);
      expect(restored.name, 'Keyboard');
      expect(restored.company, 'Logitech');
      expect(restored.buyPrice, 20.5);
      expect(restored.sellPrice, 35);
      expect(restored.quantity, 3);
      expect(restored.soldQuantity, 1);
      expect(restored.createdAt, original.createdAt);
    });

    test('copyWith only changes the given fields', () {
      const product = Product(
        name: 'Mouse',
        company: 'Logitech',
        buyPrice: 10,
        sellPrice: 25,
      );

      final updated = product.copyWith(soldQuantity: 1);

      expect(updated.name, 'Mouse');
      expect(updated.company, 'Logitech');
      expect(updated.soldQuantity, 1);
      expect(updated.quantity, product.quantity);
    });
  });
}
