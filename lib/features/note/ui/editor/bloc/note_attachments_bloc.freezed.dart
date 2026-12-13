// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_attachments_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteAttachmentsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteAttachmentsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteAttachmentsEvent()';
}


}

/// @nodoc
class $NoteAttachmentsEventCopyWith<$Res>  {
$NoteAttachmentsEventCopyWith(NoteAttachmentsEvent _, $Res Function(NoteAttachmentsEvent) __);
}


/// Adds pattern-matching-related methods to [NoteAttachmentsEvent].
extension NoteAttachmentsEventPatterns on NoteAttachmentsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _PickRequestedNoteAttachmentsEvent value)?  pickRequested,TResult Function( _RetriedNoteAttachmentsEvent value)?  retried,TResult Function( _RemovedNoteAttachmentsEvent value)?  removed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PickRequestedNoteAttachmentsEvent() when pickRequested != null:
return pickRequested(_that);case _RetriedNoteAttachmentsEvent() when retried != null:
return retried(_that);case _RemovedNoteAttachmentsEvent() when removed != null:
return removed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _PickRequestedNoteAttachmentsEvent value)  pickRequested,required TResult Function( _RetriedNoteAttachmentsEvent value)  retried,required TResult Function( _RemovedNoteAttachmentsEvent value)  removed,}){
final _that = this;
switch (_that) {
case _PickRequestedNoteAttachmentsEvent():
return pickRequested(_that);case _RetriedNoteAttachmentsEvent():
return retried(_that);case _RemovedNoteAttachmentsEvent():
return removed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _PickRequestedNoteAttachmentsEvent value)?  pickRequested,TResult? Function( _RetriedNoteAttachmentsEvent value)?  retried,TResult? Function( _RemovedNoteAttachmentsEvent value)?  removed,}){
final _that = this;
switch (_that) {
case _PickRequestedNoteAttachmentsEvent() when pickRequested != null:
return pickRequested(_that);case _RetriedNoteAttachmentsEvent() when retried != null:
return retried(_that);case _RemovedNoteAttachmentsEvent() when removed != null:
return removed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NoteAttachmentKind kind)?  pickRequested,TResult Function( String uploadId)?  retried,TResult Function( String uploadId)?  removed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PickRequestedNoteAttachmentsEvent() when pickRequested != null:
return pickRequested(_that.kind);case _RetriedNoteAttachmentsEvent() when retried != null:
return retried(_that.uploadId);case _RemovedNoteAttachmentsEvent() when removed != null:
return removed(_that.uploadId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NoteAttachmentKind kind)  pickRequested,required TResult Function( String uploadId)  retried,required TResult Function( String uploadId)  removed,}) {final _that = this;
switch (_that) {
case _PickRequestedNoteAttachmentsEvent():
return pickRequested(_that.kind);case _RetriedNoteAttachmentsEvent():
return retried(_that.uploadId);case _RemovedNoteAttachmentsEvent():
return removed(_that.uploadId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NoteAttachmentKind kind)?  pickRequested,TResult? Function( String uploadId)?  retried,TResult? Function( String uploadId)?  removed,}) {final _that = this;
switch (_that) {
case _PickRequestedNoteAttachmentsEvent() when pickRequested != null:
return pickRequested(_that.kind);case _RetriedNoteAttachmentsEvent() when retried != null:
return retried(_that.uploadId);case _RemovedNoteAttachmentsEvent() when removed != null:
return removed(_that.uploadId);case _:
  return null;

}
}

}

/// @nodoc


class _PickRequestedNoteAttachmentsEvent implements NoteAttachmentsEvent {
  const _PickRequestedNoteAttachmentsEvent(this.kind);
  

