// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'acknowledgement_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcknowledgementView _$AcknowledgementViewFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['membershipId', 'name', 'at']);
  return AcknowledgementView(
    membershipId:
        AcknowledgementView._presentValue(json, 'membershipId') == null
        ? ""
        : AcknowledgementView._read_membershipId(
            AcknowledgementView._presentValue(json, 'membershipId') as Object,
          ),
    name: AcknowledgementView._presentValue(json, 'name') == null
        ? ""
        : AcknowledgementView._read_name(
            AcknowledgementView._presentValue(json, 'name') as Object,
          ),
    at: AcknowledgementView._presentValue(json, 'at') == null
        ? ""
        : AcknowledgementView._read_at(
            AcknowledgementView._presentValue(json, 'at') as Object,
          ),
    additionalProperties:
        AcknowledgementView._extras(json, 'additionalProperties') == null
        ? const {}
        : AcknowledgementView._readExtras(
            AcknowledgementView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AcknowledgementViewToJson(
  AcknowledgementView instance,
) => <String, dynamic>{
  'membershipId': ?AcknowledgementView._write_membershipId(
    instance.membershipId,
  ),
  'name': ?AcknowledgementView._write_name(instance.name),
  'at': ?AcknowledgementView._write_at(instance.at),
};
