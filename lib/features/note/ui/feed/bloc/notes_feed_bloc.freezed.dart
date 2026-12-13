// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notes_feed_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotesFeedEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesFeedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotesFeedEvent()';
}


}

/// @nodoc
class $NotesFeedEventCopyWith<$Res>  {
$NotesFeedEventCopyWith(NotesFeedEvent _, $Res Function(NotesFeedEvent) __);
}


/// Adds pattern-matching-related methods to [NotesFeedEvent].
extension NotesFeedEventPatterns on NotesFeedEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _RequestedNotesFeedEvent value)?  requested,TResult Function( _RefreshedNotesFeedEvent value)?  refreshed,TResult Function( _LoadMoreRequestedNotesFeedEvent value)?  loadMoreRequested,TResult Function( _QueryChangedNotesFeedEvent value)?  queryChanged,TResult Function( _KindFilterChangedNotesFeedEvent value)?  kindFilterChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestedNotesFeedEvent() when requested != null:
return requested(_that);case _RefreshedNotesFeedEvent() when refreshed != null:
return refreshed(_that);case _LoadMoreRequestedNotesFeedEvent() when loadMoreRequested != null:
return loadMoreRequested(_that);case _QueryChangedNotesFeedEvent() when queryChanged != null:
return queryChanged(_that);case _KindFilterChangedNotesFeedEvent() when kindFilterChanged != null:
return kindFilterChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _RequestedNotesFeedEvent value)  requested,required TResult Function( _RefreshedNotesFeedEvent value)  refreshed,required TResult Function( _LoadMoreRequestedNotesFeedEvent value)  loadMoreRequested,required TResult Function( _QueryChangedNotesFeedEvent value)  queryChanged,required TResult Function( _KindFilterChangedNotesFeedEvent value)  kindFilterChanged,}){
final _that = this;
switch (_that) {
case _RequestedNotesFeedEvent():
return requested(_that);case _RefreshedNotesFeedEvent():
return refreshed(_that);case _LoadMoreRequestedNotesFeedEvent():
return loadMoreRequested(_that);case _QueryChangedNotesFeedEvent():
return queryChanged(_that);case _KindFilterChangedNotesFeedEvent():
return kindFilterChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _RequestedNotesFeedEvent value)?  requested,TResult? Function( _RefreshedNotesFeedEvent value)?  refreshed,TResult? Function( _LoadMoreRequestedNotesFeedEvent value)?  loadMoreRequested,TResult? Function( _QueryChangedNotesFeedEvent value)?  queryChanged,TResult? Function( _KindFilterChangedNotesFeedEvent value)?  kindFilterChanged,}){
final _that = this;
switch (_that) {
case _RequestedNotesFeedEvent() when requested != null:
return requested(_that);case _RefreshedNotesFeedEvent() when refreshed != null:
return refreshed(_that);case _LoadMoreRequestedNotesFeedEvent() when loadMoreRequested != null:
return loadMoreRequested(_that);case _QueryChangedNotesFeedEvent() when queryChanged != null:
return queryChanged(_that);case _KindFilterChangedNotesFeedEvent() when kindFilterChanged != null:
return kindFilterChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  requested,TResult Function()?  refreshed,TResult Function()?  loadMoreRequested,TResult Function( String query)?  queryChanged,TResult Function( NoteKind? kind)?  kindFilterChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestedNotesFeedEvent() when requested != null:
return requested();case _RefreshedNotesFeedEvent() when refreshed != null:
return refreshed();case _LoadMoreRequestedNotesFeedEvent() when loadMoreRequested != null:
return loadMoreRequested();case _QueryChangedNotesFeedEvent() when queryChanged != null:
return queryChanged(_that.query);case _KindFilterChangedNotesFeedEvent() when kindFilterChanged != null:
return kindFilterChanged(_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  requested,required TResult Function()  refreshed,required TResult Function()  loadMoreRequested,required TResult Function( String query)  queryChanged,required TResult Function( NoteKind? kind)  kindFilterChanged,}) {final _that = this;
switch (_that) {
case _RequestedNotesFeedEvent():
return requested();case _RefreshedNotesFeedEvent():
return refreshed();case _LoadMoreRequestedNotesFeedEvent():
return loadMoreRequested();case _QueryChangedNotesFeedEvent():
return queryChanged(_that.query);case _KindFilterChangedNotesFeedEvent():
return kindFilterChanged(_that.kind);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  requested,TResult? Function()?  refreshed,TResult? Function()?  loadMoreRequested,TResult? Function( String query)?  queryChanged,TResult? Function( NoteKind? kind)?  kindFilterChanged,}) {final _that = this;
switch (_that) {
case _RequestedNotesFeedEvent() when requested != null:
return requested();case _RefreshedNotesFeedEvent() when refreshed != null:
return refreshed();case _LoadMoreRequestedNotesFeedEvent() when loadMoreRequested != null:
return loadMoreRequested();case _QueryChangedNotesFeedEvent() when queryChanged != null:
return queryChanged(_that.query);case _KindFilterChangedNotesFeedEvent() when kindFilterChanged != null:
return kindFilterChanged(_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _RequestedNotesFeedEvent implements NotesFeedEvent {
  const _RequestedNotesFeedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestedNotesFeedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotesFeedEvent.requested()';
}


}

/// @nodoc
class _$RequestedNotesFeedEventCopyWith<$Res> implements $NotesFeedEventCopyWith<$Res> {
_$RequestedNotesFeedEventCopyWith(_RequestedNotesFeedEvent _, $Res Function(_RequestedNotesFeedEvent) __);
}
/// @nodoc
class __$RequestedNotesFeedEventCopyWithImpl<$Res>
    implements _$RequestedNotesFeedEventCopyWith<$Res> {
  __$RequestedNotesFeedEventCopyWithImpl(this._self, this._then);

  final _RequestedNotesFeedEvent _self;
  final $Res Function(_RequestedNotesFeedEvent) _then;




}

/// @nodoc


class _RefreshedNotesFeedEvent implements NotesFeedEvent {
  const _RefreshedNotesFeedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefreshedNotesFeedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotesFeedEvent.refreshed()';
}


}

/// @nodoc
class _$RefreshedNotesFeedEventCopyWith<$Res> implements $NotesFeedEventCopyWith<$Res> {
_$RefreshedNotesFeedEventCopyWith(_RefreshedNotesFeedEvent _, $Res Function(_RefreshedNotesFeedEvent) __);
}
/// @nodoc
class __$RefreshedNotesFeedEventCopyWithImpl<$Res>
    implements _$RefreshedNotesFeedEventCopyWith<$Res> {
  __$RefreshedNotesFeedEventCopyWithImpl(this._self, this._then);

  final _RefreshedNotesFeedEvent _self;
  final $Res Function(_RefreshedNotesFeedEvent) _then;




}

/// @nodoc


class _LoadMoreRequestedNotesFeedEvent implements NotesFeedEvent {
  const _LoadMoreRequestedNotesFeedEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoadMoreRequestedNotesFeedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotesFeedEvent.loadMoreRequested()';
}


}

/// @nodoc
class _$LoadMoreRequestedNotesFeedEventCopyWith<$Res> implements $NotesFeedEventCopyWith<$Res> {
_$LoadMoreRequestedNotesFeedEventCopyWith(_LoadMoreRequestedNotesFeedEvent _, $Res Function(_LoadMoreRequestedNotesFeedEvent) __);
}
/// @nodoc
class __$LoadMoreRequestedNotesFeedEventCopyWithImpl<$Res>
    implements _$LoadMoreRequestedNotesFeedEventCopyWith<$Res> {
  __$LoadMoreRequestedNotesFeedEventCopyWithImpl(this._self, this._then);

  final _LoadMoreRequestedNotesFeedEvent _self;
  final $Res Function(_LoadMoreRequestedNotesFeedEvent) _then;




}

/// @nodoc


class _QueryChangedNotesFeedEvent implements NotesFeedEvent {
  const _QueryChangedNotesFeedEvent(this.query);
  

 final  String query;

/// Create a copy of NotesFeedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueryChangedNotesFeedEventCopyWith<_QueryChangedNotesFeedEvent> get copyWith => __$QueryChangedNotesFeedEventCopyWithImpl<_QueryChangedNotesFeedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueryChangedNotesFeedEvent&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString() {
  return 'NotesFeedEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class _$QueryChangedNotesFeedEventCopyWith<$Res> implements $NotesFeedEventCopyWith<$Res> {
  factory _$QueryChangedNotesFeedEventCopyWith(_QueryChangedNotesFeedEvent value, $Res Function(_QueryChangedNotesFeedEvent) _then) = __$QueryChangedNotesFeedEventCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$QueryChangedNotesFeedEventCopyWithImpl<$Res>
    implements _$QueryChangedNotesFeedEventCopyWith<$Res> {
  __$QueryChangedNotesFeedEventCopyWithImpl(this._self, this._then);

  final _QueryChangedNotesFeedEvent _self;
  final $Res Function(_QueryChangedNotesFeedEvent) _then;

/// Create a copy of NotesFeedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_QueryChangedNotesFeedEvent(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _KindFilterChangedNotesFeedEvent implements NotesFeedEvent {
  const _KindFilterChangedNotesFeedEvent(this.kind);
  

 final  NoteKind? kind;

/// Create a copy of NotesFeedEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$KindFilterChangedNotesFeedEventCopyWith<_KindFilterChangedNotesFeedEvent> get copyWith => __$KindFilterChangedNotesFeedEventCopyWithImpl<_KindFilterChangedNotesFeedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _KindFilterChangedNotesFeedEvent&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode => Object.hash(runtimeType,kind);

@override
String toString() {
  return 'NotesFeedEvent.kindFilterChanged(kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$KindFilterChangedNotesFeedEventCopyWith<$Res> implements $NotesFeedEventCopyWith<$Res> {
  factory _$KindFilterChangedNotesFeedEventCopyWith(_KindFilterChangedNotesFeedEvent value, $Res Function(_KindFilterChangedNotesFeedEvent) _then) = __$KindFilterChangedNotesFeedEventCopyWithImpl;
@useResult
$Res call({
 NoteKind? kind
});




}
/// @nodoc
class __$KindFilterChangedNotesFeedEventCopyWithImpl<$Res>
    implements _$KindFilterChangedNotesFeedEventCopyWith<$Res> {
  __$KindFilterChangedNotesFeedEventCopyWithImpl(this._self, this._then);

  final _KindFilterChangedNotesFeedEvent _self;
  final $Res Function(_KindFilterChangedNotesFeedEvent) _then;

/// Create a copy of NotesFeedEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = freezed,}) {
  return _then(_KindFilterChangedNotesFeedEvent(
freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NoteKind?,
  ));
}


}

/// @nodoc
mixin _$NotesFeedStatus {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesFeedStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotesFeedStatus()';
}


}

/// @nodoc
class $NotesFeedStatusCopyWith<$Res>  {
$NotesFeedStatusCopyWith(NotesFeedStatus _, $Res Function(NotesFeedStatus) __);
}


/// Adds pattern-matching-related methods to [NotesFeedStatus].
extension NotesFeedStatusPatterns on NotesFeedStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadingNotesFeedStatus value)?  loading,TResult Function( ResultsNotesFeedStatus value)?  results,TResult Function( FailureNotesFeedStatus value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadingNotesFeedStatus() when loading != null:
return loading(_that);case ResultsNotesFeedStatus() when results != null:
return results(_that);case FailureNotesFeedStatus() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadingNotesFeedStatus value)  loading,required TResult Function( ResultsNotesFeedStatus value)  results,required TResult Function( FailureNotesFeedStatus value)  failure,}){
final _that = this;
switch (_that) {
case LoadingNotesFeedStatus():
return loading(_that);case ResultsNotesFeedStatus():
return results(_that);case FailureNotesFeedStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadingNotesFeedStatus value)?  loading,TResult? Function( ResultsNotesFeedStatus value)?  results,TResult? Function( FailureNotesFeedStatus value)?  failure,}){
final _that = this;
switch (_that) {
case LoadingNotesFeedStatus() when loading != null:
return loading(_that);case ResultsNotesFeedStatus() when results != null:
return results(_that);case FailureNotesFeedStatus() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( PaginatedData<Note> data,  BlocLoadState loadMoreState,  AppException? loadMoreException)?  results,TResult Function( AppException exception)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadingNotesFeedStatus() when loading != null:
return loading();case ResultsNotesFeedStatus() when results != null:
return results(_that.data,_that.loadMoreState,_that.loadMoreException);case FailureNotesFeedStatus() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( PaginatedData<Note> data,  BlocLoadState loadMoreState,  AppException? loadMoreException)  results,required TResult Function( AppException exception)  failure,}) {final _that = this;
switch (_that) {
case LoadingNotesFeedStatus():
return loading();case ResultsNotesFeedStatus():
return results(_that.data,_that.loadMoreState,_that.loadMoreException);case FailureNotesFeedStatus():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( PaginatedData<Note> data,  BlocLoadState loadMoreState,  AppException? loadMoreException)?  results,TResult? Function( AppException exception)?  failure,}) {final _that = this;
switch (_that) {
case LoadingNotesFeedStatus() when loading != null:
return loading();case ResultsNotesFeedStatus() when results != null:
return results(_that.data,_that.loadMoreState,_that.loadMoreException);case FailureNotesFeedStatus() when failure != null:
return failure(_that.exception);case _:
  return null;

}
}

}

