// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_link_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyLinkJsonld _$FamilyLinkJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'status',
      'otherFamilyId',
      'otherFamilyName',
      'initiatedByMe',
      'overlayAvailable',
    ],
  );
  return FamilyLinkJsonld(
    context: !json.containsKey('@context')
        ? null
        : FamilyLinkJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: FamilyLinkJsonld._presentValue(json, 'id') == null
        ? ""
        : FamilyLinkJsonld._read_id2(
            FamilyLinkJsonld._presentValue(json, 'id') as Object,
          ),
    status: FamilyLinkJsonld._presentValue(json, 'status') == null
        ? ""
        : FamilyLinkJsonld._read_status(
            FamilyLinkJsonld._presentValue(json, 'status') as Object,
          ),
    otherFamilyId: FamilyLinkJsonld._presentValue(json, 'otherFamilyId') == null
        ? ""
        : FamilyLinkJsonld._read_otherFamilyId(
            FamilyLinkJsonld._presentValue(json, 'otherFamilyId') as Object,
          ),
    otherFamilyName:
        FamilyLinkJsonld._presentValue(json, 'otherFamilyName') == null
        ? ""
        : FamilyLinkJsonld._read_otherFamilyName(
            FamilyLinkJsonld._presentValue(json, 'otherFamilyName') as Object,
          ),
    initiatedByMe: FamilyLinkJsonld._presentValue(json, 'initiatedByMe') == null
        ? false
        : FamilyLinkJsonld._read_initiatedByMe(
            FamilyLinkJsonld._presentValue(json, 'initiatedByMe') as Object,
          ),
    overlayAvailable:
        FamilyLinkJsonld._presentValue(json, 'overlayAvailable') == null
        ? false
        : FamilyLinkJsonld._read_overlayAvailable(
            FamilyLinkJsonld._presentValue(json, 'overlayAvailable') as Object,
          ),
    additionalProperties:
        FamilyLinkJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : FamilyLinkJsonld._readExtras(
            FamilyLinkJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FamilyLinkJsonldToJson(FamilyLinkJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': FamilyLinkJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?FamilyLinkJsonld._write_id2(instance.id2),
      'status': ?FamilyLinkJsonld._write_status(instance.status),
      'otherFamilyId': ?FamilyLinkJsonld._write_otherFamilyId(
        instance.otherFamilyId,
      ),
      'otherFamilyName': ?FamilyLinkJsonld._write_otherFamilyName(
        instance.otherFamilyName,
      ),
      'initiatedByMe': ?FamilyLinkJsonld._write_initiatedByMe(
        instance.initiatedByMe,
      ),
      'overlayAvailable': ?FamilyLinkJsonld._write_overlayAvailable(
        instance.overlayAvailable,
      ),
    };
