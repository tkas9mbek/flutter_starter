// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteCreateRequest {

 String get title; String get text;
/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteCreateRequestCopyWith<NoteCreateRequest> get copyWith => _$NoteCreateRequestCopyWithImpl<NoteCreateRequest>(this as NoteCreateRequest, _$identity);

  /// Serializes this NoteCreateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteCreateRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,text);

@override
String toString() {
  return 'NoteCreateRequest(title: $title, text: $text)';
}


}

/// @nodoc
abstract mixin class $NoteCreateRequestCopyWith<$Res>  {
  factory $NoteCreateRequestCopyWith(NoteCreateRequest value, $Res Function(NoteCreateRequest) _then) = _$NoteCreateRequestCopyWithImpl;
@useResult
$Res call({
 String title, String text
});




}
/// @nodoc
class _$NoteCreateRequestCopyWithImpl<$Res>
    implements $NoteCreateRequestCopyWith<$Res> {
  _$NoteCreateRequestCopyWithImpl(this._self, this._then);

  final NoteCreateRequest _self;
  final $Res Function(NoteCreateRequest) _then;

/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? text = null,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteCreateRequest].
extension NoteCreateRequestPatterns on NoteCreateRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TaskNoteCreateRequest value)?  task,TResult Function( EventNoteCreateRequest value)?  event,TResult Function( MemoryNoteCreateRequest value)?  memory,TResult Function( ChecklistNoteCreateRequest value)?  checklist,TResult Function( LinkNoteCreateRequest value)?  link,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TaskNoteCreateRequest() when task != null:
return task(_that);case EventNoteCreateRequest() when event != null:
return event(_that);case MemoryNoteCreateRequest() when memory != null:
return memory(_that);case ChecklistNoteCreateRequest() when checklist != null:
return checklist(_that);case LinkNoteCreateRequest() when link != null:
return link(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TaskNoteCreateRequest value)  task,required TResult Function( EventNoteCreateRequest value)  event,required TResult Function( MemoryNoteCreateRequest value)  memory,required TResult Function( ChecklistNoteCreateRequest value)  checklist,required TResult Function( LinkNoteCreateRequest value)  link,}){
final _that = this;
switch (_that) {
case TaskNoteCreateRequest():
return task(_that);case EventNoteCreateRequest():
return event(_that);case MemoryNoteCreateRequest():
return memory(_that);case ChecklistNoteCreateRequest():
return checklist(_that);case LinkNoteCreateRequest():
return link(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TaskNoteCreateRequest value)?  task,TResult? Function( EventNoteCreateRequest value)?  event,TResult? Function( MemoryNoteCreateRequest value)?  memory,TResult? Function( ChecklistNoteCreateRequest value)?  checklist,TResult? Function( LinkNoteCreateRequest value)?  link,}){
final _that = this;
switch (_that) {
case TaskNoteCreateRequest() when task != null:
return task(_that);case EventNoteCreateRequest() when event != null:
return event(_that);case MemoryNoteCreateRequest() when memory != null:
return memory(_that);case ChecklistNoteCreateRequest() when checklist != null:
return checklist(_that);case LinkNoteCreateRequest() when link != null:
return link(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String title,  String text,  DateTime? dueDate)?  task,TResult Function( String title,  DateTime startsAt,  DateTime endsAt,  String text,  String? location)?  event,TResult Function( String title,  DateTime happenedOn,  String text,  List<String> attachmentIds)?  memory,TResult Function( String title,  List<String> items,  String text)?  checklist,TResult Function( String title,  String url,  String text)?  link,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TaskNoteCreateRequest() when task != null:
return task(_that.title,_that.text,_that.dueDate);case EventNoteCreateRequest() when event != null:
return event(_that.title,_that.startsAt,_that.endsAt,_that.text,_that.location);case MemoryNoteCreateRequest() when memory != null:
return memory(_that.title,_that.happenedOn,_that.text,_that.attachmentIds);case ChecklistNoteCreateRequest() when checklist != null:
return checklist(_that.title,_that.items,_that.text);case LinkNoteCreateRequest() when link != null:
return link(_that.title,_that.url,_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String title,  String text,  DateTime? dueDate)  task,required TResult Function( String title,  DateTime startsAt,  DateTime endsAt,  String text,  String? location)  event,required TResult Function( String title,  DateTime happenedOn,  String text,  List<String> attachmentIds)  memory,required TResult Function( String title,  List<String> items,  String text)  checklist,required TResult Function( String title,  String url,  String text)  link,}) {final _that = this;
switch (_that) {
case TaskNoteCreateRequest():
return task(_that.title,_that.text,_that.dueDate);case EventNoteCreateRequest():
return event(_that.title,_that.startsAt,_that.endsAt,_that.text,_that.location);case MemoryNoteCreateRequest():
return memory(_that.title,_that.happenedOn,_that.text,_that.attachmentIds);case ChecklistNoteCreateRequest():
return checklist(_that.title,_that.items,_that.text);case LinkNoteCreateRequest():
return link(_that.title,_that.url,_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String title,  String text,  DateTime? dueDate)?  task,TResult? Function( String title,  DateTime startsAt,  DateTime endsAt,  String text,  String? location)?  event,TResult? Function( String title,  DateTime happenedOn,  String text,  List<String> attachmentIds)?  memory,TResult? Function( String title,  List<String> items,  String text)?  checklist,TResult? Function( String title,  String url,  String text)?  link,}) {final _that = this;
switch (_that) {
case TaskNoteCreateRequest() when task != null:
return task(_that.title,_that.text,_that.dueDate);case EventNoteCreateRequest() when event != null:
return event(_that.title,_that.startsAt,_that.endsAt,_that.text,_that.location);case MemoryNoteCreateRequest() when memory != null:
return memory(_that.title,_that.happenedOn,_that.text,_that.attachmentIds);case ChecklistNoteCreateRequest() when checklist != null:
return checklist(_that.title,_that.items,_that.text);case LinkNoteCreateRequest() when link != null:
return link(_that.title,_that.url,_that.text);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createFactory: false)

class TaskNoteCreateRequest extends NoteCreateRequest {
  const TaskNoteCreateRequest({required this.title, this.text = '', this.dueDate, final  String? $type}): $type = $type ?? 'task',super._();
  

@override final  String title;
@override@JsonKey() final  String text;
 final  DateTime? dueDate;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskNoteCreateRequestCopyWith<TaskNoteCreateRequest> get copyWith => _$TaskNoteCreateRequestCopyWithImpl<TaskNoteCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskNoteCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskNoteCreateRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.text, text) || other.text == text)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,text,dueDate);

