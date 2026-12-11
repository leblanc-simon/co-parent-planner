// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accept_invitation_request_family_resource.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AcceptInvitationRequestFamilyResource
_$AcceptInvitationRequestFamilyResourceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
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
  return AcceptInvitationRequestFamilyResource(
    id: AcceptInvitationRequestFamilyResource._presentValue(json, 'id') == null
        ? ""
        : AcceptInvitationRequestFamilyResource._read_id(
            AcceptInvitationRequestFamilyResource._presentValue(json, 'id')
                as Object,
          ),
    name:
        AcceptInvitationRequestFamilyResource._presentValue(json, 'name') ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResource._read_name(
            AcceptInvitationRequestFamilyResource._presentValue(json, 'name')
                as Object,
          ),
    type:
        AcceptInvitationRequestFamilyResource._presentValue(json, 'type') ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResource._read_type(
            AcceptInvitationRequestFamilyResource._presentValue(json, 'type')
                as Object,
          ),
    timezone:
        AcceptInvitationRequestFamilyResource._presentValue(json, 'timezone') ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResource._read_timezone(
            AcceptInvitationRequestFamilyResource._presentValue(
              json,
              'timezone',
            ) as Object,
          ),
    schoolZone: json['schoolZone'] as String?,
    academy: json['academy'] as String?,
    expensesEnabled:
        AcceptInvitationRequestFamilyResource._presentValue(
              json,
              'expensesEnabled',
            ) ==
            null
        ? false
        : AcceptInvitationRequestFamilyResource._read_expensesEnabled(
            AcceptInvitationRequestFamilyResource._presentValue(
              json,
              'expensesEnabled',
            ) as Object,
          ),
    hasCustody:
        AcceptInvitationRequestFamilyResource._presentValue(
              json,
              'hasCustody',
            ) ==
            null
        ? false
        : AcceptInvitationRequestFamilyResource._read_hasCustody(
            AcceptInvitationRequestFamilyResource._presentValue(
              json,
              'hasCustody',
            ) as Object,
          ),
    handoverWeekday:
        AcceptInvitationRequestFamilyResource._read_handoverWeekday(
          json['handoverWeekday'],
        ),
    handoverTime: json['handoverTime'] as String?,
    role:
        AcceptInvitationRequestFamilyResource._presentValue(json, 'role') ==
            null
        ? ""
        : AcceptInvitationRequestFamilyResource._read_role(
            AcceptInvitationRequestFamilyResource._presentValue(json, 'role')
                as Object,
          ),
    isAdmin:
        AcceptInvitationRequestFamilyResource._presentValue(json, 'isAdmin') ==
            null
        ? false
        : AcceptInvitationRequestFamilyResource._read_isAdmin(
            AcceptInvitationRequestFamilyResource._presentValue(json, 'isAdmin')
                as Object,
          ),
    additionalProperties:
        AcceptInvitationRequestFamilyResource._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : AcceptInvitationRequestFamilyResource._readExtras(
            AcceptInvitationRequestFamilyResource._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$AcceptInvitationRequestFamilyResourceToJson(
  AcceptInvitationRequestFamilyResource instance,
) => <String, dynamic>{
  'id': ?AcceptInvitationRequestFamilyResource._write_id(instance.id),
  'name': ?AcceptInvitationRequestFamilyResource._write_name(instance.name),
  'type': ?AcceptInvitationRequestFamilyResource._write_type(instance.type),
  'timezone': ?AcceptInvitationRequestFamilyResource._write_timezone(
    instance.timezone,
  ),
  'schoolZone': ?instance.schoolZone,
  'academy': ?instance.academy,
  'expensesEnabled':
      ?AcceptInvitationRequestFamilyResource._write_expensesEnabled(
        instance.expensesEnabled,
      ),
  'hasCustody': ?AcceptInvitationRequestFamilyResource._write_hasCustody(
    instance.hasCustody,
  ),
  'handoverWeekday':
      ?AcceptInvitationRequestFamilyResource._write_handoverWeekday(
        instance.handoverWeekday,
      ),
  'handoverTime': ?instance.handoverTime,
  'role': ?AcceptInvitationRequestFamilyResource._write_role(instance.role),
  'isAdmin': ?AcceptInvitationRequestFamilyResource._write_isAdmin(
    instance.isAdmin,
  ),
};
