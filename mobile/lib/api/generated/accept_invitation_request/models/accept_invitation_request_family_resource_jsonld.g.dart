// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invitation_request_family_resource_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcceptInvitationRequestFamilyResourceJsonld
_$AcceptInvitationRequestFamilyResourceJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'name',
      'type',
      'timezone',
      'expensesEnabled',
      'hasCustody',
      'role',
      'isAdmin',
    ],
  );
  return AcceptInvitationRequestFamilyResourceJsonld(
    context: !json.containsKey('@context')
        ? null
        : AcceptInvitationRequestFamilyResourceJsonld._read_context(
            json['@context'],
          ),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(json, 'id') ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResourceJsonld._read_id2(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'id',
            ) as Object,
          ),
    name:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'name',
            ) ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResourceJsonld._read_name(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'name',
            ) as Object,
          ),
    type2:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'type',
            ) ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResourceJsonld._read_type2(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'type',
            ) as Object,
          ),
    timezone:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'timezone',
            ) ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResourceJsonld._read_timezone(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'timezone',
            ) as Object,
          ),
    schoolZone: json['schoolZone'] as String?,
    academy: json['academy'] as String?,
    expensesEnabled:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'expensesEnabled',
            ) ==
            null
        ? false
        : AcceptInvitationRequestFamilyResourceJsonld._read_expensesEnabled(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'expensesEnabled',
            ) as Object,
          ),
    hasCustody:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'hasCustody',
            ) ==
            null
        ? false
        : AcceptInvitationRequestFamilyResourceJsonld._read_hasCustody(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'hasCustody',
            ) as Object,
          ),
    handoverWeekday:
        AcceptInvitationRequestFamilyResourceJsonld._read_handoverWeekday(
          json['handoverWeekday'],
        ),
    handoverTime: json['handoverTime'] as String?,
    role:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'role',
            ) ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResourceJsonld._read_role(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'role',
            ) as Object,
          ),
    isAdmin:
        AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'isAdmin',
            ) ==
            null
        ? false
        : AcceptInvitationRequestFamilyResourceJsonld._read_isAdmin(
            AcceptInvitationRequestFamilyResourceJsonld._presentValue(
              json,
              'isAdmin',
            ) as Object,
          ),
    additionalProperties:
        AcceptInvitationRequestFamilyResourceJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : AcceptInvitationRequestFamilyResourceJsonld._readExtras(
            AcceptInvitationRequestFamilyResourceJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$AcceptInvitationRequestFamilyResourceJsonldToJson(
  AcceptInvitationRequestFamilyResourceJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': AcceptInvitationRequestFamilyResourceJsonld._write_context(
      $value,
    ),
  '@id': instance.id,
  '@type': instance.type,
  'id': ?AcceptInvitationRequestFamilyResourceJsonld._write_id2(instance.id2),
  'name': ?AcceptInvitationRequestFamilyResourceJsonld._write_name(
    instance.name,
  ),
  'type': ?AcceptInvitationRequestFamilyResourceJsonld._write_type2(
    instance.type2,
  ),
  'timezone': ?AcceptInvitationRequestFamilyResourceJsonld._write_timezone(
    instance.timezone,
  ),
  'schoolZone': ?instance.schoolZone,
  'academy': ?instance.academy,
  'expensesEnabled':
      ?AcceptInvitationRequestFamilyResourceJsonld._write_expensesEnabled(
        instance.expensesEnabled,
      ),
  'hasCustody': ?AcceptInvitationRequestFamilyResourceJsonld._write_hasCustody(
    instance.hasCustody,
  ),
  'handoverWeekday':
      ?AcceptInvitationRequestFamilyResourceJsonld._write_handoverWeekday(
        instance.handoverWeekday,
      ),
  'handoverTime': ?instance.handoverTime,
  'role': ?AcceptInvitationRequestFamilyResourceJsonld._write_role(
    instance.role,
  ),
  'isAdmin': ?AcceptInvitationRequestFamilyResourceJsonld._write_isAdmin(
    instance.isAdmin,
  ),
};
