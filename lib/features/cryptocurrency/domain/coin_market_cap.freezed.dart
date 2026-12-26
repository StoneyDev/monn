// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coin_market_cap.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoinMarketCapResponse {

 Map<String, CoinMarketCapCrypto> get data;
/// Create a copy of CoinMarketCapResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoinMarketCapResponseCopyWith<CoinMarketCapResponse> get copyWith => _$CoinMarketCapResponseCopyWithImpl<CoinMarketCapResponse>(this as CoinMarketCapResponse, _$identity);

  /// Serializes this CoinMarketCapResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CoinMarketCapResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoinMarketCapResponse&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CoinMarketCapResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as CoinMarketCapResponse;
  return 'CoinMarketCapResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $CoinMarketCapResponseCopyWith<$Res>  {
  factory $CoinMarketCapResponseCopyWith(CoinMarketCapResponse value, $Res Function(CoinMarketCapResponse) _then) = _$CoinMarketCapResponseCopyWithImpl;
@useResult
$Res call({
 Map<String, CoinMarketCapCrypto> data
});




}
/// @nodoc
class _$CoinMarketCapResponseCopyWithImpl<$Res>
    implements $CoinMarketCapResponseCopyWith<$Res> {
  _$CoinMarketCapResponseCopyWithImpl(this._self, this._then);

  final CoinMarketCapResponse _self;
  final $Res Function(CoinMarketCapResponse) _then;

/// Create a copy of CoinMarketCapResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(CoinMarketCapResponse(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, CoinMarketCapCrypto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CoinMarketCapResponse].
extension CoinMarketCapResponsePatterns on CoinMarketCapResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoinMarketCapResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoinMarketCapResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoinMarketCapResponse value)  $default,){
final _that = this;
switch (_that) {
case _CoinMarketCapResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoinMarketCapResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CoinMarketCapResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, CoinMarketCapCrypto> data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoinMarketCapResponse() when $default != null:
return $default(_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, CoinMarketCapCrypto> data)  $default,) {final _that = this;
switch (_that) {
case _CoinMarketCapResponse():
return $default(_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, CoinMarketCapCrypto> data)?  $default,) {final _that = this;
switch (_that) {
case _CoinMarketCapResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoinMarketCapResponse implements CoinMarketCapResponse {
  const _CoinMarketCapResponse({required  Map<String, CoinMarketCapCrypto> data}): _data = data;
  factory _CoinMarketCapResponse.fromJson(Map<String, dynamic> json) => _$CoinMarketCapResponseFromJson(json);

 final  Map<String, CoinMarketCapCrypto> _data;
@override Map<String, CoinMarketCapCrypto> get data {
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_data);
}


/// Create a copy of CoinMarketCapResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoinMarketCapResponseCopyWith<_CoinMarketCapResponse> get copyWith => __$CoinMarketCapResponseCopyWithImpl<_CoinMarketCapResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoinMarketCapResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoinMarketCapResponse&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'CoinMarketCapResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$CoinMarketCapResponseCopyWith<$Res> implements $CoinMarketCapResponseCopyWith<$Res> {
  factory _$CoinMarketCapResponseCopyWith(_CoinMarketCapResponse value, $Res Function(_CoinMarketCapResponse) _then) = __$CoinMarketCapResponseCopyWithImpl;
@override @useResult
$Res call({
 Map<String, CoinMarketCapCrypto> data
});




}
/// @nodoc
class __$CoinMarketCapResponseCopyWithImpl<$Res>
    implements _$CoinMarketCapResponseCopyWith<$Res> {
  __$CoinMarketCapResponseCopyWithImpl(this._self, this._then);

  final _CoinMarketCapResponse _self;
  final $Res Function(_CoinMarketCapResponse) _then;

/// Create a copy of CoinMarketCapResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(_CoinMarketCapResponse(
data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, CoinMarketCapCrypto>,
  ));
}


}


