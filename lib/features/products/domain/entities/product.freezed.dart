// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Product {

 String get id; String get businessId; String get name; String get sku;@MoneyConverter() int get costPrice;@MoneyConverter() int get sellingPrice; int get stockQuantity; int get lowStockThreshold; DateTime get createdAt; DateTime get updatedAt; String? get categoryId;@JsonKey(readValue: _readCategoryName) String? get categoryName; String? get supplierId;@JsonKey(readValue: _readSupplierName) String? get supplierName; String? get description; String? get barcode; String get unit; ProductStatus get status; String? get imagePath;@JsonKey(includeFromJson: false, includeToJson: false) String? get imageUrl; DateTime? get archivedAt;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);

  /// Serializes this Product to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Product;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.businessId, _this.businessId) || other.businessId == _this.businessId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sku, _this.sku) || other.sku == _this.sku)&&(identical(other.costPrice, _this.costPrice) || other.costPrice == _this.costPrice)&&(identical(other.sellingPrice, _this.sellingPrice) || other.sellingPrice == _this.sellingPrice)&&(identical(other.stockQuantity, _this.stockQuantity) || other.stockQuantity == _this.stockQuantity)&&(identical(other.lowStockThreshold, _this.lowStockThreshold) || other.lowStockThreshold == _this.lowStockThreshold)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.categoryName, _this.categoryName) || other.categoryName == _this.categoryName)&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.supplierName, _this.supplierName) || other.supplierName == _this.supplierName)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.imagePath, _this.imagePath) || other.imagePath == _this.imagePath)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.archivedAt, _this.archivedAt) || other.archivedAt == _this.archivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Product;
  return Object.hashAll([runtimeType,_this.id,_this.businessId,_this.name,_this.sku,_this.costPrice,_this.sellingPrice,_this.stockQuantity,_this.lowStockThreshold,_this.createdAt,_this.updatedAt,_this.categoryId,_this.categoryName,_this.supplierId,_this.supplierName,_this.description,_this.barcode,_this.unit,_this.status,_this.imagePath,_this.imageUrl,_this.archivedAt]);
}

