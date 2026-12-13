// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_editor_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteEditorEvent {

 NoteCreateRequest get request;
/// Create a copy of NoteEditorEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditorEventCopyWith<NoteEditorEvent> get copyWith => _$NoteEditorEventCopyWithImpl<NoteEditorEvent>(this as NoteEditorEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditorEvent&&(identical(other.request, request) || other.request == request));
}


@override
int get hashCode => Object.hash(runtimeType,request);

@override
String toString() {
  return 'NoteEditorEvent(request: $request)';
}


}

/// @nodoc
abstract mixin class $NoteEditorEventCopyWith<$Res>  {
  factory $NoteEditorEventCopyWith(NoteEditorEvent value, $Res Function(NoteEditorEvent) _then) = _$NoteEditorEventCopyWithImpl;
@useResult
$Res call({
 NoteCreateRequest request
});


$NoteCreateRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$NoteEditorEventCopyWithImpl<$Res>
    implements $NoteEditorEventCopyWith<$Res> {
  _$NoteEditorEventCopyWithImpl(this._self, this._then);

  final NoteEditorEvent _self;
  final $Res Function(NoteEditorEvent) _then;

/// Create a copy of NoteEditorEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,}) {
  return _then(_self.copyWith(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as NoteCreateRequest,
  ));
}
/// Create a copy of NoteEditorEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteCreateRequestCopyWith<$Res> get request {
  
  return $NoteCreateRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoteEditorEvent].
extension NoteEditorEventPatterns on NoteEditorEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _SubmittedNoteEditorEvent value)?  submitted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmittedNoteEditorEvent() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _SubmittedNoteEditorEvent value)  submitted,}){
final _that = this;
switch (_that) {
case _SubmittedNoteEditorEvent():
return submitted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _SubmittedNoteEditorEvent value)?  submitted,}){
final _that = this;
switch (_that) {
case _SubmittedNoteEditorEvent() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NoteCreateRequest request)?  submitted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmittedNoteEditorEvent() when submitted != null:
return submitted(_that.request);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NoteCreateRequest request)  submitted,}) {final _that = this;
switch (_that) {
case _SubmittedNoteEditorEvent():
return submitted(_that.request);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NoteCreateRequest request)?  submitted,}) {final _that = this;
switch (_that) {
case _SubmittedNoteEditorEvent() when submitted != null:
return submitted(_that.request);case _:
  return null;

}
}

}

/// @nodoc


class _SubmittedNoteEditorEvent implements NoteEditorEvent {
  const _SubmittedNoteEditorEvent(this.request);
  

@override final  NoteCreateRequest request;

/// Create a copy of NoteEditorEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmittedNoteEditorEventCopyWith<_SubmittedNoteEditorEvent> get copyWith => __$SubmittedNoteEditorEventCopyWithImpl<_SubmittedNoteEditorEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmittedNoteEditorEvent&&(identical(other.request, request) || other.request == request));
}


@override
int get hashCode => Object.hash(runtimeType,request);

@override
String toString() {
  return 'NoteEditorEvent.submitted(request: $request)';
}


}

/// @nodoc
abstract mixin class _$SubmittedNoteEditorEventCopyWith<$Res> implements $NoteEditorEventCopyWith<$Res> {
  factory _$SubmittedNoteEditorEventCopyWith(_SubmittedNoteEditorEvent value, $Res Function(_SubmittedNoteEditorEvent) _then) = __$SubmittedNoteEditorEventCopyWithImpl;
@override @useResult
$Res call({
 NoteCreateRequest request
});


@override $NoteCreateRequestCopyWith<$Res> get request;

}
/// @nodoc
class __$SubmittedNoteEditorEventCopyWithImpl<$Res>
    implements _$SubmittedNoteEditorEventCopyWith<$Res> {
  __$SubmittedNoteEditorEventCopyWithImpl(this._self, this._then);

  final _SubmittedNoteEditorEvent _self;
  final $Res Function(_SubmittedNoteEditorEvent) _then;

/// Create a copy of NoteEditorEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,}) {
  return _then(_SubmittedNoteEditorEvent(
null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as NoteCreateRequest,
  ));
}

/// Create a copy of NoteEditorEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteCreateRequestCopyWith<$Res> get request {
  
  return $NoteCreateRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc
mixin _$NoteEditorState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditorState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteEditorState()';
}


}

/// @nodoc
class $NoteEditorStateCopyWith<$Res>  {
$NoteEditorStateCopyWith(NoteEditorState _, $Res Function(NoteEditorState) __);
}


