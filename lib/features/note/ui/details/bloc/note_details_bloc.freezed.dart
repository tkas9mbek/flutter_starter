// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_details_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteDetailsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDetailsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteDetailsEvent()';
}


}

/// @nodoc
class $NoteDetailsEventCopyWith<$Res>  {
$NoteDetailsEventCopyWith(NoteDetailsEvent _, $Res Function(NoteDetailsEvent) __);
}


/// Adds pattern-matching-related methods to [NoteDetailsEvent].
extension NoteDetailsEventPatterns on NoteDetailsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _OpenedNoteDetailsEvent value)?  opened,TResult Function( _CompletionChangedNoteDetailsEvent value)?  completionChanged,TResult Function( _ChecklistItemToggledNoteDetailsEvent value)?  checklistItemToggled,TResult Function( _PreviewRefreshedNoteDetailsEvent value)?  previewRefreshed,TResult Function( _DeletedNoteDetailsEvent value)?  deleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenedNoteDetailsEvent() when opened != null:
return opened(_that);case _CompletionChangedNoteDetailsEvent() when completionChanged != null:
return completionChanged(_that);case _ChecklistItemToggledNoteDetailsEvent() when checklistItemToggled != null:
return checklistItemToggled(_that);case _PreviewRefreshedNoteDetailsEvent() when previewRefreshed != null:
return previewRefreshed(_that);case _DeletedNoteDetailsEvent() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _OpenedNoteDetailsEvent value)  opened,required TResult Function( _CompletionChangedNoteDetailsEvent value)  completionChanged,required TResult Function( _ChecklistItemToggledNoteDetailsEvent value)  checklistItemToggled,required TResult Function( _PreviewRefreshedNoteDetailsEvent value)  previewRefreshed,required TResult Function( _DeletedNoteDetailsEvent value)  deleted,}){
final _that = this;
switch (_that) {
case _OpenedNoteDetailsEvent():
return opened(_that);case _CompletionChangedNoteDetailsEvent():
return completionChanged(_that);case _ChecklistItemToggledNoteDetailsEvent():
return checklistItemToggled(_that);case _PreviewRefreshedNoteDetailsEvent():
return previewRefreshed(_that);case _DeletedNoteDetailsEvent():
return deleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _OpenedNoteDetailsEvent value)?  opened,TResult? Function( _CompletionChangedNoteDetailsEvent value)?  completionChanged,TResult? Function( _ChecklistItemToggledNoteDetailsEvent value)?  checklistItemToggled,TResult? Function( _PreviewRefreshedNoteDetailsEvent value)?  previewRefreshed,TResult? Function( _DeletedNoteDetailsEvent value)?  deleted,}){
final _that = this;
switch (_that) {
case _OpenedNoteDetailsEvent() when opened != null:
return opened(_that);case _CompletionChangedNoteDetailsEvent() when completionChanged != null:
return completionChanged(_that);case _ChecklistItemToggledNoteDetailsEvent() when checklistItemToggled != null:
return checklistItemToggled(_that);case _PreviewRefreshedNoteDetailsEvent() when previewRefreshed != null:
return previewRefreshed(_that);case _DeletedNoteDetailsEvent() when deleted != null:
return deleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Note note)?  opened,TResult Function( String noteId,  bool isDone)?  completionChanged,TResult Function( String noteId,  String itemId,  bool isDone)?  checklistItemToggled,TResult Function( String noteId)?  previewRefreshed,TResult Function( String noteId)?  deleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenedNoteDetailsEvent() when opened != null:
return opened(_that.note);case _CompletionChangedNoteDetailsEvent() when completionChanged != null:
return completionChanged(_that.noteId,_that.isDone);case _ChecklistItemToggledNoteDetailsEvent() when checklistItemToggled != null:
return checklistItemToggled(_that.noteId,_that.itemId,_that.isDone);case _PreviewRefreshedNoteDetailsEvent() when previewRefreshed != null:
return previewRefreshed(_that.noteId);case _DeletedNoteDetailsEvent() when deleted != null:
return deleted(_that.noteId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Note note)  opened,required TResult Function( String noteId,  bool isDone)  completionChanged,required TResult Function( String noteId,  String itemId,  bool isDone)  checklistItemToggled,required TResult Function( String noteId)  previewRefreshed,required TResult Function( String noteId)  deleted,}) {final _that = this;
switch (_that) {
case _OpenedNoteDetailsEvent():
return opened(_that.note);case _CompletionChangedNoteDetailsEvent():
return completionChanged(_that.noteId,_that.isDone);case _ChecklistItemToggledNoteDetailsEvent():
return checklistItemToggled(_that.noteId,_that.itemId,_that.isDone);case _PreviewRefreshedNoteDetailsEvent():
return previewRefreshed(_that.noteId);case _DeletedNoteDetailsEvent():
return deleted(_that.noteId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Note note)?  opened,TResult? Function( String noteId,  bool isDone)?  completionChanged,TResult? Function( String noteId,  String itemId,  bool isDone)?  checklistItemToggled,TResult? Function( String noteId)?  previewRefreshed,TResult? Function( String noteId)?  deleted,}) {final _that = this;
switch (_that) {
case _OpenedNoteDetailsEvent() when opened != null:
return opened(_that.note);case _CompletionChangedNoteDetailsEvent() when completionChanged != null:
return completionChanged(_that.noteId,_that.isDone);case _ChecklistItemToggledNoteDetailsEvent() when checklistItemToggled != null:
return checklistItemToggled(_that.noteId,_that.itemId,_that.isDone);case _PreviewRefreshedNoteDetailsEvent() when previewRefreshed != null:
return previewRefreshed(_that.noteId);case _DeletedNoteDetailsEvent() when deleted != null:
return deleted(_that.noteId);case _:
  return null;

}
}

}

