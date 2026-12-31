// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_promote_request_options_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangePromoteRequestOptionsItem _$ExchangePromoteRequestOptionsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, allowedKeys: const ['label', 'position', 'sub']);
  return ExchangePromoteRequestOptionsItem(
    label: json['label'] as String?,
    position: ExchangePromoteRequestOptionsItem._read_position(
      json['position'],
    ),
    sub: json['sub'] as String?,
  );
}

Map<String, dynamic> _$ExchangePromoteRequestOptionsItemToJson(
  ExchangePromoteRequestOptionsItem instance,
) => <String, dynamic>{
  'label': ?instance.label,
  'position': ?ExchangePromoteRequestOptionsItem._write_position(
    instance.position,
  ),
  'sub': ?instance.sub,
};
