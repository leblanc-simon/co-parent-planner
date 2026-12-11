// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_export_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeExportJsonld _$MeExportJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const ['@id', '@type', 'id', 'status'],
  );
  return MeExportJsonld(
    context: !json.containsKey('@context')
        ? null
        : MeExportJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: MeExportJsonld._presentValue(json, 'id') == null
        ? ""
        : MeExportJsonld._read_id2(
            MeExportJsonld._presentValue(json, 'id') as Object,
          ),
    status: MeExportJsonld._presentValue(json, 'status') == null
        ? ""
        : MeExportJsonld._read_status(
            MeExportJsonld._presentValue(json, 'status') as Object,
          ),
    downloadUrl: json['downloadUrl'] as String?,
    additionalProperties:
        MeExportJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : MeExportJsonld._readExtras(
            MeExportJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MeExportJsonldToJson(MeExportJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': MeExportJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?MeExportJsonld._write_id2(instance.id2),
      'status': ?MeExportJsonld._write_status(instance.status),
      'downloadUrl': ?instance.downloadUrl,
    };