/// @nodoc


class _OpenedNoteDetailsEvent implements NoteDetailsEvent {
  const _OpenedNoteDetailsEvent(this.note);
  

 final  Note note;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenedNoteDetailsEventCopyWith<_OpenedNoteDetailsEvent> get copyWith => __$OpenedNoteDetailsEventCopyWithImpl<_OpenedNoteDetailsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenedNoteDetailsEvent&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,note);

@override
String toString() {
  return 'NoteDetailsEvent.opened(note: $note)';
}


}

/// @nodoc
abstract mixin class _$OpenedNoteDetailsEventCopyWith<$Res> implements $NoteDetailsEventCopyWith<$Res> {
  factory _$OpenedNoteDetailsEventCopyWith(_OpenedNoteDetailsEvent value, $Res Function(_OpenedNoteDetailsEvent) _then) = __$OpenedNoteDetailsEventCopyWithImpl;
@useResult
$Res call({
 Note note
});


$NoteCopyWith<$Res> get note;

}
/// @nodoc
class __$OpenedNoteDetailsEventCopyWithImpl<$Res>
    implements _$OpenedNoteDetailsEventCopyWith<$Res> {
  __$OpenedNoteDetailsEventCopyWithImpl(this._self, this._then);

  final _OpenedNoteDetailsEvent _self;
  final $Res Function(_OpenedNoteDetailsEvent) _then;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? note = null,}) {
  return _then(_OpenedNoteDetailsEvent(
null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as Note,
  ));
}

/// Create a copy of NoteDetailsEvent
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


class _CompletionChangedNoteDetailsEvent implements NoteDetailsEvent {
  const _CompletionChangedNoteDetailsEvent(this.noteId, {required this.isDone});
  

 final  String noteId;
 final  bool isDone;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompletionChangedNoteDetailsEventCopyWith<_CompletionChangedNoteDetailsEvent> get copyWith => __$CompletionChangedNoteDetailsEventCopyWithImpl<_CompletionChangedNoteDetailsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompletionChangedNoteDetailsEvent&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.isDone, isDone) || other.isDone == isDone));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,isDone);

@override
String toString() {
  return 'NoteDetailsEvent.completionChanged(noteId: $noteId, isDone: $isDone)';
}


}

/// @nodoc
abstract mixin class _$CompletionChangedNoteDetailsEventCopyWith<$Res> implements $NoteDetailsEventCopyWith<$Res> {
  factory _$CompletionChangedNoteDetailsEventCopyWith(_CompletionChangedNoteDetailsEvent value, $Res Function(_CompletionChangedNoteDetailsEvent) _then) = __$CompletionChangedNoteDetailsEventCopyWithImpl;
@useResult
$Res call({
 String noteId, bool isDone
});




}
/// @nodoc
class __$CompletionChangedNoteDetailsEventCopyWithImpl<$Res>
    implements _$CompletionChangedNoteDetailsEventCopyWith<$Res> {
  __$CompletionChangedNoteDetailsEventCopyWithImpl(this._self, this._then);

  final _CompletionChangedNoteDetailsEvent _self;
  final $Res Function(_CompletionChangedNoteDetailsEvent) _then;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,Object? isDone = null,}) {
  return _then(_CompletionChangedNoteDetailsEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _ChecklistItemToggledNoteDetailsEvent implements NoteDetailsEvent {
  const _ChecklistItemToggledNoteDetailsEvent(this.noteId, this.itemId, {required this.isDone});
  

 final  String noteId;
 final  String itemId;
 final  bool isDone;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChecklistItemToggledNoteDetailsEventCopyWith<_ChecklistItemToggledNoteDetailsEvent> get copyWith => __$ChecklistItemToggledNoteDetailsEventCopyWithImpl<_ChecklistItemToggledNoteDetailsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChecklistItemToggledNoteDetailsEvent&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.isDone, isDone) || other.isDone == isDone));
}