/// @nodoc


class LoadingNotesFeedStatus implements NotesFeedStatus {
  const LoadingNotesFeedStatus();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadingNotesFeedStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NotesFeedStatus.loading()';
}


}

/// @nodoc
class $LoadingNotesFeedStatusCopyWith<$Res> implements $NotesFeedStatusCopyWith<$Res> {
$LoadingNotesFeedStatusCopyWith(LoadingNotesFeedStatus _, $Res Function(LoadingNotesFeedStatus) __);
}
/// @nodoc
class _$LoadingNotesFeedStatusCopyWithImpl<$Res>
    implements $LoadingNotesFeedStatusCopyWith<$Res> {
  _$LoadingNotesFeedStatusCopyWithImpl(this._self, this._then);

  final LoadingNotesFeedStatus _self;
  final $Res Function(LoadingNotesFeedStatus) _then;




}

/// @nodoc


class ResultsNotesFeedStatus implements NotesFeedStatus {
  const ResultsNotesFeedStatus({required this.data, this.loadMoreState = BlocLoadState.loaded, this.loadMoreException});
  

 final  PaginatedData<Note> data;
@JsonKey() final  BlocLoadState loadMoreState;
 final  AppException? loadMoreException;

/// Create a copy of NotesFeedStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResultsNotesFeedStatusCopyWith<ResultsNotesFeedStatus> get copyWith => _$ResultsNotesFeedStatusCopyWithImpl<ResultsNotesFeedStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultsNotesFeedStatus&&(identical(other.data, data) || other.data == data)&&(identical(other.loadMoreState, loadMoreState) || other.loadMoreState == loadMoreState)&&(identical(other.loadMoreException, loadMoreException) || other.loadMoreException == loadMoreException));
}


