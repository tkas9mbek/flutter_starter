// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_preview_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LinkPreviewEvent {

 String get url;
/// Create a copy of LinkPreviewEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkPreviewEventCopyWith<LinkPreviewEvent> get copyWith => _$LinkPreviewEventCopyWithImpl<LinkPreviewEvent>(this as LinkPreviewEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkPreviewEvent&&(identical(other.url, url) || other.url == url));
}


@override
int get hashCode => Object.hash(runtimeType,url);

@override
String toString() {
  return 'LinkPreviewEvent(url: $url)';
}


}

/// @nodoc
abstract mixin class $LinkPreviewEventCopyWith<$Res>  {
  factory $LinkPreviewEventCopyWith(LinkPreviewEvent value, $Res Function(LinkPreviewEvent) _then) = _$LinkPreviewEventCopyWithImpl;
@useResult
$Res call({
 String url
});




}
/// @nodoc
class _$LinkPreviewEventCopyWithImpl<$Res>
    implements $LinkPreviewEventCopyWith<$Res> {
  _$LinkPreviewEventCopyWithImpl(this._self, this._then);

  final LinkPreviewEvent _self;
  final $Res Function(LinkPreviewEvent) _then;

/// Create a copy of LinkPreviewEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,}) {
  return _then(_self.copyWith(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkPreviewEvent].
extension LinkPreviewEventPatterns on LinkPreviewEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _RequestedLinkPreviewEvent value)?  requested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestedLinkPreviewEvent() when requested != null:
return requested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _RequestedLinkPreviewEvent value)  requested,}){
final _that = this;
switch (_that) {
case _RequestedLinkPreviewEvent():
return requested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _RequestedLinkPreviewEvent value)?  requested,}){
final _that = this;
switch (_that) {
case _RequestedLinkPreviewEvent() when requested != null:
return requested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String url)?  requested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestedLinkPreviewEvent() when requested != null:
return requested(_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String url)  requested,}) {final _that = this;
switch (_that) {
case _RequestedLinkPreviewEvent():
return requested(_that.url);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String url)?  requested,}) {final _that = this;
switch (_that) {
case _RequestedLinkPreviewEvent() when requested != null:
return requested(_that.url);case _:
  return null;

}
}

}

/// @nodoc


class _RequestedLinkPreviewEvent implements LinkPreviewEvent {
  const _RequestedLinkPreviewEvent(this.url);
  

@override final  String url;

/// Create a copy of LinkPreviewEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestedLinkPreviewEventCopyWith<_RequestedLinkPreviewEvent> get copyWith => __$RequestedLinkPreviewEventCopyWithImpl<_RequestedLinkPreviewEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestedLinkPreviewEvent&&(identical(other.url, url) || other.url == url));
}


@override
int get hashCode => Object.hash(runtimeType,url);

@override
String toString() {
  return 'LinkPreviewEvent.requested(url: $url)';
}


}