 final  NoteAttachmentKind kind;

/// Create a copy of NoteAttachmentsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PickRequestedNoteAttachmentsEventCopyWith<_PickRequestedNoteAttachmentsEvent> get copyWith => __$PickRequestedNoteAttachmentsEventCopyWithImpl<_PickRequestedNoteAttachmentsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PickRequestedNoteAttachmentsEvent&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode => Object.hash(runtimeType,kind);

@override
String toString() {
  return 'NoteAttachmentsEvent.pickRequested(kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$PickRequestedNoteAttachmentsEventCopyWith<$Res> implements $NoteAttachmentsEventCopyWith<$Res> {
  factory _$PickRequestedNoteAttachmentsEventCopyWith(_PickRequestedNoteAttachmentsEvent value, $Res Function(_PickRequestedNoteAttachmentsEvent) _then) = __$PickRequestedNoteAttachmentsEventCopyWithImpl;
@useResult
$Res call({
 NoteAttachmentKind kind
});




}
/// @nodoc
class __$PickRequestedNoteAttachmentsEventCopyWithImpl<$Res>
    implements _$PickRequestedNoteAttachmentsEventCopyWith<$Res> {
  __$PickRequestedNoteAttachmentsEventCopyWithImpl(this._self, this._then);

  final _PickRequestedNoteAttachmentsEvent _self;
  final $Res Function(_PickRequestedNoteAttachmentsEvent) _then;

/// Create a copy of NoteAttachmentsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,}) {
  return _then(_PickRequestedNoteAttachmentsEvent(
null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NoteAttachmentKind,
  ));
}


}

/// @nodoc


class _RetriedNoteAttachmentsEvent implements NoteAttachmentsEvent {
  const _RetriedNoteAttachmentsEvent(this.uploadId);
  

 final  String uploadId;

/// Create a copy of NoteAttachmentsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RetriedNoteAttachmentsEventCopyWith<_RetriedNoteAttachmentsEvent> get copyWith => __$RetriedNoteAttachmentsEventCopyWithImpl<_RetriedNoteAttachmentsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RetriedNoteAttachmentsEvent&&(identical(other.uploadId, uploadId) || other.uploadId == uploadId));
}


@override
int get hashCode => Object.hash(runtimeType,uploadId);

@override
String toString() {
  return 'NoteAttachmentsEvent.retried(uploadId: $uploadId)';
}


}

