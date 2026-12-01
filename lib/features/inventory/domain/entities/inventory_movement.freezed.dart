// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inventory_movement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InventoryMovement {

 String get id; String get productId; MovementType get movementType; int get quantityChange; int get quantityBefore; int get quantityAfter; String get reason; DateTime get createdAt;@JsonKey(readValue: _readProductField) String? get productName;@JsonKey(readValue: _readProductField) String? get productUnit; String? get notes; String? get saleId;
/// Create a copy of InventoryMovement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventoryMovementCopyWith<InventoryMovement> get copyWith => _$InventoryMovementCopyWithImpl<InventoryMovement>(this as InventoryMovement, _$identity);

  /// Serializes this InventoryMovement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InventoryMovement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventoryMovement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.movementType, _this.movementType) || other.movementType == _this.movementType)&&(identical(other.quantityChange, _this.quantityChange) || other.quantityChange == _this.quantityChange)&&(identical(other.quantityBefore, _this.quantityBefore) || other.quantityBefore == _this.quantityBefore)&&(identical(other.quantityAfter, _this.quantityAfter) || other.quantityAfter == _this.quantityAfter)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.productUnit, _this.productUnit) || other.productUnit == _this.productUnit)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.saleId, _this.saleId) || other.saleId == _this.saleId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InventoryMovement;
  return Object.hash(runtimeType,_this.id,_this.productId,_this.movementType,_this.quantityChange,_this.quantityBefore,_this.quantityAfter,_this.reason,_this.createdAt,_this.productName,_this.productUnit,_this.notes,_this.saleId);
}

@override
String toString() {
  final _this = this as InventoryMovement;
  return 'InventoryMovement(id: ${_this.id}, productId: ${_this.productId}, movementType: ${_this.movementType}, quantityChange: ${_this.quantityChange}, quantityBefore: ${_this.quantityBefore}, quantityAfter: ${_this.quantityAfter}, reason: ${_this.reason}, createdAt: ${_this.createdAt}, productName: ${_this.productName}, productUnit: ${_this.productUnit}, notes: ${_this.notes}, saleId: ${_this.saleId})';
}


}