/// @nodoc
abstract mixin class _$RequestedLinkPreviewEventCopyWith<$Res> implements $LinkPreviewEventCopyWith<$Res> {
  factory _$RequestedLinkPreviewEventCopyWith(_RequestedLinkPreviewEvent value, $Res Function(_RequestedLinkPreviewEvent) _then) = __$RequestedLinkPreviewEventCopyWithImpl;
@override @useResult
$Res call({
 String url
});




}
/// @nodoc
class __$RequestedLinkPreviewEventCopyWithImpl<$Res>
    implements _$RequestedLinkPreviewEventCopyWith<$Res> {
  __$RequestedLinkPreviewEventCopyWithImpl(this._self, this._then);

  final _RequestedLinkPreviewEvent _self;
  final $Res Function(_RequestedLinkPreviewEvent) _then;

/// Create a copy of LinkPreviewEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,}) {
  return _then(_RequestedLinkPreviewEvent(
null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$LinkPreviewState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkPreviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LinkPreviewState()';
}


}

/// @nodoc
class $LinkPreviewStateCopyWith<$Res>  {
$LinkPreviewStateCopyWith(LinkPreviewState _, $Res Function(LinkPreviewState) __);
}


/// Adds pattern-matching-related methods to [LinkPreviewState].
extension LinkPreviewStatePatterns on LinkPreviewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( IdleLinkPreviewState value)?  idle,TResult Function( LoadingLinkPreviewState value)?  loading,TResult Function( SuccessLinkPreviewState value)?  success,TResult Function( FailureLinkPreviewState value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case IdleLinkPreviewState() when idle != null:
return idle(_that);case LoadingLinkPreviewState() when loading != null:
return loading(_that);case SuccessLinkPreviewState() when success != null:
return success(_that);case FailureLinkPreviewState() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( IdleLinkPreviewState value)  idle,required TResult Function( LoadingLinkPreviewState value)  loading,required TResult Function( SuccessLinkPreviewState value)  success,required TResult Function( FailureLinkPreviewState value)  failure,}){
final _that = this;
switch (_that) {
case IdleLinkPreviewState():
return idle(_that);case LoadingLinkPreviewState():
return loading(_that);case SuccessLinkPreviewState():
return success(_that);case FailureLinkPreviewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( IdleLinkPreviewState value)?  idle,TResult? Function( LoadingLinkPreviewState value)?  loading,TResult? Function( SuccessLinkPreviewState value)?  success,TResult? Function( FailureLinkPreviewState value)?  failure,}){
final _that = this;
switch (_that) {
case IdleLinkPreviewState() when idle != null:
return idle(_that);case LoadingLinkPreviewState() when loading != null:
return loading(_that);case SuccessLinkPreviewState() when success != null:
return success(_that);case FailureLinkPreviewState() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  loading,TResult Function( LinkPreview preview)?  success,TResult Function( AppException exception)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case IdleLinkPreviewState() when idle != null:
return idle();case LoadingLinkPreviewState() when loading != null:
return loading();case SuccessLinkPreviewState() when success != null:
return success(_that.preview);case FailureLinkPreviewState() when failure != null:
return failure(_that.exception);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  loading,required TResult Function( LinkPreview preview)  success,required TResult Function( AppException exception)  failure,}) {final _that = this;
switch (_that) {
case IdleLinkPreviewState():
return idle();case LoadingLinkPreviewState():
return loading();case SuccessLinkPreviewState():
return success(_that.preview);case FailureLinkPreviewState():
return failure(_that.exception);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  loading,TResult? Function( LinkPreview preview)?  success,TResult? Function( AppException exception)?  failure,}) {final _that = this;
switch (_that) {
case IdleLinkPreviewState() when idle != null:
return idle();case LoadingLinkPreviewState() when loading != null:
return loading();case SuccessLinkPreviewState() when success != null:
return success(_that.preview);case FailureLinkPreviewState() when failure != null:
return failure(_that.exception);case _:
  return null;

}
}

}

/// @nodoc


class IdleLinkPreviewState implements LinkPreviewState {
  const IdleLinkPreviewState();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdleLinkPreviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LinkPreviewState.idle()';
}


}

/// @nodoc
class $IdleLinkPreviewStateCopyWith<$Res> implements $LinkPreviewStateCopyWith<$Res> {
$IdleLinkPreviewStateCopyWith(IdleLinkPreviewState _, $Res Function(IdleLinkPreviewState) __);
}
/// @nodoc
class _$IdleLinkPreviewStateCopyWithImpl<$Res>
    implements $IdleLinkPreviewStateCopyWith<$Res> {
  _$IdleLinkPreviewStateCopyWithImpl(this._self, this._then);

  final IdleLinkPreviewState _self;
  final $Res Function(IdleLinkPreviewState) _then;




}

/// @nodoc


class LoadingLinkPreviewState implements LinkPreviewState {
  const LoadingLinkPreviewState();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadingLinkPreviewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LinkPreviewState.loading()';
}


}

