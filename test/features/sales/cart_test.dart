import 'package:flutter_test/flutter_test.dart';
import 'package:stockpilot/features/products/domain/entities/product.dart';
import 'package:stockpilot/features/sales/domain/entities/cart.dart';
import 'package:stockpilot/features/sales/domain/entities/sale.dart';

import '../../helpers/fixtures.dart';

void main() {
  final milk = buildProduct(stockQuantity: 3);
  final rice = buildProduct(
    id: 'product-2',
    name: 'Mama Gold Rice 5kg',
    sku: 'GRC-001',
    sellingPrice: 1350000,
    stockQuantity: 10,
  );

  group('Cart', () {
    test('adds products and merges repeated additions', () {
      final cart = const Cart().add(milk).add(milk).add(rice);

      expect(cart.items, hasLength(2));
      expect(cart.quantityOf(milk.id), 2);
      expect(cart.itemCount, 3);
      expect(cart.subtotal, 2 * 65000 + 1350000);
      expect(cart.total, cart.subtotal);
    });

    test('rejects quantities above available stock', () {
      final cart = const Cart().add(milk, quantity: 3);

      expect(() => cart.add(milk), throwsA(isA<CartException>()));
      expect(
        () => cart.updateQuantity(milk.id, 4),
        throwsA(isA<CartException>()),
      );
    });

    test('rejects out-of-stock, inactive and archived products', () {
      expect(
        () => const Cart().add(buildProduct(stockQuantity: 0)),
        throwsA(isA<CartException>()),
      );
      expect(
        () => const Cart().add(buildProduct(status: ProductStatus.inactive)),
        throwsA(isA<CartException>()),
      );
      expect(
        () => const Cart().add(buildProduct(archivedAt: DateTime.utc(2026))),
        throwsA(isA<CartException>()),
      );
    });

    test('removes items when quantity drops to zero', () {
      final cart = const Cart().add(milk).updateQuantity(milk.id, 0);
      expect(cart.isEmpty, isTrue);
    });

    test('validates discounts and clamps them when the subtotal shrinks', () {
      final cart = const Cart().add(rice).add(milk).withDiscount(100000);
      expect(cart.total, cart.subtotal - 100000);

      expect(() => cart.withDiscount(-1), throwsA(isA<CartException>()));
      expect(
        () => cart.withDiscount(cart.subtotal + 1),
        throwsA(isA<CartException>()),
      );

      final reduced = const Cart()
          .add(milk)
          .withDiscount(60000)
          .remove(milk.id);
      expect(reduced.discount, 0);
    });

    test('computes cash change', () {
      final cart = const Cart().add(milk);
      expect(cart.changeFor(100000), 35000);
      expect(cart.changeFor(1000), isNull);
    });

    test('builds a checkout request with aggregated quantities', () {
      final request = const Cart()
          .add(milk)
          .add(milk)
          .add(rice)
          .toCheckoutRequest(
            businessId: 'business-1',
            paymentMethod: PaymentMethod.bankTransfer,
            amountReceived: 999,
          );

      expect(request.lines, {milk.id: 2, rice.id: 1});
      expect(request.amountReceived, isNull, reason: 'only recorded for cash');
    });

    test('refuses to check out an empty cart or underpaid cash sale', () {
      expect(
        () => const Cart().toCheckoutRequest(
          businessId: 'business-1',
          paymentMethod: PaymentMethod.cash,
        ),
        throwsA(isA<CartException>()),
      );
      expect(
        () => const Cart()
            .add(milk)
            .toCheckoutRequest(
              businessId: 'business-1',
              paymentMethod: PaymentMethod.cash,
              amountReceived: 100,
            ),
        throwsA(isA<CartException>()),
      );
    });
  });
}