/// @nodoc
abstract mixin class _$RetriedNoteAttachmentsEventCopyWith<$Res> implements $NoteAttachmentsEventCopyWith<$Res> {
  factory _$RetriedNoteAttachmentsEventCopyWith(_RetriedNoteAttachmentsEvent value, $Res Function(_RetriedNoteAttachmentsEvent) _then) = __$RetriedNoteAttachmentsEventCopyWithImpl;
@useResult
$Res call({
 String uploadId
});




}
/// @nodoc
class __$RetriedNoteAttachmentsEventCopyWithImpl<$Res>
    implements _$RetriedNoteAttachmentsEventCopyWith<$Res> {
  __$RetriedNoteAttachmentsEventCopyWithImpl(this._self, this._then);

  final _RetriedNoteAttachmentsEvent _self;
  final $Res Function(_RetriedNoteAttachmentsEvent) _then;

/// Create a copy of NoteAttachmentsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uploadId = null,}) {
  return _then(_RetriedNoteAttachmentsEvent(
null == uploadId ? _self.uploadId : uploadId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _RemovedNoteAttachmentsEvent implements NoteAttachmentsEvent {
  const _RemovedNoteAttachmentsEvent(this.uploadId);
  

 final  String uploadId;

/// Create a copy of NoteAttachmentsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemovedNoteAttachmentsEventCopyWith<_RemovedNoteAttachmentsEvent> get copyWith => __$RemovedNoteAttachmentsEventCopyWithImpl<_RemovedNoteAttachmentsEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemovedNoteAttachmentsEvent&&(identical(other.uploadId, uploadId) || other.uploadId == uploadId));
}


@override
int get hashCode => Object.hash(runtimeType,uploadId);

@override
String toString() {
  return 'NoteAttachmentsEvent.removed(uploadId: $uploadId)';
}


}

/// @nodoc
abstract mixin class _$RemovedNoteAttachmentsEventCopyWith<$Res> implements $NoteAttachmentsEventCopyWith<$Res> {
  factory _$RemovedNoteAttachmentsEventCopyWith(_RemovedNoteAttachmentsEvent value, $Res Function(_RemovedNoteAttachmentsEvent) _then) = __$RemovedNoteAttachmentsEventCopyWithImpl;
@useResult
$Res call({
 String uploadId
});




}
/// @nodoc
class __$RemovedNoteAttachmentsEventCopyWithImpl<$Res>
    implements _$RemovedNoteAttachmentsEventCopyWith<$Res> {
  __$RemovedNoteAttachmentsEventCopyWithImpl(this._self, this._then);

  final _RemovedNoteAttachmentsEvent _self;
  final $Res Function(_RemovedNoteAttachmentsEvent) _then;

/// Create a copy of NoteAttachmentsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uploadId = null,}) {
  return _then(_RemovedNoteAttachmentsEvent(
null == uploadId ? _self.uploadId : uploadId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$NoteAttachmentUploadStatus {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteAttachmentUploadStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteAttachmentUploadStatus()';
}


}

/// @nodoc
class $NoteAttachmentUploadStatusCopyWith<$Res>  {
$NoteAttachmentUploadStatusCopyWith(NoteAttachmentUploadStatus _, $Res Function(NoteAttachmentUploadStatus) __);
}


/// Adds pattern-matching-related methods to [NoteAttachmentUploadStatus].
extension NoteAttachmentUploadStatusPatterns on NoteAttachmentUploadStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UploadingNoteAttachmentStatus value)?  uploading,TResult Function( SuccessNoteAttachmentStatus value)?  success,TResult Function( FailureNoteAttachmentStatus value)?  failure,TResult Function( RejectedNoteAttachmentStatus value)?  rejected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UploadingNoteAttachmentStatus() when uploading != null:
return uploading(_that);case SuccessNoteAttachmentStatus() when success != null:
return success(_that);case FailureNoteAttachmentStatus() when failure != null:
return failure(_that);case RejectedNoteAttachmentStatus() when rejected != null:
return rejected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UploadingNoteAttachmentStatus value)  uploading,required TResult Function( SuccessNoteAttachmentStatus value)  success,required TResult Function( FailureNoteAttachmentStatus value)  failure,required TResult Function( RejectedNoteAttachmentStatus value)  rejected,}){
final _that = this;
switch (_that) {
case UploadingNoteAttachmentStatus():
return uploading(_that);case SuccessNoteAttachmentStatus():
return success(_that);case FailureNoteAttachmentStatus():
return failure(_that);case RejectedNoteAttachmentStatus():
return rejected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UploadingNoteAttachmentStatus value)?  uploading,TResult? Function( SuccessNoteAttachmentStatus value)?  success,TResult? Function( FailureNoteAttachmentStatus value)?  failure,TResult? Function( RejectedNoteAttachmentStatus value)?  rejected,}){
final _that = this;
switch (_that) {
case UploadingNoteAttachmentStatus() when uploading != null:
return uploading(_that);case SuccessNoteAttachmentStatus() when success != null:
return success(_that);case FailureNoteAttachmentStatus() when failure != null:
return failure(_that);case RejectedNoteAttachmentStatus() when rejected != null:
return rejected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( double progress)?  uploading,TResult Function( NoteAttachment attachment)?  success,TResult Function( AppException exception)?  failure,TResult Function( NoteIssue issue)?  rejected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UploadingNoteAttachmentStatus() when uploading != null:
return uploading(_that.progress);case SuccessNoteAttachmentStatus() when success != null:
return success(_that.attachment);case FailureNoteAttachmentStatus() when failure != null:
return failure(_that.exception);case RejectedNoteAttachmentStatus() when rejected != null:
return rejected(_that.issue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( double progress)  uploading,required TResult Function( NoteAttachment attachment)  success,required TResult Function( AppException exception)  failure,required TResult Function( NoteIssue issue)  rejected,}) {final _that = this;
switch (_that) {
case UploadingNoteAttachmentStatus():
return uploading(_that.progress);case SuccessNoteAttachmentStatus():
return success(_that.attachment);case FailureNoteAttachmentStatus():
return failure(_that.exception);case RejectedNoteAttachmentStatus():
return rejected(_that.issue);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( double progress)?  uploading,TResult? Function( NoteAttachment attachment)?  success,TResult? Function( AppException exception)?  failure,TResult? Function( NoteIssue issue)?  rejected,}) {final _that = this;
switch (_that) {
case UploadingNoteAttachmentStatus() when uploading != null:
return uploading(_that.progress);case SuccessNoteAttachmentStatus() when success != null:
return success(_that.attachment);case FailureNoteAttachmentStatus() when failure != null:
return failure(_that.exception);case RejectedNoteAttachmentStatus() when rejected != null:
return rejected(_that.issue);case _:
  return null;

}
}

}