@override
String toString() {
  final _this = this as Product;
  return 'Product(id: ${_this.id}, businessId: ${_this.businessId}, name: ${_this.name}, sku: ${_this.sku}, costPrice: ${_this.costPrice}, sellingPrice: ${_this.sellingPrice}, stockQuantity: ${_this.stockQuantity}, lowStockThreshold: ${_this.lowStockThreshold}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, categoryId: ${_this.categoryId}, categoryName: ${_this.categoryName}, supplierId: ${_this.supplierId}, supplierName: ${_this.supplierName}, description: ${_this.description}, barcode: ${_this.barcode}, unit: ${_this.unit}, status: ${_this.status}, imagePath: ${_this.imagePath}, imageUrl: ${_this.imageUrl}, archivedAt: ${_this.archivedAt})';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, String businessId, String name, String sku,@MoneyConverter() int costPrice,@MoneyConverter() int sellingPrice, int stockQuantity, int lowStockThreshold, DateTime createdAt, DateTime updatedAt, String? categoryId,@JsonKey(readValue: _readCategoryName) String? categoryName, String? supplierId,@JsonKey(readValue: _readSupplierName) String? supplierName, String? description, String? barcode, String unit, ProductStatus status, String? imagePath,@JsonKey(includeFromJson: false, includeToJson: false) String? imageUrl, DateTime? archivedAt
});




}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? businessId = null,Object? name = null,Object? sku = null,Object? costPrice = null,Object? sellingPrice = null,Object? stockQuantity = null,Object? lowStockThreshold = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? categoryName = freezed,Object? supplierId = freezed,Object? supplierName = freezed,Object? description = freezed,Object? barcode = freezed,Object? unit = null,Object? status = null,Object? imagePath = freezed,Object? imageUrl = freezed,Object? archivedAt = freezed,}) {
  return _then(Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,costPrice: null == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as int,sellingPrice: null == sellingPrice ? _self.sellingPrice : sellingPrice // ignore: cast_nullable_to_non_nullable
as int,stockQuantity: null == stockQuantity ? _self.stockQuantity : stockQuantity // ignore: cast_nullable_to_non_nullable
as int,lowStockThreshold: null == lowStockThreshold ? _self.lowStockThreshold : lowStockThreshold // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String?,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProductStatus,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String businessId,  String name,  String sku, @MoneyConverter()  int costPrice, @MoneyConverter()  int sellingPrice,  int stockQuantity,  int lowStockThreshold,  DateTime createdAt,  DateTime updatedAt,  String? categoryId, @JsonKey(readValue: _readCategoryName)  String? categoryName,  String? supplierId, @JsonKey(readValue: _readSupplierName)  String? supplierName,  String? description,  String? barcode,  String unit,  ProductStatus status,  String? imagePath, @JsonKey(includeFromJson: false, includeToJson: false)  String? imageUrl,  DateTime? archivedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.businessId,_that.name,_that.sku,_that.costPrice,_that.sellingPrice,_that.stockQuantity,_that.lowStockThreshold,_that.createdAt,_that.updatedAt,_that.categoryId,_that.categoryName,_that.supplierId,_that.supplierName,_that.description,_that.barcode,_that.unit,_that.status,_that.imagePath,_that.imageUrl,_that.archivedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String businessId,  String name,  String sku, @MoneyConverter()  int costPrice, @MoneyConverter()  int sellingPrice,  int stockQuantity,  int lowStockThreshold,  DateTime createdAt,  DateTime updatedAt,  String? categoryId, @JsonKey(readValue: _readCategoryName)  String? categoryName,  String? supplierId, @JsonKey(readValue: _readSupplierName)  String? supplierName,  String? description,  String? barcode,  String unit,  ProductStatus status,  String? imagePath, @JsonKey(includeFromJson: false, includeToJson: false)  String? imageUrl,  DateTime? archivedAt)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.businessId,_that.name,_that.sku,_that.costPrice,_that.sellingPrice,_that.stockQuantity,_that.lowStockThreshold,_that.createdAt,_that.updatedAt,_that.categoryId,_that.categoryName,_that.supplierId,_that.supplierName,_that.description,_that.barcode,_that.unit,_that.status,_that.imagePath,_that.imageUrl,_that.archivedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String businessId,  String name,  String sku, @MoneyConverter()  int costPrice, @MoneyConverter()  int sellingPrice,  int stockQuantity,  int lowStockThreshold,  DateTime createdAt,  DateTime updatedAt,  String? categoryId, @JsonKey(readValue: _readCategoryName)  String? categoryName,  String? supplierId, @JsonKey(readValue: _readSupplierName)  String? supplierName,  String? description,  String? barcode,  String unit,  ProductStatus status,  String? imagePath, @JsonKey(includeFromJson: false, includeToJson: false)  String? imageUrl,  DateTime? archivedAt)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.businessId,_that.name,_that.sku,_that.costPrice,_that.sellingPrice,_that.stockQuantity,_that.lowStockThreshold,_that.createdAt,_that.updatedAt,_that.categoryId,_that.categoryName,_that.supplierId,_that.supplierName,_that.description,_that.barcode,_that.unit,_that.status,_that.imagePath,_that.imageUrl,_that.archivedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Product extends Product {
  const _Product({required this.id, required this.businessId, required this.name, required this.sku, @MoneyConverter() required this.costPrice, @MoneyConverter() required this.sellingPrice, required this.stockQuantity, required this.lowStockThreshold, required this.createdAt, required this.updatedAt, this.categoryId, @JsonKey(readValue: _readCategoryName) this.categoryName, this.supplierId, @JsonKey(readValue: _readSupplierName) this.supplierName, this.description, this.barcode, this.unit = 'pcs', this.status = ProductStatus.active, this.imagePath, @JsonKey(includeFromJson: false, includeToJson: false) this.imageUrl, this.archivedAt}): super._();
  factory _Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

@override final  String id;
@override final  String businessId;
@override final  String name;
@override final  String sku;
@override@MoneyConverter() final  int costPrice;
@override@MoneyConverter() final  int sellingPrice;
@override final  int stockQuantity;
@override final  int lowStockThreshold;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? categoryId;
@override@JsonKey(readValue: _readCategoryName) final  String? categoryName;
@override final  String? supplierId;
@override@JsonKey(readValue: _readSupplierName) final  String? supplierName;
@override final  String? description;
@override final  String? barcode;
@override@JsonKey() final  String unit;
@override@JsonKey() final  ProductStatus status;
@override final  String? imagePath;
@override@JsonKey(includeFromJson: false, includeToJson: false) final  String? imageUrl;
@override final  DateTime? archivedAt;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.name, name) || other.name == name)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.sellingPrice, sellingPrice) || other.sellingPrice == sellingPrice)&&(identical(other.stockQuantity, stockQuantity) || other.stockQuantity == stockQuantity)&&(identical(other.lowStockThreshold, lowStockThreshold) || other.lowStockThreshold == lowStockThreshold)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.description, description) || other.description == description)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.status, status) || other.status == status)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,businessId,name,sku,costPrice,sellingPrice,stockQuantity,lowStockThreshold,createdAt,updatedAt,categoryId,categoryName,supplierId,supplierName,description,barcode,unit,status,imagePath,imageUrl,archivedAt]);
}

