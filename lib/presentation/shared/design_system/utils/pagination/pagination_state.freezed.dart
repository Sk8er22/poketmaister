// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pagination_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoadMoreState<E> {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadMoreState<E>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LoadMoreState<$E>()';
}


}

/// @nodoc
class $LoadMoreStateCopyWith<E,$Res>  {
$LoadMoreStateCopyWith(LoadMoreState<E> _, $Res Function(LoadMoreState<E>) __);
}


/// Adds pattern-matching-related methods to [LoadMoreState].
extension LoadMoreStatePatterns<E> on LoadMoreState<E> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadMoreIdle<E> value)?  idle,TResult Function( LoadMoreLoading<E> value)?  loading,TResult Function( LoadMoreError<E> value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadMoreIdle() when idle != null:
return idle(_that);case LoadMoreLoading() when loading != null:
return loading(_that);case LoadMoreError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadMoreIdle<E> value)  idle,required TResult Function( LoadMoreLoading<E> value)  loading,required TResult Function( LoadMoreError<E> value)  error,}){
final _that = this;
switch (_that) {
case LoadMoreIdle():
return idle(_that);case LoadMoreLoading():
return loading(_that);case LoadMoreError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadMoreIdle<E> value)?  idle,TResult? Function( LoadMoreLoading<E> value)?  loading,TResult? Function( LoadMoreError<E> value)?  error,}){
final _that = this;
switch (_that) {
case LoadMoreIdle() when idle != null:
return idle(_that);case LoadMoreLoading() when loading != null:
return loading(_that);case LoadMoreError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool hasReachedMax)?  idle,TResult Function()?  loading,TResult Function( E reason)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadMoreIdle() when idle != null:
return idle(_that.hasReachedMax);case LoadMoreLoading() when loading != null:
return loading();case LoadMoreError() when error != null:
return error(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool hasReachedMax)  idle,required TResult Function()  loading,required TResult Function( E reason)  error,}) {final _that = this;
switch (_that) {
case LoadMoreIdle():
return idle(_that.hasReachedMax);case LoadMoreLoading():
return loading();case LoadMoreError():
return error(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool hasReachedMax)?  idle,TResult? Function()?  loading,TResult? Function( E reason)?  error,}) {final _that = this;
switch (_that) {
case LoadMoreIdle() when idle != null:
return idle(_that.hasReachedMax);case LoadMoreLoading() when loading != null:
return loading();case LoadMoreError() when error != null:
return error(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class LoadMoreIdle<E> implements LoadMoreState<E> {
  const LoadMoreIdle({required this.hasReachedMax});
  

 final  bool hasReachedMax;

/// Create a copy of LoadMoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadMoreIdleCopyWith<E, LoadMoreIdle<E>> get copyWith => _$LoadMoreIdleCopyWithImpl<E, LoadMoreIdle<E>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadMoreIdle<E>&&(identical(other.hasReachedMax, hasReachedMax) || other.hasReachedMax == hasReachedMax));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hasReachedMax);
}

@override
String toString() {
    return 'LoadMoreState<$E>.idle(hasReachedMax: $hasReachedMax)';
}


}

/// @nodoc
abstract mixin class $LoadMoreIdleCopyWith<E,$Res> implements $LoadMoreStateCopyWith<E, $Res> {
  factory $LoadMoreIdleCopyWith(LoadMoreIdle<E> value, $Res Function(LoadMoreIdle<E>) _then) = _$LoadMoreIdleCopyWithImpl;
@useResult
$Res call({
 bool hasReachedMax
});




}
/// @nodoc
class _$LoadMoreIdleCopyWithImpl<E,$Res>
    implements $LoadMoreIdleCopyWith<E, $Res> {
  _$LoadMoreIdleCopyWithImpl(this._self, this._then);

  final LoadMoreIdle<E> _self;
  final $Res Function(LoadMoreIdle<E>) _then;

/// Create a copy of LoadMoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? hasReachedMax = null,}) {
  return _then(LoadMoreIdle<E>(
hasReachedMax: null == hasReachedMax ? _self.hasReachedMax : hasReachedMax // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class LoadMoreLoading<E> implements LoadMoreState<E> {
  const LoadMoreLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadMoreLoading<E>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LoadMoreState<$E>.loading()';
}


}




/// @nodoc


class LoadMoreError<E> implements LoadMoreState<E> {
  const LoadMoreError({required this.reason});
  

 final  E reason;

/// Create a copy of LoadMoreState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadMoreErrorCopyWith<E, LoadMoreError<E>> get copyWith => _$LoadMoreErrorCopyWithImpl<E, LoadMoreError<E>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadMoreError<E>&&const DeepCollectionEquality().equals(other.reason, reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(reason));
}

@override
String toString() {
    return 'LoadMoreState<$E>.error(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $LoadMoreErrorCopyWith<E,$Res> implements $LoadMoreStateCopyWith<E, $Res> {
  factory $LoadMoreErrorCopyWith(LoadMoreError<E> value, $Res Function(LoadMoreError<E>) _then) = _$LoadMoreErrorCopyWithImpl;
@useResult
$Res call({
 E reason
});




}
/// @nodoc
class _$LoadMoreErrorCopyWithImpl<E,$Res>
    implements $LoadMoreErrorCopyWith<E, $Res> {
  _$LoadMoreErrorCopyWithImpl(this._self, this._then);

  final LoadMoreError<E> _self;
  final $Res Function(LoadMoreError<E>) _then;

/// Create a copy of LoadMoreState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = freezed,}) {
  return _then(LoadMoreError<E>(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as E,
  ));
}


}

// dart format on
