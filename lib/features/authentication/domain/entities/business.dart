import 'package:freezed_annotation/freezed_annotation.dart';

part 'business.freezed.dart';
part 'business.g.dart';

@freezed
abstract class Business with _$Business {
  const factory Business({
    required String id,
    required String name,
    required DateTime createdAt,
    @Default('NGN') String currencyCode,
    @Default('Africa/Lagos') String timezone,
    String? phone,
    String? email,
    String? address,
  }) = _Business;

  factory Business.fromJson(Map<String, dynamic> json) =>
      _$BusinessFromJson(json);
}
