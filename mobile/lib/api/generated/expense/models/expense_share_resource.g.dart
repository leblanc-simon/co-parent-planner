// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_share_resource.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseShareResource _$ExpenseShareResourceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'membershipId',
      'memberName',
      'shareType',
      'value',
      'effectiveCents',
    ],
  );
  return ExpenseShareResource(
    membershipId:
        ExpenseShareResource._presentValue(json, 'membershipId') == null
        ? ""
        : ExpenseShareResource._read_membershipId(
            ExpenseShareResource._presentValue(json, 'membershipId') as Object,
          ),
    memberName: ExpenseShareResource._presentValue(json, 'memberName') == null
        ? ""
        : ExpenseShareResource._read_memberName(
            ExpenseShareResource._presentValue(json, 'memberName') as Object,
          ),
    shareType: ExpenseShareResource._presentValue(json, 'shareType') == null
        ? ""
        : ExpenseShareResource._read_shareType(
            ExpenseShareResource._presentValue(json, 'shareType') as Object,
          ),
    value: ExpenseShareResource._presentValue(json, 'value') == null
        ? 0
        : ExpenseShareResource._read_value(
            ExpenseShareResource._presentValue(json, 'value') as Object,
          ),
    effectiveCents:
        ExpenseShareResource._presentValue(json, 'effectiveCents') == null
        ? 0
        : ExpenseShareResource._read_effectiveCents(
            ExpenseShareResource._presentValue(json, 'effectiveCents')
                as Object,
          ),
    additionalProperties:
        ExpenseShareResource._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseShareResource._readExtras(
            ExpenseShareResource._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseShareResourceToJson(
  ExpenseShareResource instance,
) => <String, dynamic>{
  'membershipId': ?ExpenseShareResource._write_membershipId(
    instance.membershipId,
  ),
  'memberName': ?ExpenseShareResource._write_memberName(instance.memberName),
  'shareType': ?ExpenseShareResource._write_shareType(instance.shareType),
  'value': ?ExpenseShareResource._write_value(instance.value),
  'effectiveCents': ?ExpenseShareResource._write_effectiveCents(
    instance.effectiveCents,
  ),
};