@override
int get hashCode => Object.hash(runtimeType,noteId,itemId,isDone);

@override
String toString() {
  return 'NoteDetailsEvent.checklistItemToggled(noteId: $noteId, itemId: $itemId, isDone: $isDone)';
}


}

/// @nodoc
abstract mixin class _$ChecklistItemToggledNoteDetailsEventCopyWith<$Res> implements $NoteDetailsEventCopyWith<$Res> {
  factory _$ChecklistItemToggledNoteDetailsEventCopyWith(_ChecklistItemToggledNoteDetailsEvent value, $Res Function(_ChecklistItemToggledNoteDetailsEvent) _then) = __$ChecklistItemToggledNoteDetailsEventCopyWithImpl;
@useResult
$Res call({
 String noteId, String itemId, bool isDone
});




}
/// @nodoc
class __$ChecklistItemToggledNoteDetailsEventCopyWithImpl<$Res>
    implements _$ChecklistItemToggledNoteDetailsEventCopyWith<$Res> {
  __$ChecklistItemToggledNoteDetailsEventCopyWithImpl(this._self, this._then);

  final _ChecklistItemToggledNoteDetailsEvent _self;
  final $Res Function(_ChecklistItemToggledNoteDetailsEvent) _then;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,Object? itemId = null,Object? isDone = null,}) {
  return _then(_ChecklistItemToggledNoteDetailsEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _PreviewRefreshedNoteDetailsEvent implements NoteDetailsEvent {
  const _PreviewRefreshedNoteDetailsEvent(this.noteId);
  

 final  String noteId;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreviewRefreshedNoteDetailsEventCopyWith<_PreviewRefreshedNoteDetailsEvent> get copyWith => __$PreviewRefreshedNoteDetailsEventCopyWithImpl<_PreviewRefreshedNoteDetailsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreviewRefreshedNoteDetailsEvent&&(identical(other.noteId, noteId) || other.noteId == noteId));
}


@override
int get hashCode => Object.hash(runtimeType,noteId);

@override
String toString() {
  return 'NoteDetailsEvent.previewRefreshed(noteId: $noteId)';
}


}

/// @nodoc
abstract mixin class _$PreviewRefreshedNoteDetailsEventCopyWith<$Res> implements $NoteDetailsEventCopyWith<$Res> {
  factory _$PreviewRefreshedNoteDetailsEventCopyWith(_PreviewRefreshedNoteDetailsEvent value, $Res Function(_PreviewRefreshedNoteDetailsEvent) _then) = __$PreviewRefreshedNoteDetailsEventCopyWithImpl;
@useResult
$Res call({
 String noteId
});




}
/// @nodoc
class __$PreviewRefreshedNoteDetailsEventCopyWithImpl<$Res>
    implements _$PreviewRefreshedNoteDetailsEventCopyWith<$Res> {
  __$PreviewRefreshedNoteDetailsEventCopyWithImpl(this._self, this._then);

  final _PreviewRefreshedNoteDetailsEvent _self;
  final $Res Function(_PreviewRefreshedNoteDetailsEvent) _then;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,}) {
  return _then(_PreviewRefreshedNoteDetailsEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _DeletedNoteDetailsEvent implements NoteDetailsEvent {
  const _DeletedNoteDetailsEvent(this.noteId);
  

 final  String noteId;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletedNoteDetailsEventCopyWith<_DeletedNoteDetailsEvent> get copyWith => __$DeletedNoteDetailsEventCopyWithImpl<_DeletedNoteDetailsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletedNoteDetailsEvent&&(identical(other.noteId, noteId) || other.noteId == noteId));
}


@override
int get hashCode => Object.hash(runtimeType,noteId);

@override
String toString() {
  return 'NoteDetailsEvent.deleted(noteId: $noteId)';
}


}

