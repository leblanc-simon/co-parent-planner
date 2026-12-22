// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_update_exchange_request_json_merge_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeUpdateExchangeRequestJsonMergePatch
_$ExchangeUpdateExchangeRequestJsonMergePatchFromJson(
  Map<String, dynamic> json,
) => ExchangeUpdateExchangeRequestJsonMergePatch(
  status: json['status'] as String?,
  decidedOptionId: json['decidedOptionId'] as String?,
  deadline: json['deadline'] as String?,
  concernedStart: json['concernedStart'] as String?,
  concernedEnd: json['concernedEnd'] as String?,
  assigneeMembershipId: json['assigneeMembershipId'] as String?,
  remindOn: json['remindOn'] as String?,
  body: json['body'] as String?,
  expectedVersion:
      ExchangeUpdateExchangeRequestJsonMergePatch._read_expectedVersion(
        json['expectedVersion'],
      ),
  additionalProperties:
      ExchangeUpdateExchangeRequestJsonMergePatch._extras(
            json,
            'additionalProperties',
          ) ==
          null
      ? const {}
      : ExchangeUpdateExchangeRequestJsonMergePatch._readExtras(
          ExchangeUpdateExchangeRequestJsonMergePatch._extras(
            json,
            'additionalProperties',
          ),
        ),
);

Map<String, dynamic> _$ExchangeUpdateExchangeRequestJsonMergePatchToJson(
  ExchangeUpdateExchangeRequestJsonMergePatch instance,
) => <String, dynamic>{
  'status': ?instance.status,
  'decidedOptionId': ?instance.decidedOptionId,
  'deadline': ?instance.deadline,
  'concernedStart': ?instance.concernedStart,
  'concernedEnd': ?instance.concernedEnd,
  'assigneeMembershipId': ?instance.assigneeMembershipId,
  'remindOn': ?instance.remindOn,
  'body': ?instance.body,
  'expectedVersion':
      ?ExchangeUpdateExchangeRequestJsonMergePatch._write_expectedVersion(
        instance.expectedVersion,
      ),
};
