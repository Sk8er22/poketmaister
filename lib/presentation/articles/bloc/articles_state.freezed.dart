// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'articles_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ArticlesState {

 DataState<List<Article>, ArticlesError> get data;
/// Create a copy of ArticlesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArticlesStateCopyWith<ArticlesState> get copyWith => _$ArticlesStateCopyWithImpl<ArticlesState>(this as ArticlesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ArticlesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ArticlesState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as ArticlesState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as ArticlesState;
  return 'ArticlesState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ArticlesStateCopyWith<$Res>  {
  factory $ArticlesStateCopyWith(ArticlesState value, $Res Function(ArticlesState) _then) = _$ArticlesStateCopyWithImpl;
@useResult
$Res call({
 DataState<List<Article>, ArticlesError> data
});


$DataStateCopyWith<List<Article>, ArticlesError, $Res> get data;

}
/// @nodoc
class _$ArticlesStateCopyWithImpl<$Res>
    implements $ArticlesStateCopyWith<$Res> {
  _$ArticlesStateCopyWithImpl(this._self, this._then);

  final ArticlesState _self;
  final $Res Function(ArticlesState) _then;

/// Create a copy of ArticlesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(ArticlesState.articlesList(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DataState<List<Article>, ArticlesError>,
  ));
}
/// Create a copy of ArticlesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DataStateCopyWith<List<Article>, ArticlesError, $Res> get data {
  
  return $DataStateCopyWith<List<Article>, ArticlesError, $Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [ArticlesState].
extension ArticlesStatePatterns on ArticlesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _ArticlesList value)?  articlesList,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ArticlesList() when articlesList != null:
return articlesList(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _ArticlesList value)  articlesList,}){
final _that = this;
switch (_that) {
case _ArticlesList():
return articlesList(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _ArticlesList value)?  articlesList,}){
final _that = this;
switch (_that) {
case _ArticlesList() when articlesList != null:
return articlesList(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( DataState<List<Article>, ArticlesError> data)?  articlesList,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ArticlesList() when articlesList != null:
return articlesList(_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( DataState<List<Article>, ArticlesError> data)  articlesList,}) {final _that = this;
switch (_that) {
case _ArticlesList():
return articlesList(_that.data);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( DataState<List<Article>, ArticlesError> data)?  articlesList,}) {final _that = this;
switch (_that) {
case _ArticlesList() when articlesList != null:
return articlesList(_that.data);case _:
  return null;

}
}

}

/// @nodoc


class _ArticlesList implements ArticlesState {
  const _ArticlesList({required this.data});
  

@override final  DataState<List<Article>, ArticlesError> data;

/// Create a copy of ArticlesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArticlesListCopyWith<_ArticlesList> get copyWith => __$ArticlesListCopyWithImpl<_ArticlesList>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ArticlesList&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'ArticlesState.articlesList(data: $data)';
}


}

/// @nodoc
abstract mixin class _$ArticlesListCopyWith<$Res> implements $ArticlesStateCopyWith<$Res> {
  factory _$ArticlesListCopyWith(_ArticlesList value, $Res Function(_ArticlesList) _then) = __$ArticlesListCopyWithImpl;
@override @useResult
$Res call({
 DataState<List<Article>, ArticlesError> data
});


@override $DataStateCopyWith<List<Article>, ArticlesError, $Res> get data;

}
/// @nodoc
class __$ArticlesListCopyWithImpl<$Res>
    implements _$ArticlesListCopyWith<$Res> {
  __$ArticlesListCopyWithImpl(this._self, this._then);

  final _ArticlesList _self;
  final $Res Function(_ArticlesList) _then;

/// Create a copy of ArticlesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(_ArticlesList(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DataState<List<Article>, ArticlesError>,
  ));
}

/// Create a copy of ArticlesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DataStateCopyWith<List<Article>, ArticlesError, $Res> get data {
  
  return $DataStateCopyWith<List<Article>, ArticlesError, $Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
