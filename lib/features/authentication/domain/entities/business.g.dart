// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Business _$BusinessFromJson(Map<String, dynamic> json) => _Business(
  id: json['id'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  currencyCode: json['currency_code'] as String? ?? 'NGN',
  timezone: json['timezone'] as String? ?? 'Africa/Lagos',
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  address: json['address'] as String?,
);

Map<String, dynamic> _$BusinessToJson(_Business instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'created_at': instance.createdAt.toIso8601String(),
  'currency_code': instance.currencyCode,
  'timezone': instance.timezone,
  'phone': instance.phone,
  'email': instance.email,
  'address': instance.address,
};