/// @nodoc


class UploadingNoteAttachmentStatus implements NoteAttachmentUploadStatus {
  const UploadingNoteAttachmentStatus({this.progress = 0});
  

@JsonKey() final  double progress;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadingNoteAttachmentStatusCopyWith<UploadingNoteAttachmentStatus> get copyWith => _$UploadingNoteAttachmentStatusCopyWithImpl<UploadingNoteAttachmentStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadingNoteAttachmentStatus&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode => Object.hash(runtimeType,progress);

@override
String toString() {
  return 'NoteAttachmentUploadStatus.uploading(progress: $progress)';
}


}

/// @nodoc
abstract mixin class $UploadingNoteAttachmentStatusCopyWith<$Res> implements $NoteAttachmentUploadStatusCopyWith<$Res> {
  factory $UploadingNoteAttachmentStatusCopyWith(UploadingNoteAttachmentStatus value, $Res Function(UploadingNoteAttachmentStatus) _then) = _$UploadingNoteAttachmentStatusCopyWithImpl;
@useResult
$Res call({
 double progress
});




}
/// @nodoc
class _$UploadingNoteAttachmentStatusCopyWithImpl<$Res>
    implements $UploadingNoteAttachmentStatusCopyWith<$Res> {
  _$UploadingNoteAttachmentStatusCopyWithImpl(this._self, this._then);

  final UploadingNoteAttachmentStatus _self;
  final $Res Function(UploadingNoteAttachmentStatus) _then;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? progress = null,}) {
  return _then(UploadingNoteAttachmentStatus(
progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SuccessNoteAttachmentStatus implements NoteAttachmentUploadStatus {
  const SuccessNoteAttachmentStatus(this.attachment);
  

 final  NoteAttachment attachment;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SuccessNoteAttachmentStatusCopyWith<SuccessNoteAttachmentStatus> get copyWith => _$SuccessNoteAttachmentStatusCopyWithImpl<SuccessNoteAttachmentStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SuccessNoteAttachmentStatus&&(identical(other.attachment, attachment) || other.attachment == attachment));
}


@override
int get hashCode => Object.hash(runtimeType,attachment);

@override
String toString() {
  return 'NoteAttachmentUploadStatus.success(attachment: $attachment)';
}


}

/// @nodoc
abstract mixin class $SuccessNoteAttachmentStatusCopyWith<$Res> implements $NoteAttachmentUploadStatusCopyWith<$Res> {
  factory $SuccessNoteAttachmentStatusCopyWith(SuccessNoteAttachmentStatus value, $Res Function(SuccessNoteAttachmentStatus) _then) = _$SuccessNoteAttachmentStatusCopyWithImpl;
@useResult
$Res call({
 NoteAttachment attachment
});


$NoteAttachmentCopyWith<$Res> get attachment;

}
/// @nodoc
class _$SuccessNoteAttachmentStatusCopyWithImpl<$Res>
    implements $SuccessNoteAttachmentStatusCopyWith<$Res> {
  _$SuccessNoteAttachmentStatusCopyWithImpl(this._self, this._then);

  final SuccessNoteAttachmentStatus _self;
  final $Res Function(SuccessNoteAttachmentStatus) _then;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? attachment = null,}) {
  return _then(SuccessNoteAttachmentStatus(
null == attachment ? _self.attachment : attachment // ignore: cast_nullable_to_non_nullable
as NoteAttachment,
  ));
}

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteAttachmentCopyWith<$Res> get attachment {
  
  return $NoteAttachmentCopyWith<$Res>(_self.attachment, (value) {
    return _then(_self.copyWith(attachment: value));
  });
}
}