/// @nodoc
abstract mixin class $InventoryMovementCopyWith<$Res>  {
  factory $InventoryMovementCopyWith(InventoryMovement value, $Res Function(InventoryMovement) _then) = _$InventoryMovementCopyWithImpl;
@useResult
$Res call({
 String id, String productId, MovementType movementType, int quantityChange, int quantityBefore, int quantityAfter, String reason, DateTime createdAt,@JsonKey(readValue: _readProductField) String? productName,@JsonKey(readValue: _readProductField) String? productUnit, String? notes, String? saleId
});




}
/// @nodoc
class _$InventoryMovementCopyWithImpl<$Res>
    implements $InventoryMovementCopyWith<$Res> {
  _$InventoryMovementCopyWithImpl(this._self, this._then);

  final InventoryMovement _self;
  final $Res Function(InventoryMovement) _then;

/// Create a copy of InventoryMovement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? movementType = null,Object? quantityChange = null,Object? quantityBefore = null,Object? quantityAfter = null,Object? reason = null,Object? createdAt = null,Object? productName = freezed,Object? productUnit = freezed,Object? notes = freezed,Object? saleId = freezed,}) {
  return _then(InventoryMovement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,movementType: null == movementType ? _self.movementType : movementType // ignore: cast_nullable_to_non_nullable
as MovementType,quantityChange: null == quantityChange ? _self.quantityChange : quantityChange // ignore: cast_nullable_to_non_nullable
as int,quantityBefore: null == quantityBefore ? _self.quantityBefore : quantityBefore // ignore: cast_nullable_to_non_nullable
as int,quantityAfter: null == quantityAfter ? _self.quantityAfter : quantityAfter // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,productUnit: freezed == productUnit ? _self.productUnit : productUnit // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,saleId: freezed == saleId ? _self.saleId : saleId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [InventoryMovement].
extension InventoryMovementPatterns on InventoryMovement {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InventoryMovement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InventoryMovement() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InventoryMovement value)  $default,){
final _that = this;
switch (_that) {
case _InventoryMovement():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InventoryMovement value)?  $default,){
final _that = this;
switch (_that) {
case _InventoryMovement() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String productId,  MovementType movementType,  int quantityChange,  int quantityBefore,  int quantityAfter,  String reason,  DateTime createdAt, @JsonKey(readValue: _readProductField)  String? productName, @JsonKey(readValue: _readProductField)  String? productUnit,  String? notes,  String? saleId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InventoryMovement() when $default != null:
return $default(_that.id,_that.productId,_that.movementType,_that.quantityChange,_that.quantityBefore,_that.quantityAfter,_that.reason,_that.createdAt,_that.productName,_that.productUnit,_that.notes,_that.saleId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String productId,  MovementType movementType,  int quantityChange,  int quantityBefore,  int quantityAfter,  String reason,  DateTime createdAt, @JsonKey(readValue: _readProductField)  String? productName, @JsonKey(readValue: _readProductField)  String? productUnit,  String? notes,  String? saleId)  $default,) {final _that = this;
switch (_that) {
case _InventoryMovement():
return $default(_that.id,_that.productId,_that.movementType,_that.quantityChange,_that.quantityBefore,_that.quantityAfter,_that.reason,_that.createdAt,_that.productName,_that.productUnit,_that.notes,_that.saleId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String productId,  MovementType movementType,  int quantityChange,  int quantityBefore,  int quantityAfter,  String reason,  DateTime createdAt, @JsonKey(readValue: _readProductField)  String? productName, @JsonKey(readValue: _readProductField)  String? productUnit,  String? notes,  String? saleId)?  $default,) {final _that = this;
switch (_that) {
case _InventoryMovement() when $default != null:
return $default(_that.id,_that.productId,_that.movementType,_that.quantityChange,_that.quantityBefore,_that.quantityAfter,_that.reason,_that.createdAt,_that.productName,_that.productUnit,_that.notes,_that.saleId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InventoryMovement implements InventoryMovement {
  const _InventoryMovement({required this.id, required this.productId, required this.movementType, required this.quantityChange, required this.quantityBefore, required this.quantityAfter, required this.reason, required this.createdAt, @JsonKey(readValue: _readProductField) this.productName, @JsonKey(readValue: _readProductField) this.productUnit, this.notes, this.saleId});
  factory _InventoryMovement.fromJson(Map<String, dynamic> json) => _$InventoryMovementFromJson(json);

@override final  String id;
@override final  String productId;
@override final  MovementType movementType;
@override final  int quantityChange;
@override final  int quantityBefore;
@override final  int quantityAfter;
@override final  String reason;
@override final  DateTime createdAt;
@override@JsonKey(readValue: _readProductField) final  String? productName;
@override@JsonKey(readValue: _readProductField) final  String? productUnit;
@override final  String? notes;
@override final  String? saleId;

/// Create a copy of InventoryMovement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventoryMovementCopyWith<_InventoryMovement> get copyWith => __$InventoryMovementCopyWithImpl<_InventoryMovement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InventoryMovementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventoryMovement&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.movementType, movementType) || other.movementType == movementType)&&(identical(other.quantityChange, quantityChange) || other.quantityChange == quantityChange)&&(identical(other.quantityBefore, quantityBefore) || other.quantityBefore == quantityBefore)&&(identical(other.quantityAfter, quantityAfter) || other.quantityAfter == quantityAfter)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productUnit, productUnit) || other.productUnit == productUnit)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.saleId, saleId) || other.saleId == saleId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,productId,movementType,quantityChange,quantityBefore,quantityAfter,reason,createdAt,productName,productUnit,notes,saleId);
}

@override
String toString() {
    return 'InventoryMovement(id: $id, productId: $productId, movementType: $movementType, quantityChange: $quantityChange, quantityBefore: $quantityBefore, quantityAfter: $quantityAfter, reason: $reason, createdAt: $createdAt, productName: $productName, productUnit: $productUnit, notes: $notes, saleId: $saleId)';
}


}

/// @nodoc
abstract mixin class _$InventoryMovementCopyWith<$Res> implements $InventoryMovementCopyWith<$Res> {
  factory _$InventoryMovementCopyWith(_InventoryMovement value, $Res Function(_InventoryMovement) _then) = __$InventoryMovementCopyWithImpl;
@override @useResult
$Res call({
 String id, String productId, MovementType movementType, int quantityChange, int quantityBefore, int quantityAfter, String reason, DateTime createdAt,@JsonKey(readValue: _readProductField) String? productName,@JsonKey(readValue: _readProductField) String? productUnit, String? notes, String? saleId
});




}
/// @nodoc
class __$InventoryMovementCopyWithImpl<$Res>
    implements _$InventoryMovementCopyWith<$Res> {
  __$InventoryMovementCopyWithImpl(this._self, this._then);

  final _InventoryMovement _self;
  final $Res Function(_InventoryMovement) _then;

/// Create a copy of InventoryMovement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? movementType = null,Object? quantityChange = null,Object? quantityBefore = null,Object? quantityAfter = null,Object? reason = null,Object? createdAt = null,Object? productName = freezed,Object? productUnit = freezed,Object? notes = freezed,Object? saleId = freezed,}) {
  return _then(_InventoryMovement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,movementType: null == movementType ? _self.movementType : movementType // ignore: cast_nullable_to_non_nullable
as MovementType,quantityChange: null == quantityChange ? _self.quantityChange : quantityChange // ignore: cast_nullable_to_non_nullable
as int,quantityBefore: null == quantityBefore ? _self.quantityBefore : quantityBefore // ignore: cast_nullable_to_non_nullable
as int,quantityAfter: null == quantityAfter ? _self.quantityAfter : quantityAfter // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,productUnit: freezed == productUnit ? _self.productUnit : productUnit // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,saleId: freezed == saleId ? _self.saleId : saleId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
