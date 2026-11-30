// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DataError {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DataError);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $DataErrorCopyWith<$Res>  {
$DataErrorCopyWith(DataError _, $Res Function(DataError) __);
}


/// Adds pattern-matching-related methods to [DataError].
extension DataErrorPatterns on DataError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Unknown value)?  unknown,TResult Function( _ApiError value)?  apiError,TResult Function( _NotFound value)?  notFound,TResult Function( _NoInternet value)?  noInternet,TResult Function( _BadInternet value)?  badInternet,TResult Function( _ServerTimeout value)?  serverTimeout,TResult Function( _BadCertificate value)?  badCertificate,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Unknown() when unknown != null:
return unknown(_that);case _ApiError() when apiError != null:
return apiError(_that);case _NotFound() when notFound != null:
return notFound(_that);case _NoInternet() when noInternet != null:
return noInternet(_that);case _BadInternet() when badInternet != null:
return badInternet(_that);case _ServerTimeout() when serverTimeout != null:
return serverTimeout(_that);case _BadCertificate() when badCertificate != null:
return badCertificate(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Unknown value)  unknown,required TResult Function( _ApiError value)  apiError,required TResult Function( _NotFound value)  notFound,required TResult Function( _NoInternet value)  noInternet,required TResult Function( _BadInternet value)  badInternet,required TResult Function( _ServerTimeout value)  serverTimeout,required TResult Function( _BadCertificate value)  badCertificate,}){
final _that = this;
switch (_that) {
case _Unknown():
return unknown(_that);case _ApiError():
return apiError(_that);case _NotFound():
return notFound(_that);case _NoInternet():
return noInternet(_that);case _BadInternet():
return badInternet(_that);case _ServerTimeout():
return serverTimeout(_that);case _BadCertificate():
return badCertificate(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Unknown value)?  unknown,TResult? Function( _ApiError value)?  apiError,TResult? Function( _NotFound value)?  notFound,TResult? Function( _NoInternet value)?  noInternet,TResult? Function( _BadInternet value)?  badInternet,TResult? Function( _ServerTimeout value)?  serverTimeout,TResult? Function( _BadCertificate value)?  badCertificate,}){
final _that = this;
switch (_that) {
case _Unknown() when unknown != null:
return unknown(_that);case _ApiError() when apiError != null:
return apiError(_that);case _NotFound() when notFound != null:
return notFound(_that);case _NoInternet() when noInternet != null:
return noInternet(_that);case _BadInternet() when badInternet != null:
return badInternet(_that);case _ServerTimeout() when serverTimeout != null:
return serverTimeout(_that);case _BadCertificate() when badCertificate != null:
return badCertificate(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Object? error)?  unknown,TResult Function( int code,  String reason)?  apiError,TResult Function()?  notFound,TResult Function()?  noInternet,TResult Function()?  badInternet,TResult Function()?  serverTimeout,TResult Function()?  badCertificate,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Unknown() when unknown != null:
return unknown(_that.error);case _ApiError() when apiError != null:
return apiError(_that.code,_that.reason);case _NotFound() when notFound != null:
return notFound();case _NoInternet() when noInternet != null:
return noInternet();case _BadInternet() when badInternet != null:
return badInternet();case _ServerTimeout() when serverTimeout != null:
return serverTimeout();case _BadCertificate() when badCertificate != null:
return badCertificate();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Object? error)  unknown,required TResult Function( int code,  String reason)  apiError,required TResult Function()  notFound,required TResult Function()  noInternet,required TResult Function()  badInternet,required TResult Function()  serverTimeout,required TResult Function()  badCertificate,}) {final _that = this;
switch (_that) {
case _Unknown():
return unknown(_that.error);case _ApiError():
return apiError(_that.code,_that.reason);case _NotFound():
return notFound();case _NoInternet():
return noInternet();case _BadInternet():
return badInternet();case _ServerTimeout():
return serverTimeout();case _BadCertificate():
return badCertificate();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Object? error)?  unknown,TResult? Function( int code,  String reason)?  apiError,TResult? Function()?  notFound,TResult? Function()?  noInternet,TResult? Function()?  badInternet,TResult? Function()?  serverTimeout,TResult? Function()?  badCertificate,}) {final _that = this;
switch (_that) {
case _Unknown() when unknown != null:
return unknown(_that.error);case _ApiError() when apiError != null:
return apiError(_that.code,_that.reason);case _NotFound() when notFound != null:
return notFound();case _NoInternet() when noInternet != null:
return noInternet();case _BadInternet() when badInternet != null:
return badInternet();case _ServerTimeout() when serverTimeout != null:
return serverTimeout();case _BadCertificate() when badCertificate != null:
return badCertificate();case _:
  return null;

}
}

}

/// @nodoc


class _Unknown extends DataError {
  const _Unknown({this.error}): super._();
  

 final  Object? error;

/// Create a copy of DataError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnknownCopyWith<_Unknown> get copyWith => __$UnknownCopyWithImpl<_Unknown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Unknown&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error));
}



}

/// @nodoc
abstract mixin class _$UnknownCopyWith<$Res> implements $DataErrorCopyWith<$Res> {
  factory _$UnknownCopyWith(_Unknown value, $Res Function(_Unknown) _then) = __$UnknownCopyWithImpl;
@useResult
$Res call({
 Object? error
});




}
/// @nodoc
class __$UnknownCopyWithImpl<$Res>
    implements _$UnknownCopyWith<$Res> {
  __$UnknownCopyWithImpl(this._self, this._then);

  final _Unknown _self;
  final $Res Function(_Unknown) _then;

/// Create a copy of DataError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = freezed,}) {
  return _then(_Unknown(
error: freezed == error ? _self.error : error ,
  ));
}


}

/// @nodoc


class _ApiError extends DataError {
  const _ApiError({required this.code, required this.reason}): super._();
  

 final  int code;
 final  String reason;

/// Create a copy of DataError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiErrorCopyWith<_ApiError> get copyWith => __$ApiErrorCopyWithImpl<_ApiError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiError&&(identical(other.code, code) || other.code == code)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,reason);
}



}

/// @nodoc
abstract mixin class _$ApiErrorCopyWith<$Res> implements $DataErrorCopyWith<$Res> {
  factory _$ApiErrorCopyWith(_ApiError value, $Res Function(_ApiError) _then) = __$ApiErrorCopyWithImpl;
@useResult
$Res call({
 int code, String reason
});




}
/// @nodoc
class __$ApiErrorCopyWithImpl<$Res>
    implements _$ApiErrorCopyWith<$Res> {
  __$ApiErrorCopyWithImpl(this._self, this._then);

  final _ApiError _self;
  final $Res Function(_ApiError) _then;

/// Create a copy of DataError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? reason = null,}) {
  return _then(_ApiError(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _NotFound extends DataError {
  const _NotFound(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotFound);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class _NoInternet extends DataError {
  const _NoInternet(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoInternet);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class _BadInternet extends DataError {
  const _BadInternet(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BadInternet);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class _ServerTimeout extends DataError {
  const _ServerTimeout(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerTimeout);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class _BadCertificate extends DataError {
  const _BadCertificate(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BadCertificate);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
