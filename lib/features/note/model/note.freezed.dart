// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
Note _$NoteFromJson(
  Map<String, dynamic> json
) {
        switch (json['kind']) {
                  case 'task':
          return TaskNote.fromJson(
            json
          );
                case 'event':
          return EventNote.fromJson(
            json
          );
                case 'memory':
          return MemoryNote.fromJson(
            json
          );
                case 'checklist':
          return ChecklistNote.fromJson(
            json
          );
                case 'link':
          return LinkNote.fromJson(
            json
          );
        
          default:
            return UnknownNote.fromJson(
  json
);
        }
      
}

/// @nodoc
mixin _$Note {

 String get id; String get title; DateTime get createdAt; String get text;
/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteCopyWith<Note> get copyWith => _$NoteCopyWithImpl<Note>(this as Note, _$identity);

  /// Serializes this Note to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Note&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,text);

@override
String toString() {
  return 'Note(id: $id, title: $title, createdAt: $createdAt, text: $text)';
}


}

/// @nodoc
abstract mixin class $NoteCopyWith<$Res>  {
  factory $NoteCopyWith(Note value, $Res Function(Note) _then) = _$NoteCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime createdAt, String text
});




}
/// @nodoc
class _$NoteCopyWithImpl<$Res>
    implements $NoteCopyWith<$Res> {
  _$NoteCopyWithImpl(this._self, this._then);

  final Note _self;
  final $Res Function(Note) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? text = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Note].
