// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'geo_area.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GeoArea {

 GeoPoint get southWest; GeoPoint get northEast;
/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeoAreaCopyWith<GeoArea> get copyWith => _$GeoAreaCopyWithImpl<GeoArea>(this as GeoArea, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeoArea&&(identical(other.southWest, southWest) || other.southWest == southWest)&&(identical(other.northEast, northEast) || other.northEast == northEast));
}


@override
int get hashCode => Object.hash(runtimeType,southWest,northEast);

@override
String toString() {
  return 'GeoArea(southWest: $southWest, northEast: $northEast)';
}


}

/// @nodoc
abstract mixin class $GeoAreaCopyWith<$Res>  {
  factory $GeoAreaCopyWith(GeoArea value, $Res Function(GeoArea) _then) = _$GeoAreaCopyWithImpl;
@useResult
$Res call({
 GeoPoint southWest, GeoPoint northEast
});


$GeoPointCopyWith<$Res> get southWest;$GeoPointCopyWith<$Res> get northEast;

}
/// @nodoc
class _$GeoAreaCopyWithImpl<$Res>
    implements $GeoAreaCopyWith<$Res> {
  _$GeoAreaCopyWithImpl(this._self, this._then);

  final GeoArea _self;
  final $Res Function(GeoArea) _then;

/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? southWest = null,Object? northEast = null,}) {
  return _then(_self.copyWith(
southWest: null == southWest ? _self.southWest : southWest // ignore: cast_nullable_to_non_nullable
as GeoPoint,northEast: null == northEast ? _self.northEast : northEast // ignore: cast_nullable_to_non_nullable
as GeoPoint,
  ));
}
/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get southWest {
  
  return $GeoPointCopyWith<$Res>(_self.southWest, (value) {
    return _then(_self.copyWith(southWest: value));
  });
}/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get northEast {
  
  return $GeoPointCopyWith<$Res>(_self.northEast, (value) {
    return _then(_self.copyWith(northEast: value));
  });
}
}


/// Adds pattern-matching-related methods to [GeoArea].
extension GeoAreaPatterns on GeoArea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeoArea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeoArea() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeoArea value)  $default,){
final _that = this;
switch (_that) {
case _GeoArea():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeoArea value)?  $default,){
final _that = this;
switch (_that) {
case _GeoArea() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GeoPoint southWest,  GeoPoint northEast)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeoArea() when $default != null:
return $default(_that.southWest,_that.northEast);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GeoPoint southWest,  GeoPoint northEast)  $default,) {final _that = this;
switch (_that) {
case _GeoArea():
return $default(_that.southWest,_that.northEast);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GeoPoint southWest,  GeoPoint northEast)?  $default,) {final _that = this;
switch (_that) {
case _GeoArea() when $default != null:
return $default(_that.southWest,_that.northEast);case _:
  return null;

}
}

}

/// @nodoc


class _GeoArea extends GeoArea {
  const _GeoArea({required this.southWest, required this.northEast}): super._();
  

@override final  GeoPoint southWest;
@override final  GeoPoint northEast;

/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeoAreaCopyWith<_GeoArea> get copyWith => __$GeoAreaCopyWithImpl<_GeoArea>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeoArea&&(identical(other.southWest, southWest) || other.southWest == southWest)&&(identical(other.northEast, northEast) || other.northEast == northEast));
}


@override
int get hashCode => Object.hash(runtimeType,southWest,northEast);

@override
String toString() {
  return 'GeoArea(southWest: $southWest, northEast: $northEast)';
}


}

/// @nodoc
abstract mixin class _$GeoAreaCopyWith<$Res> implements $GeoAreaCopyWith<$Res> {
  factory _$GeoAreaCopyWith(_GeoArea value, $Res Function(_GeoArea) _then) = __$GeoAreaCopyWithImpl;
@override @useResult
$Res call({
 GeoPoint southWest, GeoPoint northEast
});


@override $GeoPointCopyWith<$Res> get southWest;@override $GeoPointCopyWith<$Res> get northEast;

}
/// @nodoc
class __$GeoAreaCopyWithImpl<$Res>
    implements _$GeoAreaCopyWith<$Res> {
  __$GeoAreaCopyWithImpl(this._self, this._then);

  final _GeoArea _self;
  final $Res Function(_GeoArea) _then;

/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? southWest = null,Object? northEast = null,}) {
  return _then(_GeoArea(
southWest: null == southWest ? _self.southWest : southWest // ignore: cast_nullable_to_non_nullable
as GeoPoint,northEast: null == northEast ? _self.northEast : northEast // ignore: cast_nullable_to_non_nullable
as GeoPoint,
  ));
}

/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get southWest {
  
  return $GeoPointCopyWith<$Res>(_self.southWest, (value) {
    return _then(_self.copyWith(southWest: value));
  });
}/// Create a copy of GeoArea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get northEast {
  
  return $GeoPointCopyWith<$Res>(_self.northEast, (value) {
    return _then(_self.copyWith(northEast: value));
  });
}
}

// dart format on
