// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_row_ui_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteRowUiModel {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteRowUiModel);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteRowUiModel()';
}


}

/// @nodoc
class $NoteRowUiModelCopyWith<$Res>  {
$NoteRowUiModelCopyWith(NoteRowUiModel _, $Res Function(NoteRowUiModel) __);
}


/// Adds pattern-matching-related methods to [NoteRowUiModel].
extension NoteRowUiModelPatterns on NoteRowUiModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TaskNoteRowUiModel value)?  task,TResult Function( EventNoteRowUiModel value)?  event,TResult Function( MemoryNoteRowUiModel value)?  memory,TResult Function( ChecklistNoteRowUiModel value)?  checklist,TResult Function( LinkNoteRowUiModel value)?  link,TResult Function( UnknownNoteRowUiModel value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TaskNoteRowUiModel() when task != null:
return task(_that);case EventNoteRowUiModel() when event != null:
return event(_that);case MemoryNoteRowUiModel() when memory != null:
return memory(_that);case ChecklistNoteRowUiModel() when checklist != null:
return checklist(_that);case LinkNoteRowUiModel() when link != null:
return link(_that);case UnknownNoteRowUiModel() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TaskNoteRowUiModel value)  task,required TResult Function( EventNoteRowUiModel value)  event,required TResult Function( MemoryNoteRowUiModel value)  memory,required TResult Function( ChecklistNoteRowUiModel value)  checklist,required TResult Function( LinkNoteRowUiModel value)  link,required TResult Function( UnknownNoteRowUiModel value)  unknown,}){
final _that = this;
switch (_that) {
case TaskNoteRowUiModel():
return task(_that);case EventNoteRowUiModel():
return event(_that);case MemoryNoteRowUiModel():
return memory(_that);case ChecklistNoteRowUiModel():
return checklist(_that);case LinkNoteRowUiModel():
return link(_that);case UnknownNoteRowUiModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TaskNoteRowUiModel value)?  task,TResult? Function( EventNoteRowUiModel value)?  event,TResult? Function( MemoryNoteRowUiModel value)?  memory,TResult? Function( ChecklistNoteRowUiModel value)?  checklist,TResult? Function( LinkNoteRowUiModel value)?  link,TResult? Function( UnknownNoteRowUiModel value)?  unknown,}){
final _that = this;
switch (_that) {
case TaskNoteRowUiModel() when task != null:
return task(_that);case EventNoteRowUiModel() when event != null:
return event(_that);case MemoryNoteRowUiModel() when memory != null:
return memory(_that);case ChecklistNoteRowUiModel() when checklist != null:
return checklist(_that);case LinkNoteRowUiModel() when link != null:
return link(_that);case UnknownNoteRowUiModel() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool isDone,  bool isOverdue,  DateTime? dueDate)?  task,TResult Function( DateTime startsAt,  DateTime endsAt,  String? location)?  event,TResult Function( int count,  bool hasVideo)?  memory,TResult Function( int done,  int total)?  checklist,TResult Function( String host)?  link,TResult Function()?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TaskNoteRowUiModel() when task != null:
return task(_that.isDone,_that.isOverdue,_that.dueDate);case EventNoteRowUiModel() when event != null:
return event(_that.startsAt,_that.endsAt,_that.location);case MemoryNoteRowUiModel() when memory != null:
return memory(_that.count,_that.hasVideo);case ChecklistNoteRowUiModel() when checklist != null:
return checklist(_that.done,_that.total);case LinkNoteRowUiModel() when link != null:
return link(_that.host);case UnknownNoteRowUiModel() when unknown != null:
return unknown();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool isDone,  bool isOverdue,  DateTime? dueDate)  task,required TResult Function( DateTime startsAt,  DateTime endsAt,  String? location)  event,required TResult Function( int count,  bool hasVideo)  memory,required TResult Function( int done,  int total)  checklist,required TResult Function( String host)  link,required TResult Function()  unknown,}) {final _that = this;
switch (_that) {
case TaskNoteRowUiModel():
return task(_that.isDone,_that.isOverdue,_that.dueDate);case EventNoteRowUiModel():
return event(_that.startsAt,_that.endsAt,_that.location);case MemoryNoteRowUiModel():
return memory(_that.count,_that.hasVideo);case ChecklistNoteRowUiModel():
return checklist(_that.done,_that.total);case LinkNoteRowUiModel():
return link(_that.host);case UnknownNoteRowUiModel():
return unknown();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool isDone,  bool isOverdue,  DateTime? dueDate)?  task,TResult? Function( DateTime startsAt,  DateTime endsAt,  String? location)?  event,TResult? Function( int count,  bool hasVideo)?  memory,TResult? Function( int done,  int total)?  checklist,TResult? Function( String host)?  link,TResult? Function()?  unknown,}) {final _that = this;
switch (_that) {
case TaskNoteRowUiModel() when task != null:
return task(_that.isDone,_that.isOverdue,_that.dueDate);case EventNoteRowUiModel() when event != null:
return event(_that.startsAt,_that.endsAt,_that.location);case MemoryNoteRowUiModel() when memory != null:
return memory(_that.count,_that.hasVideo);case ChecklistNoteRowUiModel() when checklist != null:
return checklist(_that.done,_that.total);case LinkNoteRowUiModel() when link != null:
return link(_that.host);case UnknownNoteRowUiModel() when unknown != null:
return unknown();case _:
  return null;

}
}

}

