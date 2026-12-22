// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_create_exchange_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeCreateExchangeRequest _$ExchangeCreateExchangeRequestFromJson(
  Map<String, dynamic> json,
) => ExchangeCreateExchangeRequest(
  nature: json['nature'] as String?,
  type: json['type'] as String?,
  title: json['title'] as String?,
  body: json['body'] as String?,
  childId: json['childId'] as String?,
  deadline: json['deadline'] as String?,
  concernedStart: json['concernedStart'] as String?,
  concernedEnd: json['concernedEnd'] as String?,
  assigneeMembershipId: json['assigneeMembershipId'] as String?,
  remindOn: json['remindOn'] as String?,
  options: (json['options'] as List<dynamic>?)
      ?.map(
        (e) => ExchangeCreateExchangeRequestOptionsItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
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
  'nature': ?instance.nature,
  'type': ?instance.type,
  'title': ?instance.title,
  'body': ?instance.body,
  'childId': ?instance.childId,
  'deadline': ?instance.deadline,
  'concernedStart': ?instance.concernedStart,
  'concernedEnd': ?instance.concernedEnd,
  'assigneeMembershipId': ?instance.assigneeMembershipId,
  'remindOn': ?instance.remindOn,
  'options': ?instance.options?.map((e) => e.toJson()).toList(),
};
