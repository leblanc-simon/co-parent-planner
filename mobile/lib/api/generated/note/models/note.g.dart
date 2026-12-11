// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Note _$NoteFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'childId',
      'text',
      'authorMembershipId',
      'authorName',
    ],
  );
  return Note(
    id: Note._presentValue(json, 'id') == null
        ? ""
        : Note._read_id(Note._presentValue(json, 'id') as Object),
    childId: Note._presentValue(json, 'childId') == null
        ? ""
        : Note._read_childId(Note._presentValue(json, 'childId') as Object),
    text: Note._presentValue(json, 'text') == null
        ? ""
        : Note._read_text(Note._presentValue(json, 'text') as Object),
    noteDate: json['noteDate'] as String?,
    noteDateLabel: json['noteDateLabel'] as String?,
    authorMembershipId: Note._presentValue(json, 'authorMembershipId') == null
        ? ""
        : Note._read_authorMembershipId(
            Note._presentValue(json, 'authorMembershipId') as Object,
          ),
    authorName: Note._presentValue(json, 'authorName') == null
        ? ""
        : Note._read_authorName(
            Note._presentValue(json, 'authorName') as Object,
          ),
    authorColor: json['authorColor'] as String?,
    createdAt: json['createdAt'] as String?,
    additionalProperties: Note._extras(json, 'additionalProperties') == null
        ? const {}
        : Note._readExtras(Note._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$NoteToJson(Note instance) => <String, dynamic>{
  'id': ?Note._write_id(instance.id),
  'childId': ?Note._write_childId(instance.childId),
  'text': ?Note._write_text(instance.text),
  'noteDate': ?instance.noteDate,
  'noteDateLabel': ?instance.noteDateLabel,
  'authorMembershipId': ?Note._write_authorMembershipId(
    instance.authorMembershipId,
  ),
  'authorName': ?Note._write_authorName(instance.authorName),
  'authorColor': ?instance.authorColor,
  'createdAt': ?instance.createdAt,
};