/// @nodoc


class TaskNoteRowUiModel implements NoteRowUiModel {
  const TaskNoteRowUiModel({required this.isDone, required this.isOverdue, this.dueDate});
  

 final  bool isDone;
 final  bool isOverdue;
 final  DateTime? dueDate;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskNoteRowUiModelCopyWith<TaskNoteRowUiModel> get copyWith => _$TaskNoteRowUiModelCopyWithImpl<TaskNoteRowUiModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskNoteRowUiModel&&(identical(other.isDone, isDone) || other.isDone == isDone)&&(identical(other.isOverdue, isOverdue) || other.isOverdue == isOverdue)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate));
}


@override
int get hashCode => Object.hash(runtimeType,isDone,isOverdue,dueDate);

@override
String toString() {
  return 'NoteRowUiModel.task(isDone: $isDone, isOverdue: $isOverdue, dueDate: $dueDate)';
}


}

/// @nodoc
abstract mixin class $TaskNoteRowUiModelCopyWith<$Res> implements $NoteRowUiModelCopyWith<$Res> {
  factory $TaskNoteRowUiModelCopyWith(TaskNoteRowUiModel value, $Res Function(TaskNoteRowUiModel) _then) = _$TaskNoteRowUiModelCopyWithImpl;
@useResult
$Res call({
 bool isDone, bool isOverdue, DateTime? dueDate
});




}
/// @nodoc
class _$TaskNoteRowUiModelCopyWithImpl<$Res>
    implements $TaskNoteRowUiModelCopyWith<$Res> {
  _$TaskNoteRowUiModelCopyWithImpl(this._self, this._then);

  final TaskNoteRowUiModel _self;
  final $Res Function(TaskNoteRowUiModel) _then;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isDone = null,Object? isOverdue = null,Object? dueDate = freezed,}) {
  return _then(TaskNoteRowUiModel(
isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,isOverdue: null == isOverdue ? _self.isOverdue : isOverdue // ignore: cast_nullable_to_non_nullable
as bool,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc


class EventNoteRowUiModel implements NoteRowUiModel {
  const EventNoteRowUiModel({required this.startsAt, required this.endsAt, this.location});
  

 final  DateTime startsAt;
 final  DateTime endsAt;
 final  String? location;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventNoteRowUiModelCopyWith<EventNoteRowUiModel> get copyWith => _$EventNoteRowUiModelCopyWithImpl<EventNoteRowUiModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventNoteRowUiModel&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.location, location) || other.location == location));
}


@override
int get hashCode => Object.hash(runtimeType,startsAt,endsAt,location);

@override
String toString() {
  return 'NoteRowUiModel.event(startsAt: $startsAt, endsAt: $endsAt, location: $location)';
}


}