/// @nodoc


class FailureNoteAttachmentStatus implements NoteAttachmentUploadStatus {
  const FailureNoteAttachmentStatus(this.exception);
  

 final  AppException exception;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailureNoteAttachmentStatusCopyWith<FailureNoteAttachmentStatus> get copyWith => _$FailureNoteAttachmentStatusCopyWithImpl<FailureNoteAttachmentStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FailureNoteAttachmentStatus&&(identical(other.exception, exception) || other.exception == exception));
}


@override
int get hashCode => Object.hash(runtimeType,exception);

@override
String toString() {
  return 'NoteAttachmentUploadStatus.failure(exception: $exception)';
}


}

/// @nodoc
abstract mixin class $FailureNoteAttachmentStatusCopyWith<$Res> implements $NoteAttachmentUploadStatusCopyWith<$Res> {
  factory $FailureNoteAttachmentStatusCopyWith(FailureNoteAttachmentStatus value, $Res Function(FailureNoteAttachmentStatus) _then) = _$FailureNoteAttachmentStatusCopyWithImpl;
@useResult
$Res call({
 AppException exception
});




}
/// @nodoc
class _$FailureNoteAttachmentStatusCopyWithImpl<$Res>
    implements $FailureNoteAttachmentStatusCopyWith<$Res> {
  _$FailureNoteAttachmentStatusCopyWithImpl(this._self, this._then);

  final FailureNoteAttachmentStatus _self;
  final $Res Function(FailureNoteAttachmentStatus) _then;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? exception = null,}) {
  return _then(FailureNoteAttachmentStatus(
null == exception ? _self.exception : exception // ignore: cast_nullable_to_non_nullable
as AppException,
  ));
}


}

/// @nodoc


class RejectedNoteAttachmentStatus implements NoteAttachmentUploadStatus {
  const RejectedNoteAttachmentStatus(this.issue);
  

 final  NoteIssue issue;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RejectedNoteAttachmentStatusCopyWith<RejectedNoteAttachmentStatus> get copyWith => _$RejectedNoteAttachmentStatusCopyWithImpl<RejectedNoteAttachmentStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RejectedNoteAttachmentStatus&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode => Object.hash(runtimeType,issue);

@override
String toString() {
  return 'NoteAttachmentUploadStatus.rejected(issue: $issue)';
}


}

/// @nodoc
abstract mixin class $RejectedNoteAttachmentStatusCopyWith<$Res> implements $NoteAttachmentUploadStatusCopyWith<$Res> {
  factory $RejectedNoteAttachmentStatusCopyWith(RejectedNoteAttachmentStatus value, $Res Function(RejectedNoteAttachmentStatus) _then) = _$RejectedNoteAttachmentStatusCopyWithImpl;
@useResult
$Res call({
 NoteIssue issue
});




}
/// @nodoc
class _$RejectedNoteAttachmentStatusCopyWithImpl<$Res>
    implements $RejectedNoteAttachmentStatusCopyWith<$Res> {
  _$RejectedNoteAttachmentStatusCopyWithImpl(this._self, this._then);

  final RejectedNoteAttachmentStatus _self;
  final $Res Function(RejectedNoteAttachmentStatus) _then;

/// Create a copy of NoteAttachmentUploadStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,}) {
  return _then(RejectedNoteAttachmentStatus(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as NoteIssue,
  ));
}


}