/// @nodoc
mixin _$CoinMarketCapCrypto {

 int get id; String get name; String get symbol; String get slug; Map<String, Quote> get quote;
/// Create a copy of CoinMarketCapCrypto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoinMarketCapCryptoCopyWith<CoinMarketCapCrypto> get copyWith => _$CoinMarketCapCryptoCopyWithImpl<CoinMarketCapCrypto>(this as CoinMarketCapCrypto, _$identity);

  /// Serializes this CoinMarketCapCrypto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CoinMarketCapCrypto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoinMarketCapCrypto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.symbol, _this.symbol) || other.symbol == _this.symbol)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&const DeepCollectionEquality().equals(other.quote, _this.quote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CoinMarketCapCrypto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.symbol,_this.slug,const DeepCollectionEquality().hash(_this.quote));
}

@override
String toString() {
  final _this = this as CoinMarketCapCrypto;
  return 'CoinMarketCapCrypto(id: ${_this.id}, name: ${_this.name}, symbol: ${_this.symbol}, slug: ${_this.slug}, quote: ${_this.quote})';
}


}

/// @nodoc
abstract mixin class $CoinMarketCapCryptoCopyWith<$Res>  {
  factory $CoinMarketCapCryptoCopyWith(CoinMarketCapCrypto value, $Res Function(CoinMarketCapCrypto) _then) = _$CoinMarketCapCryptoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String symbol, String slug, Map<String, Quote> quote
});




}
/// @nodoc
class _$CoinMarketCapCryptoCopyWithImpl<$Res>
    implements $CoinMarketCapCryptoCopyWith<$Res> {
  _$CoinMarketCapCryptoCopyWithImpl(this._self, this._then);

  final CoinMarketCapCrypto _self;
  final $Res Function(CoinMarketCapCrypto) _then;

/// Create a copy of CoinMarketCapCrypto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? symbol = null,Object? slug = null,Object? quote = null,}) {
  return _then(CoinMarketCapCrypto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,quote: null == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as Map<String, Quote>,
  ));
}

}


/// Adds pattern-matching-related methods to [CoinMarketCapCrypto].
extension CoinMarketCapCryptoPatterns on CoinMarketCapCrypto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoinMarketCapCrypto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoinMarketCapCrypto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoinMarketCapCrypto value)  $default,){
final _that = this;
switch (_that) {
case _CoinMarketCapCrypto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoinMarketCapCrypto value)?  $default,){
final _that = this;
switch (_that) {
case _CoinMarketCapCrypto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String symbol,  String slug,  Map<String, Quote> quote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoinMarketCapCrypto() when $default != null:
return $default(_that.id,_that.name,_that.symbol,_that.slug,_that.quote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String symbol,  String slug,  Map<String, Quote> quote)  $default,) {final _that = this;
switch (_that) {
case _CoinMarketCapCrypto():
return $default(_that.id,_that.name,_that.symbol,_that.slug,_that.quote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String symbol,  String slug,  Map<String, Quote> quote)?  $default,) {final _that = this;
switch (_that) {
case _CoinMarketCapCrypto() when $default != null:
return $default(_that.id,_that.name,_that.symbol,_that.slug,_that.quote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoinMarketCapCrypto implements CoinMarketCapCrypto {
  const _CoinMarketCapCrypto({required this.id, required this.name, required this.symbol, required this.slug, required  Map<String, Quote> quote}): _quote = quote;
  factory _CoinMarketCapCrypto.fromJson(Map<String, dynamic> json) => _$CoinMarketCapCryptoFromJson(json);

@override final  int id;
@override final  String name;
@override final  String symbol;
@override final  String slug;
 final  Map<String, Quote> _quote;
@override Map<String, Quote> get quote {
  if (_quote is EqualUnmodifiableMapView) return _quote;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_quote);
}


/// Create a copy of CoinMarketCapCrypto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoinMarketCapCryptoCopyWith<_CoinMarketCapCrypto> get copyWith => __$CoinMarketCapCryptoCopyWithImpl<_CoinMarketCapCrypto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoinMarketCapCryptoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoinMarketCapCrypto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.slug, slug) || other.slug == slug)&&const DeepCollectionEquality().equals(other.quote, _quote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,symbol,slug,const DeepCollectionEquality().hash(_quote));
}

@override
String toString() {
    return 'CoinMarketCapCrypto(id: $id, name: $name, symbol: $symbol, slug: $slug, quote: $quote)';
}


}

/// @nodoc
abstract mixin class _$CoinMarketCapCryptoCopyWith<$Res> implements $CoinMarketCapCryptoCopyWith<$Res> {
  factory _$CoinMarketCapCryptoCopyWith(_CoinMarketCapCrypto value, $Res Function(_CoinMarketCapCrypto) _then) = __$CoinMarketCapCryptoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String symbol, String slug, Map<String, Quote> quote
});




}
/// @nodoc
class __$CoinMarketCapCryptoCopyWithImpl<$Res>
    implements _$CoinMarketCapCryptoCopyWith<$Res> {
  __$CoinMarketCapCryptoCopyWithImpl(this._self, this._then);

  final _CoinMarketCapCrypto _self;
  final $Res Function(_CoinMarketCapCrypto) _then;

/// Create a copy of CoinMarketCapCrypto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? symbol = null,Object? slug = null,Object? quote = null,}) {
  return _then(_CoinMarketCapCrypto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,quote: null == quote ? _self._quote : quote // ignore: cast_nullable_to_non_nullable
as Map<String, Quote>,
  ));
}


}