/// @nodoc
abstract mixin class $EventNoteRowUiModelCopyWith<$Res> implements $NoteRowUiModelCopyWith<$Res> {
  factory $EventNoteRowUiModelCopyWith(EventNoteRowUiModel value, $Res Function(EventNoteRowUiModel) _then) = _$EventNoteRowUiModelCopyWithImpl;
@useResult
$Res call({
 DateTime startsAt, DateTime endsAt, String? location
});




}
/// @nodoc
class _$EventNoteRowUiModelCopyWithImpl<$Res>
    implements $EventNoteRowUiModelCopyWith<$Res> {
  _$EventNoteRowUiModelCopyWithImpl(this._self, this._then);

  final EventNoteRowUiModel _self;
  final $Res Function(EventNoteRowUiModel) _then;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? startsAt = null,Object? endsAt = null,Object? location = freezed,}) {
  return _then(EventNoteRowUiModel(
startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class MemoryNoteRowUiModel implements NoteRowUiModel {
  const MemoryNoteRowUiModel({required this.count, required this.hasVideo});
  

 final  int count;
 final  bool hasVideo;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryNoteRowUiModelCopyWith<MemoryNoteRowUiModel> get copyWith => _$MemoryNoteRowUiModelCopyWithImpl<MemoryNoteRowUiModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryNoteRowUiModel&&(identical(other.count, count) || other.count == count)&&(identical(other.hasVideo, hasVideo) || other.hasVideo == hasVideo));
}


@override
int get hashCode => Object.hash(runtimeType,count,hasVideo);

@override
String toString() {
  return 'NoteRowUiModel.memory(count: $count, hasVideo: $hasVideo)';
}


}

/// @nodoc
abstract mixin class $MemoryNoteRowUiModelCopyWith<$Res> implements $NoteRowUiModelCopyWith<$Res> {
  factory $MemoryNoteRowUiModelCopyWith(MemoryNoteRowUiModel value, $Res Function(MemoryNoteRowUiModel) _then) = _$MemoryNoteRowUiModelCopyWithImpl;
@useResult
$Res call({
 int count, bool hasVideo
});




}
/// @nodoc
class _$MemoryNoteRowUiModelCopyWithImpl<$Res>
    implements $MemoryNoteRowUiModelCopyWith<$Res> {
  _$MemoryNoteRowUiModelCopyWithImpl(this._self, this._then);

  final MemoryNoteRowUiModel _self;
  final $Res Function(MemoryNoteRowUiModel) _then;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,Object? hasVideo = null,}) {
  return _then(MemoryNoteRowUiModel(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,hasVideo: null == hasVideo ? _self.hasVideo : hasVideo // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class ChecklistNoteRowUiModel implements NoteRowUiModel {
  const ChecklistNoteRowUiModel({required this.done, required this.total});
  

 final  int done;
 final  int total;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChecklistNoteRowUiModelCopyWith<ChecklistNoteRowUiModel> get copyWith => _$ChecklistNoteRowUiModelCopyWithImpl<ChecklistNoteRowUiModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChecklistNoteRowUiModel&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode => Object.hash(runtimeType,done,total);

@override
String toString() {
  return 'NoteRowUiModel.checklist(done: $done, total: $total)';
}


}

/// @nodoc
abstract mixin class $ChecklistNoteRowUiModelCopyWith<$Res> implements $NoteRowUiModelCopyWith<$Res> {
  factory $ChecklistNoteRowUiModelCopyWith(ChecklistNoteRowUiModel value, $Res Function(ChecklistNoteRowUiModel) _then) = _$ChecklistNoteRowUiModelCopyWithImpl;
@useResult
$Res call({
 int done, int total
});




}
/// @nodoc
class _$ChecklistNoteRowUiModelCopyWithImpl<$Res>
    implements $ChecklistNoteRowUiModelCopyWith<$Res> {
  _$ChecklistNoteRowUiModelCopyWithImpl(this._self, this._then);

  final ChecklistNoteRowUiModel _self;
  final $Res Function(ChecklistNoteRowUiModel) _then;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = null,Object? total = null,}) {
  return _then(ChecklistNoteRowUiModel(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class LinkNoteRowUiModel implements NoteRowUiModel {
  const LinkNoteRowUiModel({required this.host});
  

 final  String host;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkNoteRowUiModelCopyWith<LinkNoteRowUiModel> get copyWith => _$LinkNoteRowUiModelCopyWithImpl<LinkNoteRowUiModel>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkNoteRowUiModel&&(identical(other.host, host) || other.host == host));
}


@override
int get hashCode => Object.hash(runtimeType,host);

@override
String toString() {
  return 'NoteRowUiModel.link(host: $host)';
}


}

/// @nodoc
abstract mixin class $LinkNoteRowUiModelCopyWith<$Res> implements $NoteRowUiModelCopyWith<$Res> {
  factory $LinkNoteRowUiModelCopyWith(LinkNoteRowUiModel value, $Res Function(LinkNoteRowUiModel) _then) = _$LinkNoteRowUiModelCopyWithImpl;
@useResult
$Res call({
 String host
});




}
/// @nodoc
class _$LinkNoteRowUiModelCopyWithImpl<$Res>
    implements $LinkNoteRowUiModelCopyWith<$Res> {
  _$LinkNoteRowUiModelCopyWithImpl(this._self, this._then);

  final LinkNoteRowUiModel _self;
  final $Res Function(LinkNoteRowUiModel) _then;

/// Create a copy of NoteRowUiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? host = null,}) {
  return _then(LinkNoteRowUiModel(
host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class UnknownNoteRowUiModel implements NoteRowUiModel {
  const UnknownNoteRowUiModel();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownNoteRowUiModel);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NoteRowUiModel.unknown()';
}


}

/// @nodoc
class $UnknownNoteRowUiModelCopyWith<$Res> implements $NoteRowUiModelCopyWith<$Res> {
$UnknownNoteRowUiModelCopyWith(UnknownNoteRowUiModel _, $Res Function(UnknownNoteRowUiModel) __);
}
/// @nodoc
class _$UnknownNoteRowUiModelCopyWithImpl<$Res>
    implements $UnknownNoteRowUiModelCopyWith<$Res> {
  _$UnknownNoteRowUiModelCopyWithImpl(this._self, this._then);

  final UnknownNoteRowUiModel _self;
  final $Res Function(UnknownNoteRowUiModel) _then;




}

// dart format on