@override
String toString() {
    return 'Product(id: $id, businessId: $businessId, name: $name, sku: $sku, costPrice: $costPrice, sellingPrice: $sellingPrice, stockQuantity: $stockQuantity, lowStockThreshold: $lowStockThreshold, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, categoryName: $categoryName, supplierId: $supplierId, supplierName: $supplierName, description: $description, barcode: $barcode, unit: $unit, status: $status, imagePath: $imagePath, imageUrl: $imageUrl, archivedAt: $archivedAt)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String businessId, String name, String sku,@MoneyConverter() int costPrice,@MoneyConverter() int sellingPrice, int stockQuantity, int lowStockThreshold, DateTime createdAt, DateTime updatedAt, String? categoryId,@JsonKey(readValue: _readCategoryName) String? categoryName, String? supplierId,@JsonKey(readValue: _readSupplierName) String? supplierName, String? description, String? barcode, String unit, ProductStatus status, String? imagePath,@JsonKey(includeFromJson: false, includeToJson: false) String? imageUrl, DateTime? archivedAt
});




}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? businessId = null,Object? name = null,Object? sku = null,Object? costPrice = null,Object? sellingPrice = null,Object? stockQuantity = null,Object? lowStockThreshold = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? categoryName = freezed,Object? supplierId = freezed,Object? supplierName = freezed,Object? description = freezed,Object? barcode = freezed,Object? unit = null,Object? status = null,Object? imagePath = freezed,Object? imageUrl = freezed,Object? archivedAt = freezed,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,costPrice: null == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as int,sellingPrice: null == sellingPrice ? _self.sellingPrice : sellingPrice // ignore: cast_nullable_to_non_nullable
as int,stockQuantity: null == stockQuantity ? _self.stockQuantity : stockQuantity // ignore: cast_nullable_to_non_nullable
as int,lowStockThreshold: null == lowStockThreshold ? _self.lowStockThreshold : lowStockThreshold // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,categoryName: freezed == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String?,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String?,supplierName: freezed == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProductStatus,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$ProductDraft {

 String get name; String get sku; int get costPrice; int get sellingPrice; int get lowStockThreshold; String? get barcode; String? get description; String? get categoryId; String? get supplierId; String get unit; ProductStatus get status; int get openingStock;