/// @nodoc
abstract mixin class _$DeletedNoteDetailsEventCopyWith<$Res> implements $NoteDetailsEventCopyWith<$Res> {
  factory _$DeletedNoteDetailsEventCopyWith(_DeletedNoteDetailsEvent value, $Res Function(_DeletedNoteDetailsEvent) _then) = __$DeletedNoteDetailsEventCopyWithImpl;
@useResult
$Res call({
 String noteId
});




}
/// @nodoc
class __$DeletedNoteDetailsEventCopyWithImpl<$Res>
    implements _$DeletedNoteDetailsEventCopyWith<$Res> {
  __$DeletedNoteDetailsEventCopyWithImpl(this._self, this._then);

  final _DeletedNoteDetailsEvent _self;
  final $Res Function(_DeletedNoteDetailsEvent) _then;

/// Create a copy of NoteDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? noteId = null,}) {
  return _then(_DeletedNoteDetailsEvent(
null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$NoteDetailsStatus {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDetailsStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteDetailsStatus()';
}


}

/// @nodoc
class $NoteDetailsStatusCopyWith<$Res>  {
$NoteDetailsStatusCopyWith(NoteDetailsStatus _, $Res Function(NoteDetailsStatus) __);
}


/// Adds pattern-matching-related methods to [NoteDetailsStatus].
extension NoteDetailsStatusPatterns on NoteDetailsStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( IdleNoteDetailsStatus value)?  idle,TResult Function( WorkingNoteDetailsStatus value)?  working,TResult Function( DeletedNoteDetailsStatus value)?  deleted,TResult Function( FailureNoteDetailsStatus value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case IdleNoteDetailsStatus() when idle != null:
return idle(_that);case WorkingNoteDetailsStatus() when working != null:
return working(_that);case DeletedNoteDetailsStatus() when deleted != null:
return deleted(_that);case FailureNoteDetailsStatus() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( IdleNoteDetailsStatus value)  idle,required TResult Function( WorkingNoteDetailsStatus value)  working,required TResult Function( DeletedNoteDetailsStatus value)  deleted,required TResult Function( FailureNoteDetailsStatus value)  failure,}){
final _that = this;
switch (_that) {
case IdleNoteDetailsStatus():
return idle(_that);case WorkingNoteDetailsStatus():
return working(_that);case DeletedNoteDetailsStatus():
return deleted(_that);case FailureNoteDetailsStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( IdleNoteDetailsStatus value)?  idle,TResult? Function( WorkingNoteDetailsStatus value)?  working,TResult? Function( DeletedNoteDetailsStatus value)?  deleted,TResult? Function( FailureNoteDetailsStatus value)?  failure,}){
final _that = this;
switch (_that) {
case IdleNoteDetailsStatus() when idle != null:
return idle(_that);case WorkingNoteDetailsStatus() when working != null:
return working(_that);case DeletedNoteDetailsStatus() when deleted != null:
return deleted(_that);case FailureNoteDetailsStatus() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( NoteAction? action)?  working,TResult Function()?  deleted,TResult Function( AppException exception)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case IdleNoteDetailsStatus() when idle != null:
return idle();case WorkingNoteDetailsStatus() when working != null:
return working(_that.action);case DeletedNoteDetailsStatus() when deleted != null:
return deleted();case FailureNoteDetailsStatus() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( NoteAction? action)  working,required TResult Function()  deleted,required TResult Function( AppException exception)  failure,}) {final _that = this;
switch (_that) {
case IdleNoteDetailsStatus():
return idle();case WorkingNoteDetailsStatus():
return working(_that.action);case DeletedNoteDetailsStatus():
return deleted();case FailureNoteDetailsStatus():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( NoteAction? action)?  working,TResult? Function()?  deleted,TResult? Function( AppException exception)?  failure,}) {final _that = this;
switch (_that) {
case IdleNoteDetailsStatus() when idle != null:
return idle();case WorkingNoteDetailsStatus() when working != null:
return working(_that.action);case DeletedNoteDetailsStatus() when deleted != null:
return deleted();case FailureNoteDetailsStatus() when failure != null:
return failure(_that.exception);case _:
  return null;

}
}

}

/// @nodoc


class IdleNoteDetailsStatus implements NoteDetailsStatus {
  const IdleNoteDetailsStatus();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdleNoteDetailsStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteDetailsStatus.idle()';
}


}

