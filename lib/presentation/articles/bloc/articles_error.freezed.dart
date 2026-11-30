// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'articles_error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ArticlesError {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticlesError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ArticlesError()';
}


}

/// @nodoc
class $ArticlesErrorCopyWith<$Res>  {
$ArticlesErrorCopyWith(ArticlesError _, $Res Function(ArticlesError) __);
}


/// Adds pattern-matching-related methods to [ArticlesError].
extension ArticlesErrorPatterns on ArticlesError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _SubscriptionExpired value)?  subscriptionExpired,TResult Function( _Unknown value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionExpired() when subscriptionExpired != null:
return subscriptionExpired(_that);case _Unknown() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _SubscriptionExpired value)  subscriptionExpired,required TResult Function( _Unknown value)  unknown,}){
final _that = this;
switch (_that) {
case _SubscriptionExpired():
return subscriptionExpired(_that);case _Unknown():
return unknown(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _SubscriptionExpired value)?  subscriptionExpired,TResult? Function( _Unknown value)?  unknown,}){
final _that = this;
switch (_that) {
case _SubscriptionExpired() when subscriptionExpired != null:
return subscriptionExpired(_that);case _Unknown() when unknown != null:
return unknown(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  subscriptionExpired,TResult Function( String? reason)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionExpired() when subscriptionExpired != null:
return subscriptionExpired();case _Unknown() when unknown != null:
return unknown(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  subscriptionExpired,required TResult Function( String? reason)  unknown,}) {final _that = this;
switch (_that) {
case _SubscriptionExpired():
return subscriptionExpired();case _Unknown():
return unknown(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  subscriptionExpired,TResult? Function( String? reason)?  unknown,}) {final _that = this;
switch (_that) {
case _SubscriptionExpired() when subscriptionExpired != null:
return subscriptionExpired();case _Unknown() when unknown != null:
return unknown(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionExpired implements ArticlesError {
  const _SubscriptionExpired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ArticlesError.subscriptionExpired()';
}


}




/// @nodoc


class _Unknown implements ArticlesError {
  const _Unknown({this.reason});
  

 final  String? reason;

/// Create a copy of ArticlesError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnknownCopyWith<_Unknown> get copyWith => __$UnknownCopyWithImpl<_Unknown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Unknown&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'ArticlesError.unknown(reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$UnknownCopyWith<$Res> implements $ArticlesErrorCopyWith<$Res> {
  factory _$UnknownCopyWith(_Unknown value, $Res Function(_Unknown) _then) = __$UnknownCopyWithImpl;
@useResult
$Res call({
 String? reason
});




}
/// @nodoc
class __$UnknownCopyWithImpl<$Res>
    implements _$UnknownCopyWith<$Res> {
  __$UnknownCopyWithImpl(this._self, this._then);

  final _Unknown _self;
  final $Res Function(_Unknown) _then;

/// Create a copy of ArticlesError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = freezed,}) {
  return _then(_Unknown(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