@override
String toString() {
  return 'NoteCreateRequest.task(title: $title, text: $text, dueDate: $dueDate)';
}


}

/// @nodoc
abstract mixin class $TaskNoteCreateRequestCopyWith<$Res> implements $NoteCreateRequestCopyWith<$Res> {
  factory $TaskNoteCreateRequestCopyWith(TaskNoteCreateRequest value, $Res Function(TaskNoteCreateRequest) _then) = _$TaskNoteCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, String text, DateTime? dueDate
});




}
/// @nodoc
class _$TaskNoteCreateRequestCopyWithImpl<$Res>
    implements $TaskNoteCreateRequestCopyWith<$Res> {
  _$TaskNoteCreateRequestCopyWithImpl(this._self, this._then);

  final TaskNoteCreateRequest _self;
  final $Res Function(TaskNoteCreateRequest) _then;

/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? text = null,Object? dueDate = freezed,}) {
  return _then(TaskNoteCreateRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable(createFactory: false)

class EventNoteCreateRequest extends NoteCreateRequest {
  const EventNoteCreateRequest({required this.title, required this.startsAt, required this.endsAt, this.text = '', this.location, final  String? $type}): $type = $type ?? 'event',super._();
  

@override final  String title;
 final  DateTime startsAt;
 final  DateTime endsAt;
@override@JsonKey() final  String text;
 final  String? location;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventNoteCreateRequestCopyWith<EventNoteCreateRequest> get copyWith => _$EventNoteCreateRequestCopyWithImpl<EventNoteCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventNoteCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventNoteCreateRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.text, text) || other.text == text)&&(identical(other.location, location) || other.location == location));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,startsAt,endsAt,text,location);

@override
String toString() {
  return 'NoteCreateRequest.event(title: $title, startsAt: $startsAt, endsAt: $endsAt, text: $text, location: $location)';
}


}

/// @nodoc
abstract mixin class $EventNoteCreateRequestCopyWith<$Res> implements $NoteCreateRequestCopyWith<$Res> {
  factory $EventNoteCreateRequestCopyWith(EventNoteCreateRequest value, $Res Function(EventNoteCreateRequest) _then) = _$EventNoteCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, DateTime startsAt, DateTime endsAt, String text, String? location
});




}
/// @nodoc
class _$EventNoteCreateRequestCopyWithImpl<$Res>
    implements $EventNoteCreateRequestCopyWith<$Res> {
  _$EventNoteCreateRequestCopyWithImpl(this._self, this._then);

  final EventNoteCreateRequest _self;
  final $Res Function(EventNoteCreateRequest) _then;

/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? startsAt = null,Object? endsAt = null,Object? text = null,Object? location = freezed,}) {
  return _then(EventNoteCreateRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
@JsonSerializable(createFactory: false)

class MemoryNoteCreateRequest extends NoteCreateRequest {
  const MemoryNoteCreateRequest({required this.title, required this.happenedOn, this.text = '', this.attachmentIds = const <String>[], final  String? $type}): $type = $type ?? 'memory',super._();
  

@override final  String title;
 final  DateTime happenedOn;
@override@JsonKey() final  String text;
@JsonKey() final  List<String> attachmentIds;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemoryNoteCreateRequestCopyWith<MemoryNoteCreateRequest> get copyWith => _$MemoryNoteCreateRequestCopyWithImpl<MemoryNoteCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemoryNoteCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemoryNoteCreateRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.happenedOn, happenedOn) || other.happenedOn == happenedOn)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.attachmentIds, attachmentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,happenedOn,text,const DeepCollectionEquality().hash(attachmentIds));