/// Adds pattern-matching-related methods to [NoteEditorState].
extension NoteEditorStatePatterns on NoteEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InitialNoteEditorState value)?  initial,TResult Function( LoadingNoteEditorState value)?  loading,TResult Function( InvalidNoteEditorState value)?  invalid,TResult Function( SuccessNoteEditorState value)?  success,TResult Function( FailureNoteEditorState value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InitialNoteEditorState() when initial != null:
return initial(_that);case LoadingNoteEditorState() when loading != null:
return loading(_that);case InvalidNoteEditorState() when invalid != null:
return invalid(_that);case SuccessNoteEditorState() when success != null:
return success(_that);case FailureNoteEditorState() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InitialNoteEditorState value)  initial,required TResult Function( LoadingNoteEditorState value)  loading,required TResult Function( InvalidNoteEditorState value)  invalid,required TResult Function( SuccessNoteEditorState value)  success,required TResult Function( FailureNoteEditorState value)  failure,}){
final _that = this;
switch (_that) {
case InitialNoteEditorState():
return initial(_that);case LoadingNoteEditorState():
return loading(_that);case InvalidNoteEditorState():
return invalid(_that);case SuccessNoteEditorState():
return success(_that);case FailureNoteEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InitialNoteEditorState value)?  initial,TResult? Function( LoadingNoteEditorState value)?  loading,TResult? Function( InvalidNoteEditorState value)?  invalid,TResult? Function( SuccessNoteEditorState value)?  success,TResult? Function( FailureNoteEditorState value)?  failure,}){
final _that = this;
switch (_that) {
case InitialNoteEditorState() when initial != null:
return initial(_that);case LoadingNoteEditorState() when loading != null:
return loading(_that);case InvalidNoteEditorState() when invalid != null:
return invalid(_that);case SuccessNoteEditorState() when success != null:
return success(_that);case FailureNoteEditorState() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<NoteIssue> issues)?  invalid,TResult Function( Note note)?  success,TResult Function( AppException exception)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InitialNoteEditorState() when initial != null:
return initial();case LoadingNoteEditorState() when loading != null:
return loading();case InvalidNoteEditorState() when invalid != null:
return invalid(_that.issues);case SuccessNoteEditorState() when success != null:
return success(_that.note);case FailureNoteEditorState() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<NoteIssue> issues)  invalid,required TResult Function( Note note)  success,required TResult Function( AppException exception)  failure,}) {final _that = this;
switch (_that) {
case InitialNoteEditorState():
return initial();case LoadingNoteEditorState():
return loading();case InvalidNoteEditorState():
return invalid(_that.issues);case SuccessNoteEditorState():
return success(_that.note);case FailureNoteEditorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<NoteIssue> issues)?  invalid,TResult? Function( Note note)?  success,TResult? Function( AppException exception)?  failure,}) {final _that = this;
switch (_that) {
case InitialNoteEditorState() when initial != null:
return initial();case LoadingNoteEditorState() when loading != null:
return loading();case InvalidNoteEditorState() when invalid != null:
return invalid(_that.issues);case SuccessNoteEditorState() when success != null:
return success(_that.note);case FailureNoteEditorState() when failure != null:
return failure(_that.exception);case _:
  return null;

}
}

}

/// @nodoc


class InitialNoteEditorState extends NoteEditorState {
  const InitialNoteEditorState(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InitialNoteEditorState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteEditorState.initial()';
}


}

/// @nodoc
class $InitialNoteEditorStateCopyWith<$Res> implements $NoteEditorStateCopyWith<$Res> {
$InitialNoteEditorStateCopyWith(InitialNoteEditorState _, $Res Function(InitialNoteEditorState) __);
}
/// @nodoc
class _$InitialNoteEditorStateCopyWithImpl<$Res>
    implements $InitialNoteEditorStateCopyWith<$Res> {
  _$InitialNoteEditorStateCopyWithImpl(this._self, this._then);

  final InitialNoteEditorState _self;
  final $Res Function(InitialNoteEditorState) _then;




}

/// @nodoc


class LoadingNoteEditorState extends NoteEditorState {
  const LoadingNoteEditorState(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadingNoteEditorState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteEditorState.loading()';
}


}

/// @nodoc
class $LoadingNoteEditorStateCopyWith<$Res> implements $NoteEditorStateCopyWith<$Res> {
$LoadingNoteEditorStateCopyWith(LoadingNoteEditorState _, $Res Function(LoadingNoteEditorState) __);
}
/// @nodoc
class _$LoadingNoteEditorStateCopyWithImpl<$Res>
    implements $LoadingNoteEditorStateCopyWith<$Res> {
  _$LoadingNoteEditorStateCopyWithImpl(this._self, this._then);

  final LoadingNoteEditorState _self;
  final $Res Function(LoadingNoteEditorState) _then;




}

