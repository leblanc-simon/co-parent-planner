// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rgpd_purge.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RgpdPurge _$RgpdPurgeFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['mode', 'totals', 'rules']);
  return RgpdPurge(
    mode: RgpdPurge._presentValue(json, 'mode') == null
        ? ""
        : RgpdPurge._read_mode(RgpdPurge._presentValue(json, 'mode') as Object),
    totals: RgpdPurge._read_totals(json['totals']),
    rules: RgpdPurge._read_rules(json['rules']),
    additionalProperties:
        RgpdPurge._extras(json, 'additionalProperties') == null
        ? const {}
        : RgpdPurge._readExtras(
            RgpdPurge._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RgpdPurgeToJson(RgpdPurge instance) => <String, dynamic>{
  'mode': ?RgpdPurge._write_mode(instance.mode),
  'totals': ?RgpdPurge._write_totals(instance.totals),
  'rules': ?RgpdPurge._write_rules(instance.rules),
};
