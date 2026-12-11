// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_register_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdRegisterEntry _$RgpdRegisterEntryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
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
  return RgpdRegisterEntry(
    entity: RgpdRegisterEntry._presentValue(json, 'entity') == null
        ? ""
        : RgpdRegisterEntry._read_entity(
            RgpdRegisterEntry._presentValue(json, 'entity') as Object,
          ),
    field: RgpdRegisterEntry._presentValue(json, 'field') == null
        ? ""
        : RgpdRegisterEntry._read_field(
            RgpdRegisterEntry._presentValue(json, 'field') as Object,
          ),
    category: RgpdRegisterEntry._presentValue(json, 'category') == null
        ? ""
        : RgpdRegisterEntry._read_category(
            RgpdRegisterEntry._presentValue(json, 'category') as Object,
          ),
    encrypted: RgpdRegisterEntry._presentValue(json, 'encrypted') == null
        ? false
        : RgpdRegisterEntry._read_encrypted(
            RgpdRegisterEntry._presentValue(json, 'encrypted') as Object,
          ),
    legalBasis: RgpdRegisterEntry._presentValue(json, 'legalBasis') == null
        ? ""
        : RgpdRegisterEntry._read_legalBasis(
            RgpdRegisterEntry._presentValue(json, 'legalBasis') as Object,
          ),
    purpose: RgpdRegisterEntry._presentValue(json, 'purpose') == null
        ? ""
        : RgpdRegisterEntry._read_purpose(
            RgpdRegisterEntry._presentValue(json, 'purpose') as Object,
          ),
    retention: RgpdRegisterEntry._presentValue(json, 'retention') == null
        ? ""
        : RgpdRegisterEntry._read_retention(
            RgpdRegisterEntry._presentValue(json, 'retention') as Object,
          ),
    recipients: RgpdRegisterEntry._presentValue(json, 'recipients') == null
        ? ""
        : RgpdRegisterEntry._read_recipients(
            RgpdRegisterEntry._presentValue(json, 'recipients') as Object,
          ),
    additionalProperties:
        RgpdRegisterEntry._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdRegisterEntry._readExtras(
            RgpdRegisterEntry._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdRegisterEntryToJson(RgpdRegisterEntry instance) =>
    <String, dynamic>{
      'entity': ?RgpdRegisterEntry._write_entity(instance.entity),
      'field': ?RgpdRegisterEntry._write_field(instance.field),
      'category': ?RgpdRegisterEntry._write_category(instance.category),
      'encrypted': ?RgpdRegisterEntry._write_encrypted(instance.encrypted),
      'legalBasis': ?RgpdRegisterEntry._write_legalBasis(instance.legalBasis),
      'purpose': ?RgpdRegisterEntry._write_purpose(instance.purpose),
      'retention': ?RgpdRegisterEntry._write_retention(instance.retention),
      'recipients': ?RgpdRegisterEntry._write_recipients(instance.recipients),
    };
