import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/money.dart';

part 'sale.freezed.dart';
part 'sale.g.dart';

enum PaymentMethod {
  @JsonValue('cash')
  cash,
  @JsonValue('bank_transfer')
  bankTransfer;

  String get label => switch (this) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.bankTransfer => 'Bank transfer',
  };

  String get apiValue => switch (this) {
    PaymentMethod.cash => 'cash',
    PaymentMethod.bankTransfer => 'bank_transfer',
  };
}

Object? _readCustomerName(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? (json['customer'] as Map<dynamic, dynamic>?)?['full_name'];

Object? _readItemCount(Map<dynamic, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is List && value.isNotEmpty) {
    return (value.first as Map<dynamic, dynamic>)['count'];
  }
  final items = json['items'];
  return items is List ? items.length : 0;
}

@freezed
abstract class SaleItem with _$SaleItem {
  const SaleItem._();

  const factory SaleItem({
    required String id,
    required String productId,
    required String productName,
    required String sku,
    @MoneyConverter() required int unitPrice,
    required int quantity,
    @MoneyConverter() required int lineTotal,
  }) = _SaleItem;

  factory SaleItem.fromJson(Map<String, dynamic> json) =>
      _$SaleItemFromJson(json);
}

@freezed
abstract class Sale with _$Sale {
  const Sale._();

  const factory Sale({
    required String id,
    required String reference,
    @MoneyConverter() required int subtotal,
    @MoneyConverter() required int discount,
    @MoneyConverter() required int total,
    required PaymentMethod paymentMethod,
    required DateTime createdAt,
    @NullableMoneyConverter() int? amountReceived,
    String? customerId,
    @JsonKey(readValue: _readCustomerName) String? customerName,
    String? notes,
    @JsonKey(readValue: _readItemCount) @Default(0) int itemCount,
    @Default(<SaleItem>[]) List<SaleItem> items,
  }) = _Sale;

  factory Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);

  int? get change {
    final received = amountReceived;
    if (paymentMethod != PaymentMethod.cash || received == null) return null;
    return received - total;
  }
}
