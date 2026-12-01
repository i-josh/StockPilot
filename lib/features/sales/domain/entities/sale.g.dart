// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SaleItem _$SaleItemFromJson(Map<String, dynamic> json) => _SaleItem(
  id: json['id'] as String,
  productId: json['product_id'] as String,
  productName: json['product_name'] as String,
  sku: json['sku'] as String,
  unitPrice: const MoneyConverter().fromJson(json['unit_price']),
  quantity: (json['quantity'] as num).toInt(),
  lineTotal: const MoneyConverter().fromJson(json['line_total']),
);

Map<String, dynamic> _$SaleItemToJson(_SaleItem instance) => <String, dynamic>{
  'id': instance.id,
  'product_id': instance.productId,
  'product_name': instance.productName,
  'sku': instance.sku,
  'unit_price': const MoneyConverter().toJson(instance.unitPrice),
  'quantity': instance.quantity,
  'line_total': const MoneyConverter().toJson(instance.lineTotal),
};

_Sale _$SaleFromJson(Map<String, dynamic> json) => _Sale(
  id: json['id'] as String,
  reference: json['reference'] as String,
  subtotal: const MoneyConverter().fromJson(json['subtotal']),
  discount: const MoneyConverter().fromJson(json['discount']),
  total: const MoneyConverter().fromJson(json['total']),
  paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['payment_method']),
  createdAt: DateTime.parse(json['created_at'] as String),
  amountReceived: const NullableMoneyConverter().fromJson(
    json['amount_received'],
  ),
  customerId: json['customer_id'] as String?,
  customerName: _readCustomerName(json, 'customer_name') as String?,
  notes: json['notes'] as String?,
  itemCount: (_readItemCount(json, 'item_count') as num?)?.toInt() ?? 0,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SaleItem>[],
);

Map<String, dynamic> _$SaleToJson(_Sale instance) => <String, dynamic>{
  'id': instance.id,
  'reference': instance.reference,
  'subtotal': const MoneyConverter().toJson(instance.subtotal),
  'discount': const MoneyConverter().toJson(instance.discount),
  'total': const MoneyConverter().toJson(instance.total),
  'payment_method': _$PaymentMethodEnumMap[instance.paymentMethod]!,
  'created_at': instance.createdAt.toIso8601String(),
  'amount_received': const NullableMoneyConverter().toJson(
    instance.amountReceived,
  ),
  'customer_id': instance.customerId,
  'customer_name': instance.customerName,
  'notes': instance.notes,
  'item_count': instance.itemCount,
  'items': instance.items.map((e) => e.toJson()).toList(),
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.bankTransfer: 'bank_transfer',
};
