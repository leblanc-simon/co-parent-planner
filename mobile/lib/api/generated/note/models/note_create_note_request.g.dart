// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_create_note_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoteCreateNoteRequest _$NoteCreateNoteRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, requiredKeys: const ['text']);
  return NoteCreateNoteRequest(
    text: json['text'] as String?,
    noteDate: json['noteDate'] as String?,
    additionalProperties:
        NoteCreateNoteRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : NoteCreateNoteRequest._readExtras(
            NoteCreateNoteRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NoteCreateNoteRequestToJson(
  NoteCreateNoteRequest instance,
) => <String, dynamic>{'text': instance.text, 'noteDate': ?instance.noteDate};