/// @nodoc


class InvalidNoteEditorState extends NoteEditorState {
  const InvalidNoteEditorState(this.issues): super._();
  

 final  List<NoteIssue> issues;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvalidNoteEditorStateCopyWith<InvalidNoteEditorState> get copyWith => _$InvalidNoteEditorStateCopyWithImpl<InvalidNoteEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvalidNoteEditorState&&const DeepCollectionEquality().equals(other.issues, issues));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(issues));

@override
String toString() {
  return 'NoteEditorState.invalid(issues: $issues)';
}


}

/// @nodoc
abstract mixin class $InvalidNoteEditorStateCopyWith<$Res> implements $NoteEditorStateCopyWith<$Res> {
  factory $InvalidNoteEditorStateCopyWith(InvalidNoteEditorState value, $Res Function(InvalidNoteEditorState) _then) = _$InvalidNoteEditorStateCopyWithImpl;
@useResult
$Res call({
 List<NoteIssue> issues
});




}
/// @nodoc
class _$InvalidNoteEditorStateCopyWithImpl<$Res>
    implements $InvalidNoteEditorStateCopyWith<$Res> {
  _$InvalidNoteEditorStateCopyWithImpl(this._self, this._then);

  final InvalidNoteEditorState _self;
  final $Res Function(InvalidNoteEditorState) _then;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issues = null,}) {
  return _then(InvalidNoteEditorState(
null == issues ? _self.issues : issues // ignore: cast_nullable_to_non_nullable
as List<NoteIssue>,
  ));
}


}

/// @nodoc


class SuccessNoteEditorState extends NoteEditorState {
  const SuccessNoteEditorState(this.note): super._();
  

 final  Note note;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuccessNoteEditorStateCopyWith<SuccessNoteEditorState> get copyWith => _$SuccessNoteEditorStateCopyWithImpl<SuccessNoteEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuccessNoteEditorState&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,note);

@override
String toString() {
  return 'NoteEditorState.success(note: $note)';
}


}

/// @nodoc
abstract mixin class $SuccessNoteEditorStateCopyWith<$Res> implements $NoteEditorStateCopyWith<$Res> {
  factory $SuccessNoteEditorStateCopyWith(SuccessNoteEditorState value, $Res Function(SuccessNoteEditorState) _then) = _$SuccessNoteEditorStateCopyWithImpl;
@useResult
$Res call({
 Note note
});


$NoteCopyWith<$Res> get note;

}
/// @nodoc
class _$SuccessNoteEditorStateCopyWithImpl<$Res>
    implements $SuccessNoteEditorStateCopyWith<$Res> {
  _$SuccessNoteEditorStateCopyWithImpl(this._self, this._then);

  final SuccessNoteEditorState _self;
  final $Res Function(SuccessNoteEditorState) _then;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? note = null,}) {
  return _then(SuccessNoteEditorState(
null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as Note,
  ));
}

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteCopyWith<$Res> get note {
  
  return $NoteCopyWith<$Res>(_self.note, (value) {
    return _then(_self.copyWith(note: value));
  });
}
}

/// @nodoc


class FailureNoteEditorState extends NoteEditorState {
  const FailureNoteEditorState(this.exception): super._();
  

 final  AppException exception;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureNoteEditorStateCopyWith<FailureNoteEditorState> get copyWith => _$FailureNoteEditorStateCopyWithImpl<FailureNoteEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailureNoteEditorState&&(identical(other.exception, exception) || other.exception == exception));
}


@override
int get hashCode => Object.hash(runtimeType,exception);

@override
String toString() {
  return 'NoteEditorState.failure(exception: $exception)';
}


}

/// @nodoc
abstract mixin class $FailureNoteEditorStateCopyWith<$Res> implements $NoteEditorStateCopyWith<$Res> {
  factory $FailureNoteEditorStateCopyWith(FailureNoteEditorState value, $Res Function(FailureNoteEditorState) _then) = _$FailureNoteEditorStateCopyWithImpl;
@useResult
$Res call({
 AppException exception
});




}
/// @nodoc
class _$FailureNoteEditorStateCopyWithImpl<$Res>
    implements $FailureNoteEditorStateCopyWith<$Res> {
  _$FailureNoteEditorStateCopyWithImpl(this._self, this._then);

  final FailureNoteEditorState _self;
  final $Res Function(FailureNoteEditorState) _then;

/// Create a copy of NoteEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exception = null,}) {
  return _then(FailureNoteEditorState(
null == exception ? _self.exception : exception // ignore: cast_nullable_to_non_nullable
as AppException,
  ));
}


}

// dart format on
