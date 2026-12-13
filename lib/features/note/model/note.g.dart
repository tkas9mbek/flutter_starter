// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskNote _$TaskNoteFromJson(Map<String, dynamic> json) => TaskNote(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  text: json['text'] as String? ?? '',
  isDone: json['isDone'] as bool? ?? false,
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$TaskNoteToJson(TaskNote instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'createdAt': instance.createdAt.toIso8601String(),
  'text': instance.text,
  'isDone': instance.isDone,
  'dueDate': instance.dueDate?.toIso8601String(),
  'kind': instance.$type,
};

EventNote _$EventNoteFromJson(Map<String, dynamic> json) => EventNote(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  startsAt: DateTime.parse(json['startsAt'] as String),
  endsAt: DateTime.parse(json['endsAt'] as String),
  text: json['text'] as String? ?? '',
  location: json['location'] as String?,
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$EventNoteToJson(EventNote instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'createdAt': instance.createdAt.toIso8601String(),
  'startsAt': instance.startsAt.toIso8601String(),
  'endsAt': instance.endsAt.toIso8601String(),
  'text': instance.text,
  'location': instance.location,
  'kind': instance.$type,
};

MemoryNote _$MemoryNoteFromJson(Map<String, dynamic> json) => MemoryNote(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  happenedOn: DateTime.parse(json['happenedOn'] as String),
  text: json['text'] as String? ?? '',
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => NoteAttachment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <NoteAttachment>[],
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$MemoryNoteToJson(MemoryNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'createdAt': instance.createdAt.toIso8601String(),
      'happenedOn': instance.happenedOn.toIso8601String(),
      'text': instance.text,
      'attachments': instance.attachments,
      'kind': instance.$type,
    };

ChecklistNote _$ChecklistNoteFromJson(Map<String, dynamic> json) =>
    ChecklistNote(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      text: json['text'] as String? ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ChecklistItem>[],
      $type: json['kind'] as String?,
    );

Map<String, dynamic> _$ChecklistNoteToJson(ChecklistNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'createdAt': instance.createdAt.toIso8601String(),
      'text': instance.text,
      'items': instance.items,
      'kind': instance.$type,
    };

LinkNote _$LinkNoteFromJson(Map<String, dynamic> json) => LinkNote(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  url: json['url'] as String,
  text: json['text'] as String? ?? '',
  preview: json['preview'] == null
      ? null
      : LinkPreview.fromJson(json['preview'] as Map<String, dynamic>),
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$LinkNoteToJson(LinkNote instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'createdAt': instance.createdAt.toIso8601String(),
  'url': instance.url,
  'text': instance.text,
  'preview': instance.preview,
  'kind': instance.$type,
};

UnknownNote _$UnknownNoteFromJson(Map<String, dynamic> json) => UnknownNote(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  text: json['text'] as String? ?? '',
  $type: json['kind'] as String?,
);

Map<String, dynamic> _$UnknownNoteToJson(UnknownNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'createdAt': instance.createdAt.toIso8601String(),
      'text': instance.text,
      'kind': instance.$type,
    };