/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDraftCopyWith<ProductDraft> get copyWith => _$ProductDraftCopyWithImpl<ProductDraft>(this as ProductDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProductDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sku, _this.sku) || other.sku == _this.sku)&&(identical(other.costPrice, _this.costPrice) || other.costPrice == _this.costPrice)&&(identical(other.sellingPrice, _this.sellingPrice) || other.sellingPrice == _this.sellingPrice)&&(identical(other.lowStockThreshold, _this.lowStockThreshold) || other.lowStockThreshold == _this.lowStockThreshold)&&(identical(other.barcode, _this.barcode) || other.barcode == _this.barcode)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.openingStock, _this.openingStock) || other.openingStock == _this.openingStock));
}


@override
int get hashCode {
  final _this = this as ProductDraft;
  return Object.hash(runtimeType,_this.name,_this.sku,_this.costPrice,_this.sellingPrice,_this.lowStockThreshold,_this.barcode,_this.description,_this.categoryId,_this.supplierId,_this.unit,_this.status,_this.openingStock);
}

@override
String toString() {
  final _this = this as ProductDraft;
  return 'ProductDraft(name: ${_this.name}, sku: ${_this.sku}, costPrice: ${_this.costPrice}, sellingPrice: ${_this.sellingPrice}, lowStockThreshold: ${_this.lowStockThreshold}, barcode: ${_this.barcode}, description: ${_this.description}, categoryId: ${_this.categoryId}, supplierId: ${_this.supplierId}, unit: ${_this.unit}, status: ${_this.status}, openingStock: ${_this.openingStock})';
}


}

/// @nodoc
abstract mixin class $ProductDraftCopyWith<$Res>  {
  factory $ProductDraftCopyWith(ProductDraft value, $Res Function(ProductDraft) _then) = _$ProductDraftCopyWithImpl;
@useResult
$Res call({
 String name, String sku, int costPrice, int sellingPrice, int lowStockThreshold, String? barcode, String? description, String? categoryId, String? supplierId, String unit, ProductStatus status, int openingStock
});




}
/// @nodoc
class _$ProductDraftCopyWithImpl<$Res>
    implements $ProductDraftCopyWith<$Res> {
  _$ProductDraftCopyWithImpl(this._self, this._then);

  final ProductDraft _self;
  final $Res Function(ProductDraft) _then;

/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? sku = null,Object? costPrice = null,Object? sellingPrice = null,Object? lowStockThreshold = null,Object? barcode = freezed,Object? description = freezed,Object? categoryId = freezed,Object? supplierId = freezed,Object? unit = null,Object? status = null,Object? openingStock = null,}) {
  return _then(ProductDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,costPrice: null == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as int,sellingPrice: null == sellingPrice ? _self.sellingPrice : sellingPrice // ignore: cast_nullable_to_non_nullable
as int,lowStockThreshold: null == lowStockThreshold ? _self.lowStockThreshold : lowStockThreshold // ignore: cast_nullable_to_non_nullable
as int,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProductStatus,openingStock: null == openingStock ? _self.openingStock : openingStock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductDraft].
extension ProductDraftPatterns on ProductDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductDraft value)  $default,){
final _that = this;
switch (_that) {
case _ProductDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String sku,  int costPrice,  int sellingPrice,  int lowStockThreshold,  String? barcode,  String? description,  String? categoryId,  String? supplierId,  String unit,  ProductStatus status,  int openingStock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
return $default(_that.name,_that.sku,_that.costPrice,_that.sellingPrice,_that.lowStockThreshold,_that.barcode,_that.description,_that.categoryId,_that.supplierId,_that.unit,_that.status,_that.openingStock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String sku,  int costPrice,  int sellingPrice,  int lowStockThreshold,  String? barcode,  String? description,  String? categoryId,  String? supplierId,  String unit,  ProductStatus status,  int openingStock)  $default,) {final _that = this;
switch (_that) {
case _ProductDraft():
return $default(_that.name,_that.sku,_that.costPrice,_that.sellingPrice,_that.lowStockThreshold,_that.barcode,_that.description,_that.categoryId,_that.supplierId,_that.unit,_that.status,_that.openingStock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String sku,  int costPrice,  int sellingPrice,  int lowStockThreshold,  String? barcode,  String? description,  String? categoryId,  String? supplierId,  String unit,  ProductStatus status,  int openingStock)?  $default,) {final _that = this;
switch (_that) {
case _ProductDraft() when $default != null:
return $default(_that.name,_that.sku,_that.costPrice,_that.sellingPrice,_that.lowStockThreshold,_that.barcode,_that.description,_that.categoryId,_that.supplierId,_that.unit,_that.status,_that.openingStock);case _:
  return null;

}
}

}

/// @nodoc


class _ProductDraft implements ProductDraft {
  const _ProductDraft({required this.name, required this.sku, required this.costPrice, required this.sellingPrice, required this.lowStockThreshold, this.barcode, this.description, this.categoryId, this.supplierId, this.unit = 'pcs', this.status = ProductStatus.active, this.openingStock = 0});
  

@override final  String name;
@override final  String sku;
@override final  int costPrice;
@override final  int sellingPrice;
@override final  int lowStockThreshold;
@override final  String? barcode;
@override final  String? description;
@override final  String? categoryId;
@override final  String? supplierId;
@override@JsonKey() final  String unit;
@override@JsonKey() final  ProductStatus status;
@override@JsonKey() final  int openingStock;

/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductDraftCopyWith<_ProductDraft> get copyWith => __$ProductDraftCopyWithImpl<_ProductDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.sku, sku) || other.sku == sku)&&(identical(other.costPrice, costPrice) || other.costPrice == costPrice)&&(identical(other.sellingPrice, sellingPrice) || other.sellingPrice == sellingPrice)&&(identical(other.lowStockThreshold, lowStockThreshold) || other.lowStockThreshold == lowStockThreshold)&&(identical(other.barcode, barcode) || other.barcode == barcode)&&(identical(other.description, description) || other.description == description)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.status, status) || other.status == status)&&(identical(other.openingStock, openingStock) || other.openingStock == openingStock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,sku,costPrice,sellingPrice,lowStockThreshold,barcode,description,categoryId,supplierId,unit,status,openingStock);
}

