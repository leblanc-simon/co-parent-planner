// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_register_entry_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdRegisterEntryJsonld _$RgpdRegisterEntryJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'entity',
      'field',
      'category',
      'encrypted',
      'legalBasis',
      'purpose',
      'retention',
      'recipients',
    ],
  );
  return RgpdRegisterEntryJsonld(
    context: !json.containsKey('@context')
        ? null
        : RgpdRegisterEntryJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    entity: RgpdRegisterEntryJsonld._presentValue(json, 'entity') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_entity(
            RgpdRegisterEntryJsonld._presentValue(json, 'entity') as Object,
          ),
    field: RgpdRegisterEntryJsonld._presentValue(json, 'field') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_field(
            RgpdRegisterEntryJsonld._presentValue(json, 'field') as Object,
          ),
    category: RgpdRegisterEntryJsonld._presentValue(json, 'category') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_category(
            RgpdRegisterEntryJsonld._presentValue(json, 'category') as Object,
          ),
    encrypted: RgpdRegisterEntryJsonld._presentValue(json, 'encrypted') == null
        ? false
        : RgpdRegisterEntryJsonld._read_encrypted(
            RgpdRegisterEntryJsonld._presentValue(json, 'encrypted') as Object,
          ),
    legalBasis:
        RgpdRegisterEntryJsonld._presentValue(json, 'legalBasis') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_legalBasis(
            RgpdRegisterEntryJsonld._presentValue(json, 'legalBasis') as Object,
          ),
    purpose: RgpdRegisterEntryJsonld._presentValue(json, 'purpose') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_purpose(
            RgpdRegisterEntryJsonld._presentValue(json, 'purpose') as Object,
          ),
    retention: RgpdRegisterEntryJsonld._presentValue(json, 'retention') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_retention(
            RgpdRegisterEntryJsonld._presentValue(json, 'retention') as Object,
          ),
    recipients:
        RgpdRegisterEntryJsonld._presentValue(json, 'recipients') == null
        ? ""
        : RgpdRegisterEntryJsonld._read_recipients(
            RgpdRegisterEntryJsonld._presentValue(json, 'recipients') as Object,
          ),
    additionalProperties:
        RgpdRegisterEntryJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdRegisterEntryJsonld._readExtras(
            RgpdRegisterEntryJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdRegisterEntryJsonldToJson(
  RgpdRegisterEntryJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': RgpdRegisterEntryJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'entity': ?RgpdRegisterEntryJsonld._write_entity(instance.entity),
  'field': ?RgpdRegisterEntryJsonld._write_field(instance.field),
  'category': ?RgpdRegisterEntryJsonld._write_category(instance.category),
  'encrypted': ?RgpdRegisterEntryJsonld._write_encrypted(instance.encrypted),
  'legalBasis': ?RgpdRegisterEntryJsonld._write_legalBasis(instance.legalBasis),
  'purpose': ?RgpdRegisterEntryJsonld._write_purpose(instance.purpose),
  'retention': ?RgpdRegisterEntryJsonld._write_retention(instance.retention),
  'recipients': ?RgpdRegisterEntryJsonld._write_recipients(instance.recipients),
};
