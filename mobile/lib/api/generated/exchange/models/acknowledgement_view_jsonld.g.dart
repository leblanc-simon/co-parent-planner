// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'acknowledgement_view_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcknowledgementViewJsonld _$AcknowledgementViewJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['membershipId', 'name', 'at']);
  return AcknowledgementViewJsonld(
    membershipId:
        AcknowledgementViewJsonld._presentValue(json, 'membershipId') == null
        ? ""
        : AcknowledgementViewJsonld._read_membershipId(
            AcknowledgementViewJsonld._presentValue(json, 'membershipId')
                as Object,
          ),
    name: AcknowledgementViewJsonld._presentValue(json, 'name') == null
        ? ""
        : AcknowledgementViewJsonld._read_name(
            AcknowledgementViewJsonld._presentValue(json, 'name') as Object,
          ),
    at: AcknowledgementViewJsonld._presentValue(json, 'at') == null
        ? ""
        : AcknowledgementViewJsonld._read_at(
            AcknowledgementViewJsonld._presentValue(json, 'at') as Object,
          ),
    additionalProperties:
        AcknowledgementViewJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : AcknowledgementViewJsonld._readExtras(
            AcknowledgementViewJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AcknowledgementViewJsonldToJson(
  AcknowledgementViewJsonld instance,
) => <String, dynamic>{
  'membershipId': ?AcknowledgementViewJsonld._write_membershipId(
    instance.membershipId,
  ),
  'name': ?AcknowledgementViewJsonld._write_name(instance.name),
  'at': ?AcknowledgementViewJsonld._write_at(instance.at),
};
