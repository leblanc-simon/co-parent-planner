// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_export.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeExport _$MeExportFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['id', 'status']);
  return MeExport(
    id: MeExport._presentValue(json, 'id') == null
        ? ""
        : MeExport._read_id(MeExport._presentValue(json, 'id') as Object),
    status: MeExport._presentValue(json, 'status') == null
        ? ""
        : MeExport._read_status(
            MeExport._presentValue(json, 'status') as Object,
          ),
    downloadUrl: json['downloadUrl'] as String?,
    additionalProperties: MeExport._extras(json, 'additionalProperties') == null
        ? const {}
        : MeExport._readExtras(MeExport._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MeExportToJson(MeExport instance) => <String, dynamic>{
  'id': ?MeExport._write_id(instance.id),
  'status': ?MeExport._write_status(instance.status),
  'downloadUrl': ?instance.downloadUrl,
};