/// @nodoc
mixin _$NoteAttachmentUpload {

 String get id; PickedAttachment get file; NoteAttachmentUploadStatus get status;
/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteAttachmentUploadCopyWith<NoteAttachmentUpload> get copyWith => _$NoteAttachmentUploadCopyWithImpl<NoteAttachmentUpload>(this as NoteAttachmentUpload, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteAttachmentUpload&&(identical(other.id, id) || other.id == id)&&(identical(other.file, file) || other.file == file)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,file,status);

@override
String toString() {
  return 'NoteAttachmentUpload(id: $id, file: $file, status: $status)';
}


}

/// @nodoc
abstract mixin class $NoteAttachmentUploadCopyWith<$Res>  {
  factory $NoteAttachmentUploadCopyWith(NoteAttachmentUpload value, $Res Function(NoteAttachmentUpload) _then) = _$NoteAttachmentUploadCopyWithImpl;
@useResult
$Res call({
 String id, PickedAttachment file, NoteAttachmentUploadStatus status
});


$PickedAttachmentCopyWith<$Res> get file;$NoteAttachmentUploadStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$NoteAttachmentUploadCopyWithImpl<$Res>
    implements $NoteAttachmentUploadCopyWith<$Res> {
  _$NoteAttachmentUploadCopyWithImpl(this._self, this._then);

  final NoteAttachmentUpload _self;
  final $Res Function(NoteAttachmentUpload) _then;

/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? file = null,Object? status = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,file: null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as PickedAttachment,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoteAttachmentUploadStatus,
  ));
}
/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PickedAttachmentCopyWith<$Res> get file {
  
  return $PickedAttachmentCopyWith<$Res>(_self.file, (value) {
    return _then(_self.copyWith(file: value));
  });
}/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteAttachmentUploadStatusCopyWith<$Res> get status {
  
  return $NoteAttachmentUploadStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoteAttachmentUpload].