@override
int get hashCode => Object.hash(runtimeType,data,loadMoreState,loadMoreException);

@override
String toString() {
  return 'NotesFeedStatus.results(data: $data, loadMoreState: $loadMoreState, loadMoreException: $loadMoreException)';
}


}

/// @nodoc
abstract mixin class $ResultsNotesFeedStatusCopyWith<$Res> implements $NotesFeedStatusCopyWith<$Res> {
  factory $ResultsNotesFeedStatusCopyWith(ResultsNotesFeedStatus value, $Res Function(ResultsNotesFeedStatus) _then) = _$ResultsNotesFeedStatusCopyWithImpl;
@useResult
$Res call({
 PaginatedData<Note> data, BlocLoadState loadMoreState, AppException? loadMoreException
});




}
/// @nodoc
class _$ResultsNotesFeedStatusCopyWithImpl<$Res>
    implements $ResultsNotesFeedStatusCopyWith<$Res> {
  _$ResultsNotesFeedStatusCopyWithImpl(this._self, this._then);

  final ResultsNotesFeedStatus _self;
  final $Res Function(ResultsNotesFeedStatus) _then;

/// Create a copy of NotesFeedStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,Object? loadMoreState = null,Object? loadMoreException = freezed,}) {
  return _then(ResultsNotesFeedStatus(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as PaginatedData<Note>,loadMoreState: null == loadMoreState ? _self.loadMoreState : loadMoreState // ignore: cast_nullable_to_non_nullable
as BlocLoadState,loadMoreException: freezed == loadMoreException ? _self.loadMoreException : loadMoreException // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}


}

/// @nodoc


class FailureNotesFeedStatus implements NotesFeedStatus {
  const FailureNotesFeedStatus(this.exception);
  

 final  AppException exception;

/// Create a copy of NotesFeedStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureNotesFeedStatusCopyWith<FailureNotesFeedStatus> get copyWith => _$FailureNotesFeedStatusCopyWithImpl<FailureNotesFeedStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailureNotesFeedStatus&&(identical(other.exception, exception) || other.exception == exception));
}


@override
int get hashCode => Object.hash(runtimeType,exception);

@override
String toString() {
  return 'NotesFeedStatus.failure(exception: $exception)';
}


}

/// @nodoc
abstract mixin class $FailureNotesFeedStatusCopyWith<$Res> implements $NotesFeedStatusCopyWith<$Res> {
  factory $FailureNotesFeedStatusCopyWith(FailureNotesFeedStatus value, $Res Function(FailureNotesFeedStatus) _then) = _$FailureNotesFeedStatusCopyWithImpl;
@useResult
$Res call({
 AppException exception
});




}
/// @nodoc
class _$FailureNotesFeedStatusCopyWithImpl<$Res>
    implements $FailureNotesFeedStatusCopyWith<$Res> {
  _$FailureNotesFeedStatusCopyWithImpl(this._self, this._then);

  final FailureNotesFeedStatus _self;
  final $Res Function(FailureNotesFeedStatus) _then;

/// Create a copy of NotesFeedStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exception = null,}) {
  return _then(FailureNotesFeedStatus(
null == exception ? _self.exception : exception // ignore: cast_nullable_to_non_nullable
as AppException,
  ));
}


}