/// @nodoc
class $IdleNoteDetailsStatusCopyWith<$Res> implements $NoteDetailsStatusCopyWith<$Res> {
$IdleNoteDetailsStatusCopyWith(IdleNoteDetailsStatus _, $Res Function(IdleNoteDetailsStatus) __);
}
/// @nodoc
class _$IdleNoteDetailsStatusCopyWithImpl<$Res>
    implements $IdleNoteDetailsStatusCopyWith<$Res> {
  _$IdleNoteDetailsStatusCopyWithImpl(this._self, this._then);

  final IdleNoteDetailsStatus _self;
  final $Res Function(IdleNoteDetailsStatus) _then;




}

/// @nodoc


class WorkingNoteDetailsStatus implements NoteDetailsStatus {
  const WorkingNoteDetailsStatus({this.action});
  

 final  NoteAction? action;

/// Create a copy of NoteDetailsStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkingNoteDetailsStatusCopyWith<WorkingNoteDetailsStatus> get copyWith => _$WorkingNoteDetailsStatusCopyWithImpl<WorkingNoteDetailsStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkingNoteDetailsStatus&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode => Object.hash(runtimeType,action);

@override
String toString() {
  return 'NoteDetailsStatus.working(action: $action)';
}


}

/// @nodoc
abstract mixin class $WorkingNoteDetailsStatusCopyWith<$Res> implements $NoteDetailsStatusCopyWith<$Res> {
  factory $WorkingNoteDetailsStatusCopyWith(WorkingNoteDetailsStatus value, $Res Function(WorkingNoteDetailsStatus) _then) = _$WorkingNoteDetailsStatusCopyWithImpl;
@useResult
$Res call({
 NoteAction? action
});




}
/// @nodoc
class _$WorkingNoteDetailsStatusCopyWithImpl<$Res>
    implements $WorkingNoteDetailsStatusCopyWith<$Res> {
  _$WorkingNoteDetailsStatusCopyWithImpl(this._self, this._then);

  final WorkingNoteDetailsStatus _self;
  final $Res Function(WorkingNoteDetailsStatus) _then;

/// Create a copy of NoteDetailsStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? action = freezed,}) {
  return _then(WorkingNoteDetailsStatus(
action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as NoteAction?,
  ));
}


}

/// @nodoc


class DeletedNoteDetailsStatus implements NoteDetailsStatus {
  const DeletedNoteDetailsStatus();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletedNoteDetailsStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteDetailsStatus.deleted()';
}


}

/// @nodoc
class $DeletedNoteDetailsStatusCopyWith<$Res> implements $NoteDetailsStatusCopyWith<$Res> {
$DeletedNoteDetailsStatusCopyWith(DeletedNoteDetailsStatus _, $Res Function(DeletedNoteDetailsStatus) __);
}
/// @nodoc
class _$DeletedNoteDetailsStatusCopyWithImpl<$Res>
    implements $DeletedNoteDetailsStatusCopyWith<$Res> {
  _$DeletedNoteDetailsStatusCopyWithImpl(this._self, this._then);

  final DeletedNoteDetailsStatus _self;
  final $Res Function(DeletedNoteDetailsStatus) _then;




}

/// @nodoc


class FailureNoteDetailsStatus implements NoteDetailsStatus {
  const FailureNoteDetailsStatus(this.exception);
  

 final  AppException exception;

/// Create a copy of NoteDetailsStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureNoteDetailsStatusCopyWith<FailureNoteDetailsStatus> get copyWith => _$FailureNoteDetailsStatusCopyWithImpl<FailureNoteDetailsStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailureNoteDetailsStatus&&(identical(other.exception, exception) || other.exception == exception));
}


@override
int get hashCode => Object.hash(runtimeType,exception);

@override
String toString() {
  return 'NoteDetailsStatus.failure(exception: $exception)';
}


}

/// @nodoc
abstract mixin class $FailureNoteDetailsStatusCopyWith<$Res> implements $NoteDetailsStatusCopyWith<$Res> {
  factory $FailureNoteDetailsStatusCopyWith(FailureNoteDetailsStatus value, $Res Function(FailureNoteDetailsStatus) _then) = _$FailureNoteDetailsStatusCopyWithImpl;
@useResult
$Res call({
 AppException exception
});




}
/// @nodoc
class _$FailureNoteDetailsStatusCopyWithImpl<$Res>
    implements $FailureNoteDetailsStatusCopyWith<$Res> {
  _$FailureNoteDetailsStatusCopyWithImpl(this._self, this._then);

  final FailureNoteDetailsStatus _self;
  final $Res Function(FailureNoteDetailsStatus) _then;

/// Create a copy of NoteDetailsStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exception = null,}) {
  return _then(FailureNoteDetailsStatus(
null == exception ? _self.exception : exception // ignore: cast_nullable_to_non_nullable
as AppException,
  ));
}


}

