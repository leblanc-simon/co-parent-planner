// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoteJsonld _$NoteJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'childId',
      'text',
      'authorMembershipId',
      'authorName',
    ],
  );
  return NoteJsonld(
    context: !json.containsKey('@context')
        ? null
        : NoteJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: NoteJsonld._presentValue(json, 'id') == null
        ? ""
        : NoteJsonld._read_id2(NoteJsonld._presentValue(json, 'id') as Object),
    childId: NoteJsonld._presentValue(json, 'childId') == null
        ? ""
        : NoteJsonld._read_childId(
            NoteJsonld._presentValue(json, 'childId') as Object,
          ),
    text: NoteJsonld._presentValue(json, 'text') == null
        ? ""
        : NoteJsonld._read_text(
            NoteJsonld._presentValue(json, 'text') as Object,
          ),
    noteDate: json['noteDate'] as String?,
    noteDateLabel: json['noteDateLabel'] as String?,
    authorMembershipId:
        NoteJsonld._presentValue(json, 'authorMembershipId') == null
        ? ""
        : NoteJsonld._read_authorMembershipId(
            NoteJsonld._presentValue(json, 'authorMembershipId') as Object,
          ),
    authorName: NoteJsonld._presentValue(json, 'authorName') == null
        ? ""
        : NoteJsonld._read_authorName(
            NoteJsonld._presentValue(json, 'authorName') as Object,
          ),
    authorColor: json['authorColor'] as String?,
    createdAt: json['createdAt'] as String?,
    additionalProperties:
        NoteJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : NoteJsonld._readExtras(
            NoteJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NoteJsonldToJson(NoteJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': NoteJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?NoteJsonld._write_id2(instance.id2),
      'childId': ?NoteJsonld._write_childId(instance.childId),
      'text': ?NoteJsonld._write_text(instance.text),
      'noteDate': ?instance.noteDate,
      'noteDateLabel': ?instance.noteDateLabel,
      'authorMembershipId': ?NoteJsonld._write_authorMembershipId(
        instance.authorMembershipId,
      ),
      'authorName': ?NoteJsonld._write_authorName(instance.authorName),
      'authorColor': ?instance.authorColor,
      'createdAt': ?instance.createdAt,
    };