/// @nodoc
mixin _$NotesFeedState {

 NotesFeedStatus get status; String get query; NoteKind? get kind;
/// Create a copy of NotesFeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesFeedStateCopyWith<NotesFeedState> get copyWith => _$NotesFeedStateCopyWithImpl<NotesFeedState>(this as NotesFeedState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesFeedState&&(identical(other.status, status) || other.status == status)&&(identical(other.query, query) || other.query == query)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode => Object.hash(runtimeType,status,query,kind);

@override
String toString() {
  return 'NotesFeedState(status: $status, query: $query, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $NotesFeedStateCopyWith<$Res>  {
  factory $NotesFeedStateCopyWith(NotesFeedState value, $Res Function(NotesFeedState) _then) = _$NotesFeedStateCopyWithImpl;
@useResult
$Res call({
 NotesFeedStatus status, String query, NoteKind? kind
});


$NotesFeedStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$NotesFeedStateCopyWithImpl<$Res>
    implements $NotesFeedStateCopyWith<$Res> {
  _$NotesFeedStateCopyWithImpl(this._self, this._then);

  final NotesFeedState _self;
  final $Res Function(NotesFeedState) _then;

/// Create a copy of NotesFeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? query = null,Object? kind = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NotesFeedStatus,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NoteKind?,
  ));
}
/// Create a copy of NotesFeedState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesFeedStatusCopyWith<$Res> get status {
  
  return $NotesFeedStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotesFeedState].