@override
String toString() {
  return 'NoteCreateRequest.memory(title: $title, happenedOn: $happenedOn, text: $text, attachmentIds: $attachmentIds)';
}


}

/// @nodoc
abstract mixin class $MemoryNoteCreateRequestCopyWith<$Res> implements $NoteCreateRequestCopyWith<$Res> {
  factory $MemoryNoteCreateRequestCopyWith(MemoryNoteCreateRequest value, $Res Function(MemoryNoteCreateRequest) _then) = _$MemoryNoteCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, DateTime happenedOn, String text, List<String> attachmentIds
});




}
/// @nodoc
class _$MemoryNoteCreateRequestCopyWithImpl<$Res>
    implements $MemoryNoteCreateRequestCopyWith<$Res> {
  _$MemoryNoteCreateRequestCopyWithImpl(this._self, this._then);

  final MemoryNoteCreateRequest _self;
  final $Res Function(MemoryNoteCreateRequest) _then;

/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? happenedOn = null,Object? text = null,Object? attachmentIds = null,}) {
  return _then(MemoryNoteCreateRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,happenedOn: null == happenedOn ? _self.happenedOn : happenedOn // ignore: cast_nullable_to_non_nullable
as DateTime,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,attachmentIds: null == attachmentIds ? _self.attachmentIds : attachmentIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
@JsonSerializable(createFactory: false)

class ChecklistNoteCreateRequest extends NoteCreateRequest {
  const ChecklistNoteCreateRequest({required this.title, required this.items, this.text = '', final  String? $type}): $type = $type ?? 'checklist',super._();
  

@override final  String title;
 final  List<String> items;
@override@JsonKey() final  String text;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChecklistNoteCreateRequestCopyWith<ChecklistNoteCreateRequest> get copyWith => _$ChecklistNoteCreateRequestCopyWithImpl<ChecklistNoteCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChecklistNoteCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChecklistNoteCreateRequest&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,const DeepCollectionEquality().hash(items),text);

@override
String toString() {
  return 'NoteCreateRequest.checklist(title: $title, items: $items, text: $text)';
}


}

/// @nodoc
abstract mixin class $ChecklistNoteCreateRequestCopyWith<$Res> implements $NoteCreateRequestCopyWith<$Res> {
  factory $ChecklistNoteCreateRequestCopyWith(ChecklistNoteCreateRequest value, $Res Function(ChecklistNoteCreateRequest) _then) = _$ChecklistNoteCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, List<String> items, String text
});




}
/// @nodoc
class _$ChecklistNoteCreateRequestCopyWithImpl<$Res>
    implements $ChecklistNoteCreateRequestCopyWith<$Res> {
  _$ChecklistNoteCreateRequestCopyWithImpl(this._self, this._then);

  final ChecklistNoteCreateRequest _self;
  final $Res Function(ChecklistNoteCreateRequest) _then;

/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? items = null,Object? text = null,}) {
  return _then(ChecklistNoteCreateRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<String>,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable(createFactory: false)

class LinkNoteCreateRequest extends NoteCreateRequest {
  const LinkNoteCreateRequest({required this.title, required this.url, this.text = '', final  String? $type}): $type = $type ?? 'link',super._();
  

@override final  String title;
 final  String url;
@override@JsonKey() final  String text;

@JsonKey(name: 'kind')
final String $type;


/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkNoteCreateRequestCopyWith<LinkNoteCreateRequest> get copyWith => _$LinkNoteCreateRequestCopyWithImpl<LinkNoteCreateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkNoteCreateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkNoteCreateRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.url, url) || other.url == url)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,url,text);

@override
String toString() {
  return 'NoteCreateRequest.link(title: $title, url: $url, text: $text)';
}


}

/// @nodoc
abstract mixin class $LinkNoteCreateRequestCopyWith<$Res> implements $NoteCreateRequestCopyWith<$Res> {
  factory $LinkNoteCreateRequestCopyWith(LinkNoteCreateRequest value, $Res Function(LinkNoteCreateRequest) _then) = _$LinkNoteCreateRequestCopyWithImpl;
@override @useResult
$Res call({
 String title, String url, String text
});




}
/// @nodoc
class _$LinkNoteCreateRequestCopyWithImpl<$Res>
    implements $LinkNoteCreateRequestCopyWith<$Res> {
  _$LinkNoteCreateRequestCopyWithImpl(this._self, this._then);

  final LinkNoteCreateRequest _self;
  final $Res Function(LinkNoteCreateRequest) _then;

/// Create a copy of NoteCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? url = null,Object? text = null,}) {
  return _then(LinkNoteCreateRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
