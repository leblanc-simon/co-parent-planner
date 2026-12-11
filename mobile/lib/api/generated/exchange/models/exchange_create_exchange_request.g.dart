// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_create_exchange_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeCreateExchangeRequest _$ExchangeCreateExchangeRequestFromJson(
  Map<String, dynamic> json,
) => ExchangeCreateExchangeRequest(
  type: json['type'] as String?,
  title: json['title'] as String?,
  body: json['body'] as String?,
  childId: json['childId'] as String?,
  deadline: json['deadline'] as String?,
  options: ExchangeCreateExchangeRequest._read_options(json['options']),
  additionalProperties:
      ExchangeCreateExchangeRequest._extras(json, 'additionalProperties') ==
          null
      ? const {}
      : ExchangeCreateExchangeRequest._readExtras(
          ExchangeCreateExchangeRequest._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$ExchangeCreateExchangeRequestToJson(
  ExchangeCreateExchangeRequest instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'title': ?instance.title,
  'body': ?instance.body,
  'childId': ?instance.childId,
  'deadline': ?instance.deadline,
  'options': ?ExchangeCreateExchangeRequest._write_options(instance.options),
};
