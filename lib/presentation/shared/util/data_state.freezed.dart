// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DataState<T,Y> {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DataState<T, Y>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataState<$T, $Y>()';
}


}

/// @nodoc
class $DataStateCopyWith<T,Y,$Res>  {
$DataStateCopyWith(DataState<T, Y> _, $Res Function(DataState<T, Y>) __);
}


/// Adds pattern-matching-related methods to [DataState].
extension DataStatePatterns<T,Y> on DataState<T, Y> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Idle<T, Y> value)?  idle,TResult Function( Loading<T, Y> value)?  loading,TResult Function( Success<T, Y> value)?  success,TResult Function( Failure<T, Y> value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle(_that);case Loading() when loading != null:
return loading(_that);case Success() when success != null:
return success(_that);case Failure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Idle<T, Y> value)  idle,required TResult Function( Loading<T, Y> value)  loading,required TResult Function( Success<T, Y> value)  success,required TResult Function( Failure<T, Y> value)  failure,}){
final _that = this;
switch (_that) {
case Idle():
return idle(_that);case Loading():
return loading(_that);case Success():
return success(_that);case Failure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Idle<T, Y> value)?  idle,TResult? Function( Loading<T, Y> value)?  loading,TResult? Function( Success<T, Y> value)?  success,TResult? Function( Failure<T, Y> value)?  failure,}){
final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle(_that);case Loading() when loading != null:
return loading(_that);case Success() when success != null:
return success(_that);case Failure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  loading,TResult Function( T data)?  success,TResult Function( Y reason)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle();case Loading() when loading != null:
return loading();case Success() when success != null:
return success(_that.data);case Failure() when failure != null:
return failure(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  loading,required TResult Function( T data)  success,required TResult Function( Y reason)  failure,}) {final _that = this;
switch (_that) {
case Idle():
return idle();case Loading():
return loading();case Success():
return success(_that.data);case Failure():
return failure(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  loading,TResult? Function( T data)?  success,TResult? Function( Y reason)?  failure,}) {final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle();case Loading() when loading != null:
return loading();case Success() when success != null:
return success(_that.data);case Failure() when failure != null:
return failure(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class Idle<T,Y> implements DataState<T, Y> {
  const Idle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Idle<T, Y>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataState<$T, $Y>.idle()';
}


}




/// @nodoc


class Loading<T,Y> implements DataState<T, Y> {
  const Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Loading<T, Y>);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DataState<$T, $Y>.loading()';
}


}




/// @nodoc


class Success<T,Y> implements DataState<T, Y> {
  const Success({required this.data});
  

 final  T data;

/// Create a copy of DataState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuccessCopyWith<T, Y, Success<T, Y>> get copyWith => _$SuccessCopyWithImpl<T, Y, Success<T, Y>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Success<T, Y>&&const DeepCollectionEquality().equals(other.data, data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(data));
}

@override
String toString() {
    return 'DataState<$T, $Y>.success(data: $data)';
}


}

/// @nodoc
abstract mixin class $SuccessCopyWith<T,Y,$Res> implements $DataStateCopyWith<T, Y, $Res> {
  factory $SuccessCopyWith(Success<T, Y> value, $Res Function(Success<T, Y>) _then) = _$SuccessCopyWithImpl;
@useResult
$Res call({
 T data
});




}
/// @nodoc
class _$SuccessCopyWithImpl<T,Y,$Res>
    implements $SuccessCopyWith<T, Y, $Res> {
  _$SuccessCopyWithImpl(this._self, this._then);

  final Success<T, Y> _self;
  final $Res Function(Success<T, Y>) _then;

/// Create a copy of DataState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(Success<T, Y>(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as T,
  ));
}


}

/// @nodoc


class Failure<T,Y> implements DataState<T, Y> {
  const Failure({required this.reason});
  

 final  Y reason;

/// Create a copy of DataState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureCopyWith<T, Y, Failure<T, Y>> get copyWith => _$FailureCopyWithImpl<T, Y, Failure<T, Y>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure<T, Y>&&const DeepCollectionEquality().equals(other.reason, reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(reason));
}

@override
String toString() {
    return 'DataState<$T, $Y>.failure(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $FailureCopyWith<T,Y,$Res> implements $DataStateCopyWith<T, Y, $Res> {
  factory $FailureCopyWith(Failure<T, Y> value, $Res Function(Failure<T, Y>) _then) = _$FailureCopyWithImpl;
@useResult
$Res call({
 Y reason
});




}
/// @nodoc
class _$FailureCopyWithImpl<T,Y,$Res>
    implements $FailureCopyWith<T, Y, $Res> {
  _$FailureCopyWithImpl(this._self, this._then);

  final Failure<T, Y> _self;
  final $Res Function(Failure<T, Y>) _then;

/// Create a copy of DataState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = freezed,}) {
  return _then(Failure<T, Y>(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as Y,
  ));
}


}

// dart format on