extension NotePatterns on Note {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TaskNote value)?  task,TResult Function( EventNote value)?  event,TResult Function( MemoryNote value)?  memory,TResult Function( ChecklistNote value)?  checklist,TResult Function( LinkNote value)?  link,TResult Function( UnknownNote value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TaskNote() when task != null:
return task(_that);case EventNote() when event != null:
return event(_that);case MemoryNote() when memory != null:
return memory(_that);case ChecklistNote() when checklist != null:
return checklist(_that);case LinkNote() when link != null:
return link(_that);case UnknownNote() when unknown != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TaskNote value)  task,required TResult Function( EventNote value)  event,required TResult Function( MemoryNote value)  memory,required TResult Function( ChecklistNote value)  checklist,required TResult Function( LinkNote value)  link,required TResult Function( UnknownNote value)  unknown,}){
final _that = this;
switch (_that) {
case TaskNote():
return task(_that);case EventNote():
return event(_that);case MemoryNote():
return memory(_that);case ChecklistNote():
return checklist(_that);case LinkNote():
return link(_that);case UnknownNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TaskNote value)?  task,TResult? Function( EventNote value)?  event,TResult? Function( MemoryNote value)?  memory,TResult? Function( ChecklistNote value)?  checklist,TResult? Function( LinkNote value)?  link,TResult? Function( UnknownNote value)?  unknown,}){
final _that = this;
switch (_that) {
case TaskNote() when task != null:
return task(_that);case EventNote() when event != null:
return event(_that);case MemoryNote() when memory != null:
return memory(_that);case ChecklistNote() when checklist != null:
return checklist(_that);case LinkNote() when link != null:
return link(_that);case UnknownNote() when unknown != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String title,  DateTime createdAt,  String text,  bool isDone,  DateTime? dueDate)?  task,TResult Function( String id,  String title,  DateTime createdAt,  DateTime startsAt,  DateTime endsAt,  String text,  String? location)?  event,TResult Function( String id,  String title,  DateTime createdAt,  DateTime happenedOn,  String text,  List<NoteAttachment> attachments)?  memory,TResult Function( String id,  String title,  DateTime createdAt,  String text,  List<ChecklistItem> items)?  checklist,TResult Function( String id,  String title,  DateTime createdAt,  String url,  String text,  LinkPreview? preview)?  link,TResult Function( String id,  String title,  DateTime createdAt,  String text)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TaskNote() when task != null:
return task(_that.id,_that.title,_that.createdAt,_that.text,_that.isDone,_that.dueDate);case EventNote() when event != null:
return event(_that.id,_that.title,_that.createdAt,_that.startsAt,_that.endsAt,_that.text,_that.location);case MemoryNote() when memory != null:
return memory(_that.id,_that.title,_that.createdAt,_that.happenedOn,_that.text,_that.attachments);case ChecklistNote() when checklist != null:
return checklist(_that.id,_that.title,_that.createdAt,_that.text,_that.items);case LinkNote() when link != null:
return link(_that.id,_that.title,_that.createdAt,_that.url,_that.text,_that.preview);case UnknownNote() when unknown != null:
return unknown(_that.id,_that.title,_that.createdAt,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String title,  DateTime createdAt,  String text,  bool isDone,  DateTime? dueDate)  task,required TResult Function( String id,  String title,  DateTime createdAt,  DateTime startsAt,  DateTime endsAt,  String text,  String? location)  event,required TResult Function( String id,  String title,  DateTime createdAt,  DateTime happenedOn,  String text,  List<NoteAttachment> attachments)  memory,required TResult Function( String id,  String title,  DateTime createdAt,  String text,  List<ChecklistItem> items)  checklist,required TResult Function( String id,  String title,  DateTime createdAt,  String url,  String text,  LinkPreview? preview)  link,required TResult Function( String id,  String title,  DateTime createdAt,  String text)  unknown,}) {final _that = this;
switch (_that) {
case TaskNote():
return task(_that.id,_that.title,_that.createdAt,_that.text,_that.isDone,_that.dueDate);case EventNote():
return event(_that.id,_that.title,_that.createdAt,_that.startsAt,_that.endsAt,_that.text,_that.location);case MemoryNote():
return memory(_that.id,_that.title,_that.createdAt,_that.happenedOn,_that.text,_that.attachments);case ChecklistNote():
return checklist(_that.id,_that.title,_that.createdAt,_that.text,_that.items);case LinkNote():
return link(_that.id,_that.title,_that.createdAt,_that.url,_that.text,_that.preview);case UnknownNote():
return unknown(_that.id,_that.title,_that.createdAt,_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String title,  DateTime createdAt,  String text,  bool isDone,  DateTime? dueDate)?  task,TResult? Function( String id,  String title,  DateTime createdAt,  DateTime startsAt,  DateTime endsAt,  String text,  String? location)?  event,TResult? Function( String id,  String title,  DateTime createdAt,  DateTime happenedOn,  String text,  List<NoteAttachment> attachments)?  memory,TResult? Function( String id,  String title,  DateTime createdAt,  String text,  List<ChecklistItem> items)?  checklist,TResult? Function( String id,  String title,  DateTime createdAt,  String url,  String text,  LinkPreview? preview)?  link,TResult? Function( String id,  String title,  DateTime createdAt,  String text)?  unknown,}) {final _that = this;
switch (_that) {
case TaskNote() when task != null:
return task(_that.id,_that.title,_that.createdAt,_that.text,_that.isDone,_that.dueDate);case EventNote() when event != null:
return event(_that.id,_that.title,_that.createdAt,_that.startsAt,_that.endsAt,_that.text,_that.location);case MemoryNote() when memory != null:
return memory(_that.id,_that.title,_that.createdAt,_that.happenedOn,_that.text,_that.attachments);case ChecklistNote() when checklist != null:
return checklist(_that.id,_that.title,_that.createdAt,_that.text,_that.items);case LinkNote() when link != null:
return link(_that.id,_that.title,_that.createdAt,_that.url,_that.text,_that.preview);case UnknownNote() when unknown != null:
return unknown(_that.id,_that.title,_that.createdAt,_that.text);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class TaskNote extends Note {
  const TaskNote({required this.id, required this.title, required this.createdAt, this.text = '', this.isDone = false, this.dueDate, final  String? $type}): $type = $type ?? 'task',super._();
  factory TaskNote.fromJson(Map<String, dynamic> json) => _$TaskNoteFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
@override@JsonKey() final  String text;
@JsonKey() final  bool isDone;
 final  DateTime? dueDate;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskNoteCopyWith<TaskNote> get copyWith => _$TaskNoteCopyWithImpl<TaskNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.isDone, isDone) || other.isDone == isDone)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,text,isDone,dueDate);

