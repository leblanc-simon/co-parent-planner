// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_purge_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdPurgeJsonld _$RgpdPurgeJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'mode', 'totals', 'rules'],
  );
  return RgpdPurgeJsonld(
    context: !json.containsKey('@context')
        ? null
        : RgpdPurgeJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    mode: RgpdPurgeJsonld._presentValue(json, 'mode') == null
        ? ""
        : RgpdPurgeJsonld._read_mode(
            RgpdPurgeJsonld._presentValue(json, 'mode') as Object,
          ),
    totals: RgpdPurgeJsonld._read_totals(json['totals']),
    rules: RgpdPurgeJsonld._read_rules(json['rules']),
    additionalProperties:
        RgpdPurgeJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdPurgeJsonld._readExtras(
            RgpdPurgeJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdPurgeJsonldToJson(RgpdPurgeJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': RgpdPurgeJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'mode': ?RgpdPurgeJsonld._write_mode(instance.mode),
      'totals': ?RgpdPurgeJsonld._write_totals(instance.totals),
      'rules': ?RgpdPurgeJsonld._write_rules(instance.rules),
    };
