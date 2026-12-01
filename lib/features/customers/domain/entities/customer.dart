import 'package:freezed_annotation/freezed_annotation.dart';

part 'customer.freezed.dart';
part 'customer.g.dart';

@freezed
abstract class Customer with _$Customer {
  const factory Customer({
    required String id,
    required String fullName,
    String? phone,
    String? email,
    String? address,
    String? notes,
    DateTime? createdAt,
  }) = _Customer;

  factory Customer.fromJson(Map<String, dynamic> json) =>
      _$CustomerFromJson(json);
}

@freezed
abstract class CustomerDraft with _$CustomerDraft {
  const factory CustomerDraft({
    required String fullName,
    String? phone,
    String? email,
    String? address,
    String? notes,
  }) = _CustomerDraft;
}

extension CustomerSearch on List<Customer> {
  List<Customer> search(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return this;
    return where(
      (c) =>
          c.fullName.toLowerCase().contains(needle) ||
          (c.phone?.replaceAll(' ', '').contains(needle.replaceAll(' ', '')) ??
              false) ||
          (c.email?.toLowerCase().contains(needle) ?? false),
    ).toList();
  }
}