extension NotesFeedStatePatterns on NotesFeedState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotesFeedState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotesFeedState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotesFeedState value)  $default,){
final _that = this;
switch (_that) {
case _NotesFeedState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotesFeedState value)?  $default,){
final _that = this;
switch (_that) {
case _NotesFeedState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NotesFeedStatus status,  String query,  NoteKind? kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotesFeedState() when $default != null:
return $default(_that.status,_that.query,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NotesFeedStatus status,  String query,  NoteKind? kind)  $default,) {final _that = this;
switch (_that) {
case _NotesFeedState():
return $default(_that.status,_that.query,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NotesFeedStatus status,  String query,  NoteKind? kind)?  $default,) {final _that = this;
switch (_that) {
case _NotesFeedState() when $default != null:
return $default(_that.status,_that.query,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _NotesFeedState extends NotesFeedState {
  const _NotesFeedState({this.status = const NotesFeedStatus.loading(), this.query = '', this.kind}): super._();
  

@override@JsonKey() final  NotesFeedStatus status;
@override@JsonKey() final  String query;
@override final  NoteKind? kind;

/// Create a copy of NotesFeedState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotesFeedStateCopyWith<_NotesFeedState> get copyWith => __$NotesFeedStateCopyWithImpl<_NotesFeedState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotesFeedState&&(identical(other.status, status) || other.status == status)&&(identical(other.query, query) || other.query == query)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode => Object.hash(runtimeType,status,query,kind);

@override
String toString() {
  return 'NotesFeedState(status: $status, query: $query, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$NotesFeedStateCopyWith<$Res> implements $NotesFeedStateCopyWith<$Res> {
  factory _$NotesFeedStateCopyWith(_NotesFeedState value, $Res Function(_NotesFeedState) _then) = __$NotesFeedStateCopyWithImpl;
@override @useResult
$Res call({
 NotesFeedStatus status, String query, NoteKind? kind
});


@override $NotesFeedStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$NotesFeedStateCopyWithImpl<$Res>
    implements _$NotesFeedStateCopyWith<$Res> {
  __$NotesFeedStateCopyWithImpl(this._self, this._then);

  final _NotesFeedState _self;
  final $Res Function(_NotesFeedState) _then;

/// Create a copy of NotesFeedState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? query = null,Object? kind = freezed,}) {
  return _then(_NotesFeedState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NotesFeedStatus,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NoteKind?,
  ));
}

/// Create a copy of NotesFeedState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesFeedStatusCopyWith<$Res> get status {
  
  return $NotesFeedStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

// dart format on