/// @nodoc
mixin _$Quote {

 double get price; String get lastUpdated;
/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteCopyWith<Quote> get copyWith => _$QuoteCopyWithImpl<Quote>(this as Quote, _$identity);

  /// Serializes this Quote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Quote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Quote&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.lastUpdated, _this.lastUpdated) || other.lastUpdated == _this.lastUpdated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Quote;
  return Object.hash(runtimeType,_this.price,_this.lastUpdated);
}

@override
String toString() {
  final _this = this as Quote;
  return 'Quote(price: ${_this.price}, lastUpdated: ${_this.lastUpdated})';
}


}

/// @nodoc
abstract mixin class $QuoteCopyWith<$Res>  {
  factory $QuoteCopyWith(Quote value, $Res Function(Quote) _then) = _$QuoteCopyWithImpl;
@useResult
$Res call({
 double price, String lastUpdated
});




}
/// @nodoc
class _$QuoteCopyWithImpl<$Res>
    implements $QuoteCopyWith<$Res> {
  _$QuoteCopyWithImpl(this._self, this._then);

  final Quote _self;
  final $Res Function(Quote) _then;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? price = null,Object? lastUpdated = null,}) {
  return _then(Quote(
price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,lastUpdated: null == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Quote].
extension QuotePatterns on Quote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Quote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Quote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Quote value)  $default,){
final _that = this;
switch (_that) {
case _Quote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Quote value)?  $default,){
final _that = this;
switch (_that) {
case _Quote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double price,  String lastUpdated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that.price,_that.lastUpdated);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double price,  String lastUpdated)  $default,) {final _that = this;
switch (_that) {
case _Quote():
return $default(_that.price,_that.lastUpdated);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double price,  String lastUpdated)?  $default,) {final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that.price,_that.lastUpdated);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Quote implements Quote {
  const _Quote({required this.price, required this.lastUpdated});
  factory _Quote.fromJson(Map<String, dynamic> json) => _$QuoteFromJson(json);

@override final  double price;
@override final  String lastUpdated;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteCopyWith<_Quote> get copyWith => __$QuoteCopyWithImpl<_Quote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Quote&&(identical(other.price, price) || other.price == price)&&(identical(other.lastUpdated, lastUpdated) || other.lastUpdated == lastUpdated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,price,lastUpdated);
}

@override
String toString() {
    return 'Quote(price: $price, lastUpdated: $lastUpdated)';
}


}

/// @nodoc
abstract mixin class _$QuoteCopyWith<$Res> implements $QuoteCopyWith<$Res> {
  factory _$QuoteCopyWith(_Quote value, $Res Function(_Quote) _then) = __$QuoteCopyWithImpl;
@override @useResult
$Res call({
 double price, String lastUpdated
});




}
/// @nodoc
class __$QuoteCopyWithImpl<$Res>
    implements _$QuoteCopyWith<$Res> {
  __$QuoteCopyWithImpl(this._self, this._then);

  final _Quote _self;
  final $Res Function(_Quote) _then;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? price = null,Object? lastUpdated = null,}) {
  return _then(_Quote(
price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,lastUpdated: null == lastUpdated ? _self.lastUpdated : lastUpdated // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
