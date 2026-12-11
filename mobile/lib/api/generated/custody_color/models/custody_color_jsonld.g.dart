// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_color_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyColorJsonld _$CustodyColorJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'targetMembershipId',
      'palette',
      'border',
      'soft',
      'ink',
    ],
  );
  return CustodyColorJsonld(
    context: !json.containsKey('@context')
        ? null
        : CustodyColorJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    targetMembershipId:
        CustodyColorJsonld._presentValue(json, 'targetMembershipId') == null
        ? ""
        : CustodyColorJsonld._read_targetMembershipId(
            CustodyColorJsonld._presentValue(json, 'targetMembershipId')
                as Object,
          ),
    palette: CustodyColorJsonld._presentValue(json, 'palette') == null
        ? ""
        : CustodyColorJsonld._read_palette(
            CustodyColorJsonld._presentValue(json, 'palette') as Object,
          ),
    border: CustodyColorJsonld._presentValue(json, 'border') == null
        ? ""
        : CustodyColorJsonld._read_border(
            CustodyColorJsonld._presentValue(json, 'border') as Object,
          ),
    soft: CustodyColorJsonld._presentValue(json, 'soft') == null
        ? ""
        : CustodyColorJsonld._read_soft(
            CustodyColorJsonld._presentValue(json, 'soft') as Object,
          ),
    ink: CustodyColorJsonld._presentValue(json, 'ink') == null
        ? ""
        : CustodyColorJsonld._read_ink(
            CustodyColorJsonld._presentValue(json, 'ink') as Object,
          ),
    additionalProperties:
        CustodyColorJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyColorJsonld._readExtras(
            CustodyColorJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyColorJsonldToJson(CustodyColorJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': CustodyColorJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'targetMembershipId': ?CustodyColorJsonld._write_targetMembershipId(
        instance.targetMembershipId,
      ),
      'palette': ?CustodyColorJsonld._write_palette(instance.palette),
      'border': ?CustodyColorJsonld._write_border(instance.border),
      'soft': ?CustodyColorJsonld._write_soft(instance.soft),
      'ink': ?CustodyColorJsonld._write_ink(instance.ink),
    };