@override
String toString() {
  return 'Note.task(id: $id, title: $title, createdAt: $createdAt, text: $text, isDone: $isDone, dueDate: $dueDate)';
}


}

/// @nodoc
abstract mixin class $TaskNoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory $TaskNoteCopyWith(TaskNote value, $Res Function(TaskNote) _then) = _$TaskNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, String text, bool isDone, DateTime? dueDate
});




}
/// @nodoc
class _$TaskNoteCopyWithImpl<$Res>
    implements $TaskNoteCopyWith<$Res> {
  _$TaskNoteCopyWithImpl(this._self, this._then);

  final TaskNote _self;
  final $Res Function(TaskNote) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? text = null,Object? isDone = null,Object? dueDate = freezed,}) {
  return _then(TaskNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class EventNote extends Note {
  const EventNote({required this.id, required this.title, required this.createdAt, required this.startsAt, required this.endsAt, this.text = '', this.location, final  String? $type}): $type = $type ?? 'event',super._();
  factory EventNote.fromJson(Map<String, dynamic> json) => _$EventNoteFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
 final  DateTime startsAt;
 final  DateTime endsAt;
@override@JsonKey() final  String text;
 final  String? location;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventNoteCopyWith<EventNote> get copyWith => _$EventNoteCopyWithImpl<EventNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.location, location) || other.location == location));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,startsAt,endsAt,text,location);

@override
String toString() {
  return 'Note.event(id: $id, title: $title, createdAt: $createdAt, startsAt: $startsAt, endsAt: $endsAt, text: $text, location: $location)';
}


}

/// @nodoc
abstract mixin class $EventNoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory $EventNoteCopyWith(EventNote value, $Res Function(EventNote) _then) = _$EventNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, DateTime startsAt, DateTime endsAt, String text, String? location
});




}
/// @nodoc
class _$EventNoteCopyWithImpl<$Res>
    implements $EventNoteCopyWith<$Res> {
  _$EventNoteCopyWithImpl(this._self, this._then);

  final EventNote _self;
  final $Res Function(EventNote) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? startsAt = null,Object? endsAt = null,Object? text = null,Object? location = freezed,}) {
  return _then(EventNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class MemoryNote extends Note {
  const MemoryNote({required this.id, required this.title, required this.createdAt, required this.happenedOn, this.text = '', this.attachments = const <NoteAttachment>[], final  String? $type}): $type = $type ?? 'memory',super._();
  factory MemoryNote.fromJson(Map<String, dynamic> json) => _$MemoryNoteFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
 final  DateTime happenedOn;
@override@JsonKey() final  String text;
@JsonKey() final  List<NoteAttachment> attachments;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryNoteCopyWith<MemoryNote> get copyWith => _$MemoryNoteCopyWithImpl<MemoryNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemoryNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.happenedOn, happenedOn) || other.happenedOn == happenedOn)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.attachments, attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,happenedOn,text,const DeepCollectionEquality().hash(attachments));

@override
String toString() {
  return 'Note.memory(id: $id, title: $title, createdAt: $createdAt, happenedOn: $happenedOn, text: $text, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class $MemoryNoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory $MemoryNoteCopyWith(MemoryNote value, $Res Function(MemoryNote) _then) = _$MemoryNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, DateTime happenedOn, String text, List<NoteAttachment> attachments
});




}
/// @nodoc
class _$MemoryNoteCopyWithImpl<$Res>
    implements $MemoryNoteCopyWith<$Res> {
  _$MemoryNoteCopyWithImpl(this._self, this._then);

  final MemoryNote _self;
  final $Res Function(MemoryNote) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? happenedOn = null,Object? text = null,Object? attachments = null,}) {
  return _then(MemoryNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,happenedOn: null == happenedOn ? _self.happenedOn : happenedOn // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<NoteAttachment>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ChecklistNote extends Note {
  const ChecklistNote({required this.id, required this.title, required this.createdAt, this.text = '', this.items = const <ChecklistItem>[], final  String? $type}): $type = $type ?? 'checklist',super._();
  factory ChecklistNote.fromJson(Map<String, dynamic> json) => _$ChecklistNoteFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
@override@JsonKey() final  String text;
@JsonKey() final  List<ChecklistItem> items;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChecklistNoteCopyWith<ChecklistNote> get copyWith => _$ChecklistNoteCopyWithImpl<ChecklistNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChecklistNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChecklistNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,text,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'Note.checklist(id: $id, title: $title, createdAt: $createdAt, text: $text, items: $items)';
}


}

