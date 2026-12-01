// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailySales {

 DateTime get day;@MoneyConverter() int get total;
/// Create a copy of DailySales
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailySalesCopyWith<DailySales> get copyWith => _$DailySalesCopyWithImpl<DailySales>(this as DailySales, _$identity);

  /// Serializes this DailySales to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailySales;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailySales&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailySales;
  return Object.hash(runtimeType,_this.day,_this.total);
}

@override
String toString() {
  final _this = this as DailySales;
  return 'DailySales(day: ${_this.day}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $DailySalesCopyWith<$Res>  {
  factory $DailySalesCopyWith(DailySales value, $Res Function(DailySales) _then) = _$DailySalesCopyWithImpl;
@useResult
$Res call({
 DateTime day,@MoneyConverter() int total
});




}
/// @nodoc
class _$DailySalesCopyWithImpl<$Res>
    implements $DailySalesCopyWith<$Res> {
  _$DailySalesCopyWithImpl(this._self, this._then);

  final DailySales _self;
  final $Res Function(DailySales) _then;

/// Create a copy of DailySales
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? total = null,}) {
  return _then(DailySales(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DailySales].
extension DailySalesPatterns on DailySales {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailySales value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailySales() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailySales value)  $default,){
final _that = this;
switch (_that) {
case _DailySales():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailySales value)?  $default,){
final _that = this;
switch (_that) {
case _DailySales() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day, @MoneyConverter()  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailySales() when $default != null:
return $default(_that.day,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day, @MoneyConverter()  int total)  $default,) {final _that = this;
switch (_that) {
case _DailySales():
return $default(_that.day,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day, @MoneyConverter()  int total)?  $default,) {final _that = this;
switch (_that) {
case _DailySales() when $default != null:
return $default(_that.day,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailySales implements DailySales {
  const _DailySales({required this.day, @MoneyConverter() required this.total});
  factory _DailySales.fromJson(Map<String, dynamic> json) => _$DailySalesFromJson(json);

@override final  DateTime day;
@override@MoneyConverter() final  int total;

/// Create a copy of DailySales
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailySalesCopyWith<_DailySales> get copyWith => __$DailySalesCopyWithImpl<_DailySales>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailySalesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailySales&&(identical(other.day, day) || other.day == day)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,day,total);
}

@override
String toString() {
    return 'DailySales(day: $day, total: $total)';
}


}

/// @nodoc
abstract mixin class _$DailySalesCopyWith<$Res> implements $DailySalesCopyWith<$Res> {
  factory _$DailySalesCopyWith(_DailySales value, $Res Function(_DailySales) _then) = __$DailySalesCopyWithImpl;
@override @useResult
$Res call({
 DateTime day,@MoneyConverter() int total
});




}
/// @nodoc
class __$DailySalesCopyWithImpl<$Res>
    implements _$DailySalesCopyWith<$Res> {
  __$DailySalesCopyWithImpl(this._self, this._then);

  final _DailySales _self;
  final $Res Function(_DailySales) _then;

/// Create a copy of DailySales
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? total = null,}) {
  return _then(_DailySales(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashboardSummary {

@MoneyConverter() int get todaySalesTotal; int get todaySalesCount;@MoneyConverter() int get totalRevenue; int get totalSalesCount; int get totalProducts;@MoneyConverter() int get inventoryValue; int get lowStockCount; int get outOfStockCount; List<DailySales> get dailySales;
/// Create a copy of DashboardSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardSummaryCopyWith<DashboardSummary> get copyWith => _$DashboardSummaryCopyWithImpl<DashboardSummary>(this as DashboardSummary, _$identity);

  /// Serializes this DashboardSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardSummary&&(identical(other.todaySalesTotal, _this.todaySalesTotal) || other.todaySalesTotal == _this.todaySalesTotal)&&(identical(other.todaySalesCount, _this.todaySalesCount) || other.todaySalesCount == _this.todaySalesCount)&&(identical(other.totalRevenue, _this.totalRevenue) || other.totalRevenue == _this.totalRevenue)&&(identical(other.totalSalesCount, _this.totalSalesCount) || other.totalSalesCount == _this.totalSalesCount)&&(identical(other.totalProducts, _this.totalProducts) || other.totalProducts == _this.totalProducts)&&(identical(other.inventoryValue, _this.inventoryValue) || other.inventoryValue == _this.inventoryValue)&&(identical(other.lowStockCount, _this.lowStockCount) || other.lowStockCount == _this.lowStockCount)&&(identical(other.outOfStockCount, _this.outOfStockCount) || other.outOfStockCount == _this.outOfStockCount)&&const DeepCollectionEquality().equals(other.dailySales, _this.dailySales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardSummary;
  return Object.hash(runtimeType,_this.todaySalesTotal,_this.todaySalesCount,_this.totalRevenue,_this.totalSalesCount,_this.totalProducts,_this.inventoryValue,_this.lowStockCount,_this.outOfStockCount,const DeepCollectionEquality().hash(_this.dailySales));
}

@override
String toString() {
  final _this = this as DashboardSummary;
  return 'DashboardSummary(todaySalesTotal: ${_this.todaySalesTotal}, todaySalesCount: ${_this.todaySalesCount}, totalRevenue: ${_this.totalRevenue}, totalSalesCount: ${_this.totalSalesCount}, totalProducts: ${_this.totalProducts}, inventoryValue: ${_this.inventoryValue}, lowStockCount: ${_this.lowStockCount}, outOfStockCount: ${_this.outOfStockCount}, dailySales: ${_this.dailySales})';
}


}

/// @nodoc
abstract mixin class $DashboardSummaryCopyWith<$Res>  {
  factory $DashboardSummaryCopyWith(DashboardSummary value, $Res Function(DashboardSummary) _then) = _$DashboardSummaryCopyWithImpl;
@useResult
$Res call({
@MoneyConverter() int todaySalesTotal, int todaySalesCount,@MoneyConverter() int totalRevenue, int totalSalesCount, int totalProducts,@MoneyConverter() int inventoryValue, int lowStockCount, int outOfStockCount, List<DailySales> dailySales
});




}
/// @nodoc
class _$DashboardSummaryCopyWithImpl<$Res>
    implements $DashboardSummaryCopyWith<$Res> {
  _$DashboardSummaryCopyWithImpl(this._self, this._then);

  final DashboardSummary _self;
  final $Res Function(DashboardSummary) _then;

/// Create a copy of DashboardSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? todaySalesTotal = null,Object? todaySalesCount = null,Object? totalRevenue = null,Object? totalSalesCount = null,Object? totalProducts = null,Object? inventoryValue = null,Object? lowStockCount = null,Object? outOfStockCount = null,Object? dailySales = null,}) {
  return _then(DashboardSummary(
todaySalesTotal: null == todaySalesTotal ? _self.todaySalesTotal : todaySalesTotal // ignore: cast_nullable_to_non_nullable
as int,todaySalesCount: null == todaySalesCount ? _self.todaySalesCount : todaySalesCount // ignore: cast_nullable_to_non_nullable
as int,totalRevenue: null == totalRevenue ? _self.totalRevenue : totalRevenue // ignore: cast_nullable_to_non_nullable
as int,totalSalesCount: null == totalSalesCount ? _self.totalSalesCount : totalSalesCount // ignore: cast_nullable_to_non_nullable
as int,totalProducts: null == totalProducts ? _self.totalProducts : totalProducts // ignore: cast_nullable_to_non_nullable
as int,inventoryValue: null == inventoryValue ? _self.inventoryValue : inventoryValue // ignore: cast_nullable_to_non_nullable
as int,lowStockCount: null == lowStockCount ? _self.lowStockCount : lowStockCount // ignore: cast_nullable_to_non_nullable
as int,outOfStockCount: null == outOfStockCount ? _self.outOfStockCount : outOfStockCount // ignore: cast_nullable_to_non_nullable
as int,dailySales: null == dailySales ? _self.dailySales : dailySales // ignore: cast_nullable_to_non_nullable
as List<DailySales>,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardSummary].
extension DashboardSummaryPatterns on DashboardSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardSummary value)  $default,){
final _that = this;
switch (_that) {
case _DashboardSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardSummary value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@MoneyConverter()  int todaySalesTotal,  int todaySalesCount, @MoneyConverter()  int totalRevenue,  int totalSalesCount,  int totalProducts, @MoneyConverter()  int inventoryValue,  int lowStockCount,  int outOfStockCount,  List<DailySales> dailySales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardSummary() when $default != null:
return $default(_that.todaySalesTotal,_that.todaySalesCount,_that.totalRevenue,_that.totalSalesCount,_that.totalProducts,_that.inventoryValue,_that.lowStockCount,_that.outOfStockCount,_that.dailySales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@MoneyConverter()  int todaySalesTotal,  int todaySalesCount, @MoneyConverter()  int totalRevenue,  int totalSalesCount,  int totalProducts, @MoneyConverter()  int inventoryValue,  int lowStockCount,  int outOfStockCount,  List<DailySales> dailySales)  $default,) {final _that = this;
switch (_that) {
case _DashboardSummary():
return $default(_that.todaySalesTotal,_that.todaySalesCount,_that.totalRevenue,_that.totalSalesCount,_that.totalProducts,_that.inventoryValue,_that.lowStockCount,_that.outOfStockCount,_that.dailySales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@MoneyConverter()  int todaySalesTotal,  int todaySalesCount, @MoneyConverter()  int totalRevenue,  int totalSalesCount,  int totalProducts, @MoneyConverter()  int inventoryValue,  int lowStockCount,  int outOfStockCount,  List<DailySales> dailySales)?  $default,) {final _that = this;
switch (_that) {
case _DashboardSummary() when $default != null:
return $default(_that.todaySalesTotal,_that.todaySalesCount,_that.totalRevenue,_that.totalSalesCount,_that.totalProducts,_that.inventoryValue,_that.lowStockCount,_that.outOfStockCount,_that.dailySales);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardSummary extends DashboardSummary {
  const _DashboardSummary({@MoneyConverter() required this.todaySalesTotal, required this.todaySalesCount, @MoneyConverter() required this.totalRevenue, required this.totalSalesCount, required this.totalProducts, @MoneyConverter() required this.inventoryValue, required this.lowStockCount, required this.outOfStockCount,  List<DailySales> dailySales = const <DailySales>[]}): _dailySales = dailySales,super._();
  factory _DashboardSummary.fromJson(Map<String, dynamic> json) => _$DashboardSummaryFromJson(json);

@override@MoneyConverter() final  int todaySalesTotal;
@override final  int todaySalesCount;
@override@MoneyConverter() final  int totalRevenue;
@override final  int totalSalesCount;
@override final  int totalProducts;
@override@MoneyConverter() final  int inventoryValue;
@override final  int lowStockCount;
@override final  int outOfStockCount;
 final  List<DailySales> _dailySales;
@override@JsonKey() List<DailySales> get dailySales {
  if (_dailySales is EqualUnmodifiableListView) return _dailySales;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailySales);
}


/// Create a copy of DashboardSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardSummaryCopyWith<_DashboardSummary> get copyWith => __$DashboardSummaryCopyWithImpl<_DashboardSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardSummary&&(identical(other.todaySalesTotal, todaySalesTotal) || other.todaySalesTotal == todaySalesTotal)&&(identical(other.todaySalesCount, todaySalesCount) || other.todaySalesCount == todaySalesCount)&&(identical(other.totalRevenue, totalRevenue) || other.totalRevenue == totalRevenue)&&(identical(other.totalSalesCount, totalSalesCount) || other.totalSalesCount == totalSalesCount)&&(identical(other.totalProducts, totalProducts) || other.totalProducts == totalProducts)&&(identical(other.inventoryValue, inventoryValue) || other.inventoryValue == inventoryValue)&&(identical(other.lowStockCount, lowStockCount) || other.lowStockCount == lowStockCount)&&(identical(other.outOfStockCount, outOfStockCount) || other.outOfStockCount == outOfStockCount)&&const DeepCollectionEquality().equals(other.dailySales, _dailySales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,todaySalesTotal,todaySalesCount,totalRevenue,totalSalesCount,totalProducts,inventoryValue,lowStockCount,outOfStockCount,const DeepCollectionEquality().hash(_dailySales));
}

@override
String toString() {
    return 'DashboardSummary(todaySalesTotal: $todaySalesTotal, todaySalesCount: $todaySalesCount, totalRevenue: $totalRevenue, totalSalesCount: $totalSalesCount, totalProducts: $totalProducts, inventoryValue: $inventoryValue, lowStockCount: $lowStockCount, outOfStockCount: $outOfStockCount, dailySales: $dailySales)';
}


}

/// @nodoc
abstract mixin class _$DashboardSummaryCopyWith<$Res> implements $DashboardSummaryCopyWith<$Res> {
  factory _$DashboardSummaryCopyWith(_DashboardSummary value, $Res Function(_DashboardSummary) _then) = __$DashboardSummaryCopyWithImpl;
@override @useResult
$Res call({
@MoneyConverter() int todaySalesTotal, int todaySalesCount,@MoneyConverter() int totalRevenue, int totalSalesCount, int totalProducts,@MoneyConverter() int inventoryValue, int lowStockCount, int outOfStockCount, List<DailySales> dailySales
});




}
/// @nodoc
class __$DashboardSummaryCopyWithImpl<$Res>
    implements _$DashboardSummaryCopyWith<$Res> {
  __$DashboardSummaryCopyWithImpl(this._self, this._then);

  final _DashboardSummary _self;
  final $Res Function(_DashboardSummary) _then;

/// Create a copy of DashboardSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? todaySalesTotal = null,Object? todaySalesCount = null,Object? totalRevenue = null,Object? totalSalesCount = null,Object? totalProducts = null,Object? inventoryValue = null,Object? lowStockCount = null,Object? outOfStockCount = null,Object? dailySales = null,}) {
  return _then(_DashboardSummary(
todaySalesTotal: null == todaySalesTotal ? _self.todaySalesTotal : todaySalesTotal // ignore: cast_nullable_to_non_nullable
as int,todaySalesCount: null == todaySalesCount ? _self.todaySalesCount : todaySalesCount // ignore: cast_nullable_to_non_nullable
as int,totalRevenue: null == totalRevenue ? _self.totalRevenue : totalRevenue // ignore: cast_nullable_to_non_nullable
as int,totalSalesCount: null == totalSalesCount ? _self.totalSalesCount : totalSalesCount // ignore: cast_nullable_to_non_nullable
as int,totalProducts: null == totalProducts ? _self.totalProducts : totalProducts // ignore: cast_nullable_to_non_nullable
as int,inventoryValue: null == inventoryValue ? _self.inventoryValue : inventoryValue // ignore: cast_nullable_to_non_nullable
as int,lowStockCount: null == lowStockCount ? _self.lowStockCount : lowStockCount // ignore: cast_nullable_to_non_nullable
as int,outOfStockCount: null == outOfStockCount ? _self.outOfStockCount : outOfStockCount // ignore: cast_nullable_to_non_nullable
as int,dailySales: null == dailySales ? _self._dailySales : dailySales // ignore: cast_nullable_to_non_nullable
as List<DailySales>,
  ));
}


}

// dart format on
