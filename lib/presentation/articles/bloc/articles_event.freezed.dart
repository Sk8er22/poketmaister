// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'articles_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ArticlesEvent {

 bool get forceRefresh;
/// Create a copy of ArticlesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticlesEventCopyWith<ArticlesEvent> get copyWith => _$ArticlesEventCopyWithImpl<ArticlesEvent>(this as ArticlesEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ArticlesEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticlesEvent&&(identical(other.forceRefresh, _this.forceRefresh) || other.forceRefresh == _this.forceRefresh));
}


@override
int get hashCode {
  final _this = this as ArticlesEvent;
  return Object.hash(runtimeType,_this.forceRefresh);
}

@override
String toString() {
  final _this = this as ArticlesEvent;
  return 'ArticlesEvent(forceRefresh: ${_this.forceRefresh})';
}


}

/// @nodoc
abstract mixin class $ArticlesEventCopyWith<$Res>  {
  factory $ArticlesEventCopyWith(ArticlesEvent value, $Res Function(ArticlesEvent) _then) = _$ArticlesEventCopyWithImpl;
@useResult
$Res call({
 bool forceRefresh
});




}
/// @nodoc
class _$ArticlesEventCopyWithImpl<$Res>
    implements $ArticlesEventCopyWith<$Res> {
  _$ArticlesEventCopyWithImpl(this._self, this._then);

  final ArticlesEvent _self;
  final $Res Function(ArticlesEvent) _then;

/// Create a copy of ArticlesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? forceRefresh = null,}) {
  return _then(ArticlesEvent.fetch(
forceRefresh: null == forceRefresh ? _self.forceRefresh : forceRefresh // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ArticlesEvent].
extension ArticlesEventPatterns on ArticlesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ArticlesEventFetch value)?  fetch,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ArticlesEventFetch() when fetch != null:
return fetch(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ArticlesEventFetch value)  fetch,}){
final _that = this;
switch (_that) {
case ArticlesEventFetch():
return fetch(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ArticlesEventFetch value)?  fetch,}){
final _that = this;
switch (_that) {
case ArticlesEventFetch() when fetch != null:
return fetch(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool forceRefresh)?  fetch,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ArticlesEventFetch() when fetch != null:
return fetch(_that.forceRefresh);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool forceRefresh)  fetch,}) {final _that = this;
switch (_that) {
case ArticlesEventFetch():
return fetch(_that.forceRefresh);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool forceRefresh)?  fetch,}) {final _that = this;
switch (_that) {
case ArticlesEventFetch() when fetch != null:
return fetch(_that.forceRefresh);case _:
  return null;

}
}

}

/// @nodoc


class ArticlesEventFetch implements ArticlesEvent {
  const ArticlesEventFetch({this.forceRefresh = false});
  

@override@JsonKey() final  bool forceRefresh;

/// Create a copy of ArticlesEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticlesEventFetchCopyWith<ArticlesEventFetch> get copyWith => _$ArticlesEventFetchCopyWithImpl<ArticlesEventFetch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticlesEventFetch&&(identical(other.forceRefresh, forceRefresh) || other.forceRefresh == forceRefresh));
}


@override
int get hashCode {
    return Object.hash(runtimeType,forceRefresh);
}

@override
String toString() {
    return 'ArticlesEvent.fetch(forceRefresh: $forceRefresh)';
}


}

/// @nodoc
abstract mixin class $ArticlesEventFetchCopyWith<$Res> implements $ArticlesEventCopyWith<$Res> {
  factory $ArticlesEventFetchCopyWith(ArticlesEventFetch value, $Res Function(ArticlesEventFetch) _then) = _$ArticlesEventFetchCopyWithImpl;
@override @useResult
$Res call({
 bool forceRefresh
});




}
/// @nodoc
class _$ArticlesEventFetchCopyWithImpl<$Res>
    implements $ArticlesEventFetchCopyWith<$Res> {
  _$ArticlesEventFetchCopyWithImpl(this._self, this._then);

  final ArticlesEventFetch _self;
  final $Res Function(ArticlesEventFetch) _then;

/// Create a copy of ArticlesEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? forceRefresh = null,}) {
  return _then(ArticlesEventFetch(
forceRefresh: null == forceRefresh ? _self.forceRefresh : forceRefresh // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
