// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_decide_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeDecideRequest _$ExchangeDecideRequestFromJson(
  Map<String, dynamic> json,
) => ExchangeDecideRequest(
  optionId: json['optionId'] as String?,
  additionalProperties:
      ExchangeDecideRequest._extras(json, 'additionalProperties') == null
      ? const {}
      : ExchangeDecideRequest._readExtras(
          ExchangeDecideRequest._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$ExchangeDecideRequestToJson(
  ExchangeDecideRequest instance,
) => <String, dynamic>{'optionId': ?instance.optionId};
