// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'option_view_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OptionViewJsonld _$OptionViewJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'label',
      'position',
      'voteCount',
      'decided',
      'myVote',
    ],
  );
  return OptionViewJsonld(
    id: OptionViewJsonld._presentValue(json, 'id') == null
        ? ""
        : OptionViewJsonld._read_id(
            OptionViewJsonld._presentValue(json, 'id') as Object,
          ),
    label: OptionViewJsonld._presentValue(json, 'label') == null
        ? ""
        : OptionViewJsonld._read_label(
            OptionViewJsonld._presentValue(json, 'label') as Object,
          ),
    sub: json['sub'] as String?,
    position: OptionViewJsonld._presentValue(json, 'position') == null
        ? 0
        : OptionViewJsonld._read_position(
            OptionViewJsonld._presentValue(json, 'position') as Object,
          ),
    voteCount: OptionViewJsonld._presentValue(json, 'voteCount') == null
        ? 0
        : OptionViewJsonld._read_voteCount(
            OptionViewJsonld._presentValue(json, 'voteCount') as Object,
          ),
    decided: OptionViewJsonld._presentValue(json, 'decided') == null
        ? false
        : OptionViewJsonld._read_decided(
            OptionViewJsonld._presentValue(json, 'decided') as Object,
          ),
    myVote: OptionViewJsonld._presentValue(json, 'myVote') == null
        ? false
        : OptionViewJsonld._read_myVote(
            OptionViewJsonld._presentValue(json, 'myVote') as Object,
          ),
    additionalProperties:
        OptionViewJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : OptionViewJsonld._readExtras(
            OptionViewJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OptionViewJsonldToJson(OptionViewJsonld instance) =>
    <String, dynamic>{
      'id': ?OptionViewJsonld._write_id(instance.id),
      'label': ?OptionViewJsonld._write_label(instance.label),
      'sub': ?instance.sub,
      'position': ?OptionViewJsonld._write_position(instance.position),
      'voteCount': ?OptionViewJsonld._write_voteCount(instance.voteCount),
      'decided': ?OptionViewJsonld._write_decided(instance.decided),
      'myVote': ?OptionViewJsonld._write_myVote(instance.myVote),
    };
