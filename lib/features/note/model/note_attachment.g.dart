// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_attachment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoteAttachment _$NoteAttachmentFromJson(Map<String, dynamic> json) =>
    _NoteAttachment(
      id: json['id'] as String,
      name: json['name'] as String,
      kind: $enumDecode(
        _$NoteAttachmentKindEnumMap,
        json['kind'],
        unknownValue: NoteAttachmentKind.unknown,
      ),
      sizeBytes: (json['sizeBytes'] as num).toInt(),
      url: json['url'] as String?,
    );

Map<String, dynamic> _$NoteAttachmentToJson(_NoteAttachment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'kind': _$NoteAttachmentKindEnumMap[instance.kind]!,
      'sizeBytes': instance.sizeBytes,
      'url': instance.url,
    };

const _$NoteAttachmentKindEnumMap = {
  NoteAttachmentKind.photo: 'photo',
  NoteAttachmentKind.video: 'video',
  NoteAttachmentKind.file: 'file',
  NoteAttachmentKind.unknown: 'unknown',
};
