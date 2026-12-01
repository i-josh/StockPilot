import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../products/domain/entities/product.dart';
import 'sale.dart';

part 'cart.freezed.dart';

class CartException implements Exception {
  const CartException(this.message);

  final String message;

  @override
  String toString() => message;
}

@freezed
abstract class CartItem with _$CartItem {
  const CartItem._();

  const factory CartItem({required Product product, required int quantity}) =
      _CartItem;

  int get lineTotal => product.sellingPrice * quantity;
}

/// Immutable cart with all pricing and stock validation rules. Prices shown
/// here are previews; the server recalculates totals from database prices.
@freezed
abstract class Cart with _$Cart {
  const Cart._();

  const factory Cart({
    @Default(<CartItem>[]) List<CartItem> items,
    @Default(0) int discount,
  }) = _Cart;

  bool get isEmpty => items.isEmpty;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);

  int get total => subtotal - discount;

  int quantityOf(String productId) {
    for (final item in items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  Cart add(Product product, {int quantity = 1}) {
    if (!product.isSellable) {
      throw CartException('${product.name} is not available for sale.');
    }
    final current = quantityOf(product.id);
    if (current == 0) {
      _ensureStock(product, quantity);
      return copyWith(
        items: [
          ...items,
          CartItem(product: product, quantity: quantity),
        ],
      );
    }
    return updateQuantity(product.id, current + quantity);
  }

  Cart updateQuantity(String productId, int quantity) {
    if (quantity <= 0) return remove(productId);
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index == -1) return this;
    final item = items[index];
    _ensureStock(item.product, quantity);
    final updated = [...items]..[index] = item.copyWith(quantity: quantity);
    return _clampDiscount(copyWith(items: updated));
  }

  Cart remove(String productId) => _clampDiscount(
    copyWith(
      items: items.where((item) => item.product.id != productId).toList(),
    ),
  );

  Cart withDiscount(int value) {
    if (value < 0) throw const CartException('Discount cannot be negative.');
    if (value > subtotal) {
      throw const CartException('Discount cannot exceed the subtotal.');
    }
    return copyWith(discount: value);
  }

  /// Change due for a cash payment, or null if [amountReceived] is too low.
  int? changeFor(int amountReceived) {
    final change = amountReceived - total;
    return change < 0 ? null : change;
  }

  CheckoutRequest toCheckoutRequest({
    required String businessId,
    required PaymentMethod paymentMethod,
    String? customerId,
    int? amountReceived,
    String? notes,
  }) {
    if (isEmpty) {
      throw const CartException('Add at least one item to checkout.');
    }
    if (paymentMethod == PaymentMethod.cash &&
        amountReceived != null &&
        amountReceived < total) {
      throw const CartException('Amount received is less than the total.');
    }
    return CheckoutRequest(
      businessId: businessId,
      lines: {for (final item in items) item.product.id: item.quantity},
      paymentMethod: paymentMethod,
      discount: discount,
      customerId: customerId,
      amountReceived: paymentMethod == PaymentMethod.cash
          ? amountReceived
          : null,
      notes: notes,
    );
  }

  static void _ensureStock(Product product, int quantity) {
    if (quantity > product.stockQuantity) {
      throw CartException(
        'Only ${product.stockQuantity} ${product.unit} of ${product.name} in stock.',
      );
    }
  }

  static Cart _clampDiscount(Cart cart) => cart.discount > cart.subtotal
      ? cart.copyWith(discount: cart.subtotal)
      : cart;
}

@freezed
abstract class CheckoutRequest with _$CheckoutRequest {
  const factory CheckoutRequest({
    required String businessId,
    required Map<String, int> lines,
    required PaymentMethod paymentMethod,
    required int discount,
    String? customerId,
    int? amountReceived,
    String? notes,
  }) = _CheckoutRequest;
}
