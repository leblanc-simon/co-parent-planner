// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_compliance_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdComplianceReport _$RgpdComplianceReportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'retentionRules',
      'gaps',
      'personalFields',
      'euHosting',
      'generatedAt',
    ],
  );
  return RgpdComplianceReport(
    retentionRules: (json['retentionRules'] as List<dynamic>?)
        ?.map((e) => e as Map<String, dynamic>)
        .toList(),
    gaps: (json['gaps'] as List<dynamic>?)?.map((e) => e as String).toList(),
    personalFields:
        RgpdComplianceReport._presentValue(json, 'personalFields') == null
        ? 0
        : RgpdComplianceReport._read_personalFields(
            RgpdComplianceReport._presentValue(json, 'personalFields')
                as Object,
          ),
    euHosting: RgpdComplianceReport._presentValue(json, 'euHosting') == null
        ? true
        : RgpdComplianceReport._read_euHosting(
            RgpdComplianceReport._presentValue(json, 'euHosting') as Object,
          ),
    generatedAt: RgpdComplianceReport._presentValue(json, 'generatedAt') == null
        ? ""
        : RgpdComplianceReport._read_generatedAt(
            RgpdComplianceReport._presentValue(json, 'generatedAt') as Object,
          ),
    additionalProperties:
        RgpdComplianceReport._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdComplianceReport._readExtras(
            RgpdComplianceReport._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdComplianceReportToJson(
  RgpdComplianceReport instance,
) => <String, dynamic>{
  'retentionRules': ?instance.retentionRules,
  'gaps': ?instance.gaps,
  'personalFields': ?RgpdComplianceReport._write_personalFields(
    instance.personalFields,
  ),
  'euHosting': ?RgpdComplianceReport._write_euHosting(instance.euHosting),
  'generatedAt': ?RgpdComplianceReport._write_generatedAt(instance.generatedAt),
};
