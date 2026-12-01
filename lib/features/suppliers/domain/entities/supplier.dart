import 'package:freezed_annotation/freezed_annotation.dart';

part 'supplier.freezed.dart';
part 'supplier.g.dart';

@freezed
abstract class Supplier with _$Supplier {
  const factory Supplier({
    required String id,
    required String name,
    String? contactPerson,
    String? phone,
    String? email,
    String? address,
    String? notes,
    DateTime? createdAt,
  }) = _Supplier;

  factory Supplier.fromJson(Map<String, dynamic> json) =>
      _$SupplierFromJson(json);
}

/// Form values for creating or updating a supplier.
@freezed
abstract class SupplierDraft with _$SupplierDraft {
  const factory SupplierDraft({
    required String name,
    String? contactPerson,
    String? phone,
    String? email,
    String? address,
    String? notes,
  }) = _SupplierDraft;
}

extension SupplierSearch on List<Supplier> {
  List<Supplier> search(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return this;
    return where(
      (s) =>
          s.name.toLowerCase().contains(needle) ||
          (s.contactPerson?.toLowerCase().contains(needle) ?? false) ||
          (s.phone?.contains(needle) ?? false) ||
          (s.email?.toLowerCase().contains(needle) ?? false),
    ).toList();
  }
}
