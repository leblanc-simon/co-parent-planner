// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_update_note_request_json_merge_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoteUpdateNoteRequestJsonMergePatch
_$NoteUpdateNoteRequestJsonMergePatchFromJson(Map<String, dynamic> json) =>
    NoteUpdateNoteRequestJsonMergePatch(
      text: json['text'] as String?,
      noteDate: json['noteDate'] as String?,
      additionalProperties:
          NoteUpdateNoteRequestJsonMergePatch._extras(
                json,
                'additionalProperties',
              ) ==
              null
          ? const {}
          : NoteUpdateNoteRequestJsonMergePatch._readExtras(
              NoteUpdateNoteRequestJsonMergePatch._extras(
                json,
                'additionalProperties',
              ),
            ),
    );

Map<String, dynamic> _$NoteUpdateNoteRequestJsonMergePatchToJson(
  NoteUpdateNoteRequestJsonMergePatch instance,
) => <String, dynamic>{'text': ?instance.text, 'noteDate': ?instance.noteDate};