/// @nodoc
abstract mixin class $ChecklistNoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory $ChecklistNoteCopyWith(ChecklistNote value, $Res Function(ChecklistNote) _then) = _$ChecklistNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, String text, List<ChecklistItem> items
});




}
/// @nodoc
class _$ChecklistNoteCopyWithImpl<$Res>
    implements $ChecklistNoteCopyWith<$Res> {
  _$ChecklistNoteCopyWithImpl(this._self, this._then);

  final ChecklistNote _self;
  final $Res Function(ChecklistNote) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? text = null,Object? items = null,}) {
  return _then(ChecklistNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ChecklistItem>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class LinkNote extends Note {
  const LinkNote({required this.id, required this.title, required this.createdAt, required this.url, this.text = '', this.preview, final  String? $type}): $type = $type ?? 'link',super._();
  factory LinkNote.fromJson(Map<String, dynamic> json) => _$LinkNoteFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
 final  String url;
@override@JsonKey() final  String text;
 final  LinkPreview? preview;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkNoteCopyWith<LinkNote> get copyWith => _$LinkNoteCopyWithImpl<LinkNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.url, url) || other.url == url)&&(identical(other.text, text) || other.text == text)&&(identical(other.preview, preview) || other.preview == preview));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,url,text,preview);

@override
String toString() {
  return 'Note.link(id: $id, title: $title, createdAt: $createdAt, url: $url, text: $text, preview: $preview)';
}


}

/// @nodoc
abstract mixin class $LinkNoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory $LinkNoteCopyWith(LinkNote value, $Res Function(LinkNote) _then) = _$LinkNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, String url, String text, LinkPreview? preview
});


$LinkPreviewCopyWith<$Res>? get preview;

}
/// @nodoc
class _$LinkNoteCopyWithImpl<$Res>
    implements $LinkNoteCopyWith<$Res> {
  _$LinkNoteCopyWithImpl(this._self, this._then);

  final LinkNote _self;
  final $Res Function(LinkNote) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? url = null,Object? text = null,Object? preview = freezed,}) {
  return _then(LinkNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as LinkPreview?,
  ));
}

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LinkPreviewCopyWith<$Res>? get preview {
    if (_self.preview == null) {
    return null;
  }

  return $LinkPreviewCopyWith<$Res>(_self.preview!, (value) {
    return _then(_self.copyWith(preview: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class UnknownNote extends Note {
  const UnknownNote({required this.id, required this.title, required this.createdAt, this.text = '', final  String? $type}): $type = $type ?? 'unknown',super._();
  factory UnknownNote.fromJson(Map<String, dynamic> json) => _$UnknownNoteFromJson(json);

@override final  String id;
@override final  String title;
@override final  DateTime createdAt;
@override@JsonKey() final  String text;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownNoteCopyWith<UnknownNote> get copyWith => _$UnknownNoteCopyWithImpl<UnknownNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnknownNoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownNote&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,createdAt,text);

@override
String toString() {
  return 'Note.unknown(id: $id, title: $title, createdAt: $createdAt, text: $text)';
}


}

/// @nodoc
abstract mixin class $UnknownNoteCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory $UnknownNoteCopyWith(UnknownNote value, $Res Function(UnknownNote) _then) = _$UnknownNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DateTime createdAt, String text
});




}
/// @nodoc
class _$UnknownNoteCopyWithImpl<$Res>
    implements $UnknownNoteCopyWith<$Res> {
  _$UnknownNoteCopyWithImpl(this._self, this._then);

  final UnknownNote _self;
  final $Res Function(UnknownNote) _then;

/// Create a copy of Note
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? createdAt = null,Object? text = null,}) {
  return _then(UnknownNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