@override
String toString() {
    return 'ProductDraft(name: $name, sku: $sku, costPrice: $costPrice, sellingPrice: $sellingPrice, lowStockThreshold: $lowStockThreshold, barcode: $barcode, description: $description, categoryId: $categoryId, supplierId: $supplierId, unit: $unit, status: $status, openingStock: $openingStock)';
}


}

/// @nodoc
abstract mixin class _$ProductDraftCopyWith<$Res> implements $ProductDraftCopyWith<$Res> {
  factory _$ProductDraftCopyWith(_ProductDraft value, $Res Function(_ProductDraft) _then) = __$ProductDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, String sku, int costPrice, int sellingPrice, int lowStockThreshold, String? barcode, String? description, String? categoryId, String? supplierId, String unit, ProductStatus status, int openingStock
});




}
/// @nodoc
class __$ProductDraftCopyWithImpl<$Res>
    implements _$ProductDraftCopyWith<$Res> {
  __$ProductDraftCopyWithImpl(this._self, this._then);

  final _ProductDraft _self;
  final $Res Function(_ProductDraft) _then;

/// Create a copy of ProductDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? sku = null,Object? costPrice = null,Object? sellingPrice = null,Object? lowStockThreshold = null,Object? barcode = freezed,Object? description = freezed,Object? categoryId = freezed,Object? supplierId = freezed,Object? unit = null,Object? status = null,Object? openingStock = null,}) {
  return _then(_ProductDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sku: null == sku ? _self.sku : sku // ignore: cast_nullable_to_non_nullable
as String,costPrice: null == costPrice ? _self.costPrice : costPrice // ignore: cast_nullable_to_non_nullable
as int,sellingPrice: null == sellingPrice ? _self.sellingPrice : sellingPrice // ignore: cast_nullable_to_non_nullable
as int,lowStockThreshold: null == lowStockThreshold ? _self.lowStockThreshold : lowStockThreshold // ignore: cast_nullable_to_non_nullable
as int,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProductStatus,openingStock: null == openingStock ? _self.openingStock : openingStock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
