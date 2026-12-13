// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$TaskNoteCreateRequestToJson(
  TaskNoteCreateRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'text': instance.text,
  'dueDate': instance.dueDate?.toIso8601String(),
  'kind': instance.$type,
};

Map<String, dynamic> _$EventNoteCreateRequestToJson(
  EventNoteCreateRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'text': instance.text,
  'location': instance.location,
  'kind': instance.$type,
};

Map<String, dynamic> _$MemoryNoteCreateRequestToJson(
  MemoryNoteCreateRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'happenedOn': instance.happenedOn.toIso8601String(),
  'text': instance.text,
  'attachmentIds': instance.attachmentIds,
  'kind': instance.$type,
};

Map<String, dynamic> _$ChecklistNoteCreateRequestToJson(
  ChecklistNoteCreateRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'items': instance.items,
  'text': instance.text,
  'kind': instance.$type,
};

Map<String, dynamic> _$LinkNoteCreateRequestToJson(
  LinkNoteCreateRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'url': instance.url,
  'text': instance.text,
  'kind': instance.$type,
};
