// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'option_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OptionView _$OptionViewFromJson(Map<String, dynamic> json) {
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
  return OptionView(
    id: OptionView._presentValue(json, 'id') == null
        ? ""
        : OptionView._read_id(OptionView._presentValue(json, 'id') as Object),
    label: OptionView._presentValue(json, 'label') == null
        ? ""
        : OptionView._read_label(
            OptionView._presentValue(json, 'label') as Object,
          ),
    sub: json['sub'] as String?,
    position: OptionView._presentValue(json, 'position') == null
        ? 0
        : OptionView._read_position(
            OptionView._presentValue(json, 'position') as Object,
          ),
    voteCount: OptionView._presentValue(json, 'voteCount') == null
        ? 0
        : OptionView._read_voteCount(
            OptionView._presentValue(json, 'voteCount') as Object,
          ),
    decided: OptionView._presentValue(json, 'decided') == null
        ? false
        : OptionView._read_decided(
            OptionView._presentValue(json, 'decided') as Object,
          ),
    myVote: OptionView._presentValue(json, 'myVote') == null
        ? false
        : OptionView._read_myVote(
            OptionView._presentValue(json, 'myVote') as Object,
          ),
    additionalProperties:
        OptionView._extras(json, 'additionalProperties') == null
        ? const {}
        : OptionView._readExtras(
            OptionView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OptionViewToJson(OptionView instance) =>
    <String, dynamic>{
      'id': ?OptionView._write_id(instance.id),
      'label': ?OptionView._write_label(instance.label),
      'sub': ?instance.sub,
      'position': ?OptionView._write_position(instance.position),
      'voteCount': ?OptionView._write_voteCount(instance.voteCount),
      'decided': ?OptionView._write_decided(instance.decided),
      'myVote': ?OptionView._write_myVote(instance.myVote),
    };
