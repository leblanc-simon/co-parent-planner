// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_promote_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangePromoteRequest _$ExchangePromoteRequestFromJson(
  Map<String, dynamic> json,
) => ExchangePromoteRequest(
  type: json['type'] as String?,
  title: json['title'] as String?,
  deadline: json['deadline'] as String?,
  concernedStart: json['concernedStart'] as String?,
  concernedEnd: json['concernedEnd'] as String?,
  assigneeMembershipId: json['assigneeMembershipId'] as String?,
  remindOn: json['remindOn'] as String?,
  options: (json['options'] as List<dynamic>?)
      ?.map(
        (e) => ExchangePromoteRequestOptionsItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
  additionalProperties:
      ExchangePromoteRequest._extras(json, 'additionalProperties') == null
      ? const {}
      : ExchangePromoteRequest._readExtras(
          ExchangePromoteRequest._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$ExchangePromoteRequestToJson(
  ExchangePromoteRequest instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'title': ?instance.title,
  'deadline': ?instance.deadline,
  'concernedStart': ?instance.concernedStart,
  'concernedEnd': ?instance.concernedEnd,
  'assigneeMembershipId': ?instance.assigneeMembershipId,
  'remindOn': ?instance.remindOn,
  'options': ?instance.options?.map((e) => e.toJson()).toList(),
};