extension NoteAttachmentUploadPatterns on NoteAttachmentUpload {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteAttachmentUpload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteAttachmentUpload() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteAttachmentUpload value)  $default,){
final _that = this;
switch (_that) {
case _NoteAttachmentUpload():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteAttachmentUpload value)?  $default,){
final _that = this;
switch (_that) {
case _NoteAttachmentUpload() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PickedAttachment file,  NoteAttachmentUploadStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteAttachmentUpload() when $default != null:
return $default(_that.id,_that.file,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PickedAttachment file,  NoteAttachmentUploadStatus status)  $default,) {final _that = this;
switch (_that) {
case _NoteAttachmentUpload():
return $default(_that.id,_that.file,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PickedAttachment file,  NoteAttachmentUploadStatus status)?  $default,) {final _that = this;
switch (_that) {
case _NoteAttachmentUpload() when $default != null:
return $default(_that.id,_that.file,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _NoteAttachmentUpload implements NoteAttachmentUpload {
  const _NoteAttachmentUpload({required this.id, required this.file, required this.status});
  

@override final  String id;
@override final  PickedAttachment file;
@override final  NoteAttachmentUploadStatus status;

/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteAttachmentUploadCopyWith<_NoteAttachmentUpload> get copyWith => __$NoteAttachmentUploadCopyWithImpl<_NoteAttachmentUpload>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteAttachmentUpload&&(identical(other.id, id) || other.id == id)&&(identical(other.file, file) || other.file == file)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,file,status);

@override
String toString() {
  return 'NoteAttachmentUpload(id: $id, file: $file, status: $status)';
}


}

/// @nodoc
abstract mixin class _$NoteAttachmentUploadCopyWith<$Res> implements $NoteAttachmentUploadCopyWith<$Res> {
  factory _$NoteAttachmentUploadCopyWith(_NoteAttachmentUpload value, $Res Function(_NoteAttachmentUpload) _then) = __$NoteAttachmentUploadCopyWithImpl;
@override @useResult
$Res call({
 String id, PickedAttachment file, NoteAttachmentUploadStatus status
});


@override $PickedAttachmentCopyWith<$Res> get file;@override $NoteAttachmentUploadStatusCopyWith<$Res> get status;

}
/// @nodoc
class __$NoteAttachmentUploadCopyWithImpl<$Res>
    implements _$NoteAttachmentUploadCopyWith<$Res> {
  __$NoteAttachmentUploadCopyWithImpl(this._self, this._then);

  final _NoteAttachmentUpload _self;
  final $Res Function(_NoteAttachmentUpload) _then;

/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? file = null,Object? status = null,}) {
  return _then(_NoteAttachmentUpload(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,file: null == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as PickedAttachment,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoteAttachmentUploadStatus,
  ));
}

/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PickedAttachmentCopyWith<$Res> get file {
  
  return $PickedAttachmentCopyWith<$Res>(_self.file, (value) {
    return _then(_self.copyWith(file: value));
  });
}/// Create a copy of NoteAttachmentUpload
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteAttachmentUploadStatusCopyWith<$Res> get status {
  
  return $NoteAttachmentUploadStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

/// @nodoc
mixin _$NoteAttachmentsState {

// The kinds the add menu offers; set once by the picker in use.
 Set<NoteAttachmentKind> get kinds; List<NoteAttachmentUpload> get uploads;// Picks so far, so every upload gets its own id even after a removal.
 int get pickCount;// The picker itself failed; cleared when the next pick starts.
 AppException? get pickException;
/// Create a copy of NoteAttachmentsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteAttachmentsStateCopyWith<NoteAttachmentsState> get copyWith => _$NoteAttachmentsStateCopyWithImpl<NoteAttachmentsState>(this as NoteAttachmentsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteAttachmentsState&&const DeepCollectionEquality().equals(other.kinds, kinds)&&const DeepCollectionEquality().equals(other.uploads, uploads)&&(identical(other.pickCount, pickCount) || other.pickCount == pickCount)&&(identical(other.pickException, pickException) || other.pickException == pickException));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(kinds),const DeepCollectionEquality().hash(uploads),pickCount,pickException);

@override
String toString() {
  return 'NoteAttachmentsState(kinds: $kinds, uploads: $uploads, pickCount: $pickCount, pickException: $pickException)';
}


}

/// @nodoc
abstract mixin class $NoteAttachmentsStateCopyWith<$Res>  {
  factory $NoteAttachmentsStateCopyWith(NoteAttachmentsState value, $Res Function(NoteAttachmentsState) _then) = _$NoteAttachmentsStateCopyWithImpl;
@useResult
$Res call({
 Set<NoteAttachmentKind> kinds, List<NoteAttachmentUpload> uploads, int pickCount, AppException? pickException
});




}
/// @nodoc
class _$NoteAttachmentsStateCopyWithImpl<$Res>
    implements $NoteAttachmentsStateCopyWith<$Res> {
  _$NoteAttachmentsStateCopyWithImpl(this._self, this._then);

  final NoteAttachmentsState _self;
  final $Res Function(NoteAttachmentsState) _then;

/// Create a copy of NoteAttachmentsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kinds = null,Object? uploads = null,Object? pickCount = null,Object? pickException = freezed,}) {
  return _then(_self.copyWith(
kinds: null == kinds ? _self.kinds : kinds // ignore: cast_nullable_to_non_nullable
as Set<NoteAttachmentKind>,uploads: null == uploads ? _self.uploads : uploads // ignore: cast_nullable_to_non_nullable
as List<NoteAttachmentUpload>,pickCount: null == pickCount ? _self.pickCount : pickCount // ignore: cast_nullable_to_non_nullable
as int,pickException: freezed == pickException ? _self.pickException : pickException // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteAttachmentsState].
extension NoteAttachmentsStatePatterns on NoteAttachmentsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteAttachmentsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteAttachmentsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteAttachmentsState value)  $default,){
final _that = this;
switch (_that) {
case _NoteAttachmentsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteAttachmentsState value)?  $default,){
final _that = this;
switch (_that) {
case _NoteAttachmentsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<NoteAttachmentKind> kinds,  List<NoteAttachmentUpload> uploads,  int pickCount,  AppException? pickException)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteAttachmentsState() when $default != null:
return $default(_that.kinds,_that.uploads,_that.pickCount,_that.pickException);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<NoteAttachmentKind> kinds,  List<NoteAttachmentUpload> uploads,  int pickCount,  AppException? pickException)  $default,) {final _that = this;
switch (_that) {
case _NoteAttachmentsState():
return $default(_that.kinds,_that.uploads,_that.pickCount,_that.pickException);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<NoteAttachmentKind> kinds,  List<NoteAttachmentUpload> uploads,  int pickCount,  AppException? pickException)?  $default,) {final _that = this;
switch (_that) {
case _NoteAttachmentsState() when $default != null:
return $default(_that.kinds,_that.uploads,_that.pickCount,_that.pickException);case _:
  return null;

}
}

}

/// @nodoc


class _NoteAttachmentsState extends NoteAttachmentsState {
  const _NoteAttachmentsState({this.kinds = const <NoteAttachmentKind>{}, this.uploads = const <NoteAttachmentUpload>[], this.pickCount = 0, this.pickException}): super._();
  

// The kinds the add menu offers; set once by the picker in use.
@override@JsonKey() final  Set<NoteAttachmentKind> kinds;
@override@JsonKey() final  List<NoteAttachmentUpload> uploads;
// Picks so far, so every upload gets its own id even after a removal.
@override@JsonKey() final  int pickCount;
// The picker itself failed; cleared when the next pick starts.
@override final  AppException? pickException;

/// Create a copy of NoteAttachmentsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteAttachmentsStateCopyWith<_NoteAttachmentsState> get copyWith => __$NoteAttachmentsStateCopyWithImpl<_NoteAttachmentsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteAttachmentsState&&const DeepCollectionEquality().equals(other.kinds, kinds)&&const DeepCollectionEquality().equals(other.uploads, uploads)&&(identical(other.pickCount, pickCount) || other.pickCount == pickCount)&&(identical(other.pickException, pickException) || other.pickException == pickException));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(kinds),const DeepCollectionEquality().hash(uploads),pickCount,pickException);

@override
String toString() {
  return 'NoteAttachmentsState(kinds: $kinds, uploads: $uploads, pickCount: $pickCount, pickException: $pickException)';
}


}

/// @nodoc
abstract mixin class _$NoteAttachmentsStateCopyWith<$Res> implements $NoteAttachmentsStateCopyWith<$Res> {
  factory _$NoteAttachmentsStateCopyWith(_NoteAttachmentsState value, $Res Function(_NoteAttachmentsState) _then) = __$NoteAttachmentsStateCopyWithImpl;
@override @useResult
$Res call({
 Set<NoteAttachmentKind> kinds, List<NoteAttachmentUpload> uploads, int pickCount, AppException? pickException
});




}
/// @nodoc
class __$NoteAttachmentsStateCopyWithImpl<$Res>
    implements _$NoteAttachmentsStateCopyWith<$Res> {
  __$NoteAttachmentsStateCopyWithImpl(this._self, this._then);

  final _NoteAttachmentsState _self;
  final $Res Function(_NoteAttachmentsState) _then;

/// Create a copy of NoteAttachmentsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kinds = null,Object? uploads = null,Object? pickCount = null,Object? pickException = freezed,}) {
  return _then(_NoteAttachmentsState(
kinds: null == kinds ? _self.kinds : kinds // ignore: cast_nullable_to_non_nullable
as Set<NoteAttachmentKind>,uploads: null == uploads ? _self.uploads : uploads // ignore: cast_nullable_to_non_nullable
as List<NoteAttachmentUpload>,pickCount: null == pickCount ? _self.pickCount : pickCount // ignore: cast_nullable_to_non_nullable
as int,pickException: freezed == pickException ? _self.pickException : pickException // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}


}

// dart format on
