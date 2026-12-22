// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_create_exchange_request_options_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeCreateExchangeRequestOptionsItem
_$ExchangeCreateExchangeRequestOptionsItemFromJson(Map<String, dynamic> json) {
  $checkKeys(json, allowedKeys: const ['label', 'position', 'sub']);
  return ExchangeCreateExchangeRequestOptionsItem(
    label: json['label'] as String?,
    position: ExchangeCreateExchangeRequestOptionsItem._read_position(
      json['position'],
    ),
    sub: json['sub'] as String?,
  );
}

Map<String, dynamic> _$ExchangeCreateExchangeRequestOptionsItemToJson(
  ExchangeCreateExchangeRequestOptionsItem instance,
) => <String, dynamic>{
  'label': ?instance.label,
  'position': ?ExchangeCreateExchangeRequestOptionsItem._write_position(
    instance.position,
  ),
  'sub': ?instance.sub,
};
