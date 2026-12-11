// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_compliance_report_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdComplianceReportJsonld _$RgpdComplianceReportJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'retentionRules',
      'gaps',
      'personalFields',
      'euHosting',
      'generatedAt',
    ],
  );
  return RgpdComplianceReportJsonld(
    context: !json.containsKey('@context')
        ? null
        : RgpdComplianceReportJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    retentionRules: (json['retentionRules'] as List<dynamic>?)
        ?.map((e) => e as Map<String, dynamic>)
        .toList(),
    gaps: (json['gaps'] as List<dynamic>?)?.map((e) => e as String).toList(),
    personalFields:
        RgpdComplianceReportJsonld._presentValue(json, 'personalFields') == null
        ? 0
        : RgpdComplianceReportJsonld._read_personalFields(
            RgpdComplianceReportJsonld._presentValue(json, 'personalFields')
                as Object,
          ),
    euHosting:
        RgpdComplianceReportJsonld._presentValue(json, 'euHosting') == null
        ? true
        : RgpdComplianceReportJsonld._read_euHosting(
            RgpdComplianceReportJsonld._presentValue(json, 'euHosting')
                as Object,
          ),
    generatedAt:
        RgpdComplianceReportJsonld._presentValue(json, 'generatedAt') == null
        ? ""
        : RgpdComplianceReportJsonld._read_generatedAt(
            RgpdComplianceReportJsonld._presentValue(json, 'generatedAt')
                as Object,
          ),
    additionalProperties:
        RgpdComplianceReportJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdComplianceReportJsonld._readExtras(
            RgpdComplianceReportJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdComplianceReportJsonldToJson(
  RgpdComplianceReportJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': RgpdComplianceReportJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'retentionRules': ?instance.retentionRules,
  'gaps': ?instance.gaps,
  'personalFields': ?RgpdComplianceReportJsonld._write_personalFields(
    instance.personalFields,
  ),
  'euHosting': ?RgpdComplianceReportJsonld._write_euHosting(instance.euHosting),
  'generatedAt': ?RgpdComplianceReportJsonld._write_generatedAt(
    instance.generatedAt,
  ),
};