/// @nodoc
mixin _$NoteDetailsState {

 NoteDetailsStatus get status; Note? get note;
/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDetailsStateCopyWith<NoteDetailsState> get copyWith => _$NoteDetailsStateCopyWithImpl<NoteDetailsState>(this as NoteDetailsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDetailsState&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,status,note);

@override
String toString() {
  return 'NoteDetailsState(status: $status, note: $note)';
}


}

/// @nodoc
abstract mixin class $NoteDetailsStateCopyWith<$Res>  {
  factory $NoteDetailsStateCopyWith(NoteDetailsState value, $Res Function(NoteDetailsState) _then) = _$NoteDetailsStateCopyWithImpl;
@useResult
$Res call({
 NoteDetailsStatus status, Note? note
});


$NoteDetailsStatusCopyWith<$Res> get status;$NoteCopyWith<$Res>? get note;

}
/// @nodoc
class _$NoteDetailsStateCopyWithImpl<$Res>
    implements $NoteDetailsStateCopyWith<$Res> {
  _$NoteDetailsStateCopyWithImpl(this._self, this._then);

  final NoteDetailsState _self;
  final $Res Function(NoteDetailsState) _then;

/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? note = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoteDetailsStatus,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as Note?,
  ));
}
/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDetailsStatusCopyWith<$Res> get status {
  
  return $NoteDetailsStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteCopyWith<$Res>? get note {
    if (_self.note == null) {
    return null;
  }

  return $NoteCopyWith<$Res>(_self.note!, (value) {
    return _then(_self.copyWith(note: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoteDetailsState].
extension NoteDetailsStatePatterns on NoteDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteDetailsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteDetailsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteDetailsState value)  $default,){
final _that = this;
switch (_that) {
case _NoteDetailsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteDetailsState value)?  $default,){
final _that = this;
switch (_that) {
case _NoteDetailsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoteDetailsStatus status,  Note? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteDetailsState() when $default != null:
return $default(_that.status,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoteDetailsStatus status,  Note? note)  $default,) {final _that = this;
switch (_that) {
case _NoteDetailsState():
return $default(_that.status,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoteDetailsStatus status,  Note? note)?  $default,) {final _that = this;
switch (_that) {
case _NoteDetailsState() when $default != null:
return $default(_that.status,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _NoteDetailsState extends NoteDetailsState {
  const _NoteDetailsState({this.status = const NoteDetailsStatus.idle(), this.note}): super._();
  

@override@JsonKey() final  NoteDetailsStatus status;
@override final  Note? note;

/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteDetailsStateCopyWith<_NoteDetailsState> get copyWith => __$NoteDetailsStateCopyWithImpl<_NoteDetailsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteDetailsState&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,status,note);

@override
String toString() {
  return 'NoteDetailsState(status: $status, note: $note)';
}


}

/// @nodoc
abstract mixin class _$NoteDetailsStateCopyWith<$Res> implements $NoteDetailsStateCopyWith<$Res> {
  factory _$NoteDetailsStateCopyWith(_NoteDetailsState value, $Res Function(_NoteDetailsState) _then) = __$NoteDetailsStateCopyWithImpl;
@override @useResult
$Res call({
 NoteDetailsStatus status, Note? note
});


@override $NoteDetailsStatusCopyWith<$Res> get status;@override $NoteCopyWith<$Res>? get note;

}
/// @nodoc
class __$NoteDetailsStateCopyWithImpl<$Res>
    implements _$NoteDetailsStateCopyWith<$Res> {
  __$NoteDetailsStateCopyWithImpl(this._self, this._then);

  final _NoteDetailsState _self;
  final $Res Function(_NoteDetailsState) _then;

/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? note = freezed,}) {
  return _then(_NoteDetailsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoteDetailsStatus,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as Note?,
  ));
}

/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDetailsStatusCopyWith<$Res> get status {
  
  return $NoteDetailsStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}/// Create a copy of NoteDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteCopyWith<$Res>? get note {
    if (_self.note == null) {
    return null;
  }

  return $NoteCopyWith<$Res>(_self.note!, (value) {
    return _then(_self.copyWith(note: value));
  });
}
}

// dart format on