/// @nodoc
class $LoadingLinkPreviewStateCopyWith<$Res> implements $LinkPreviewStateCopyWith<$Res> {
$LoadingLinkPreviewStateCopyWith(LoadingLinkPreviewState _, $Res Function(LoadingLinkPreviewState) __);
}
/// @nodoc
class _$LoadingLinkPreviewStateCopyWithImpl<$Res>
    implements $LoadingLinkPreviewStateCopyWith<$Res> {
  _$LoadingLinkPreviewStateCopyWithImpl(this._self, this._then);

  final LoadingLinkPreviewState _self;
  final $Res Function(LoadingLinkPreviewState) _then;




}

/// @nodoc


class SuccessLinkPreviewState implements LinkPreviewState {
  const SuccessLinkPreviewState(this.preview);
  

 final  LinkPreview preview;

/// Create a copy of LinkPreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuccessLinkPreviewStateCopyWith<SuccessLinkPreviewState> get copyWith => _$SuccessLinkPreviewStateCopyWithImpl<SuccessLinkPreviewState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuccessLinkPreviewState&&(identical(other.preview, preview) || other.preview == preview));
}


@override
int get hashCode => Object.hash(runtimeType,preview);

@override
String toString() {
  return 'LinkPreviewState.success(preview: $preview)';
}


}

/// @nodoc
abstract mixin class $SuccessLinkPreviewStateCopyWith<$Res> implements $LinkPreviewStateCopyWith<$Res> {
  factory $SuccessLinkPreviewStateCopyWith(SuccessLinkPreviewState value, $Res Function(SuccessLinkPreviewState) _then) = _$SuccessLinkPreviewStateCopyWithImpl;
@useResult
$Res call({
 LinkPreview preview
});


$LinkPreviewCopyWith<$Res> get preview;

}
/// @nodoc
class _$SuccessLinkPreviewStateCopyWithImpl<$Res>
    implements $SuccessLinkPreviewStateCopyWith<$Res> {
  _$SuccessLinkPreviewStateCopyWithImpl(this._self, this._then);

  final SuccessLinkPreviewState _self;
  final $Res Function(SuccessLinkPreviewState) _then;

/// Create a copy of LinkPreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? preview = null,}) {
  return _then(SuccessLinkPreviewState(
null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as LinkPreview,
  ));
}

/// Create a copy of LinkPreviewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LinkPreviewCopyWith<$Res> get preview {
  
  return $LinkPreviewCopyWith<$Res>(_self.preview, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}

/// @nodoc


class FailureLinkPreviewState implements LinkPreviewState {
  const FailureLinkPreviewState(this.exception);
  

 final  AppException exception;

/// Create a copy of LinkPreviewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureLinkPreviewStateCopyWith<FailureLinkPreviewState> get copyWith => _$FailureLinkPreviewStateCopyWithImpl<FailureLinkPreviewState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailureLinkPreviewState&&(identical(other.exception, exception) || other.exception == exception));
}


@override
int get hashCode => Object.hash(runtimeType,exception);

@override
String toString() {
  return 'LinkPreviewState.failure(exception: $exception)';
}


}

/// @nodoc
abstract mixin class $FailureLinkPreviewStateCopyWith<$Res> implements $LinkPreviewStateCopyWith<$Res> {
  factory $FailureLinkPreviewStateCopyWith(FailureLinkPreviewState value, $Res Function(FailureLinkPreviewState) _then) = _$FailureLinkPreviewStateCopyWithImpl;
@useResult
$Res call({
 AppException exception
});




}
/// @nodoc
class _$FailureLinkPreviewStateCopyWithImpl<$Res>
    implements $FailureLinkPreviewStateCopyWith<$Res> {
  _$FailureLinkPreviewStateCopyWithImpl(this._self, this._then);

  final FailureLinkPreviewState _self;
  final $Res Function(FailureLinkPreviewState) _then;

/// Create a copy of LinkPreviewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exception = null,}) {
  return _then(FailureLinkPreviewState(
null == exception ? _self.exception : exception // ignore: cast_nullable_to_non_nullable
as AppException,
  ));
}


}

// dart format on
