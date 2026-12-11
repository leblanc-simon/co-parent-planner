// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_share_resource_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseShareResourceJsonld _$ExpenseShareResourceJsonldFromJson(
  Map<String, dynamic> json,
) {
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
  return ExpenseShareResourceJsonld(
    membershipId:
        ExpenseShareResourceJsonld._presentValue(json, 'membershipId') == null
        ? ""
        : ExpenseShareResourceJsonld._read_membershipId(
            ExpenseShareResourceJsonld._presentValue(json, 'membershipId')
                as Object,
          ),
    memberName:
        ExpenseShareResourceJsonld._presentValue(json, 'memberName') == null
        ? ""
        : ExpenseShareResourceJsonld._read_memberName(
            ExpenseShareResourceJsonld._presentValue(json, 'memberName')
                as Object,
          ),
    shareType:
        ExpenseShareResourceJsonld._presentValue(json, 'shareType') == null
        ? ""
        : ExpenseShareResourceJsonld._read_shareType(
            ExpenseShareResourceJsonld._presentValue(json, 'shareType')
                as Object,
          ),
    value: ExpenseShareResourceJsonld._presentValue(json, 'value') == null
        ? 0
        : ExpenseShareResourceJsonld._read_value(
            ExpenseShareResourceJsonld._presentValue(json, 'value') as Object,
          ),
    effectiveCents:
        ExpenseShareResourceJsonld._presentValue(json, 'effectiveCents') == null
        ? 0
        : ExpenseShareResourceJsonld._read_effectiveCents(
            ExpenseShareResourceJsonld._presentValue(json, 'effectiveCents')
                as Object,
          ),
    additionalProperties:
        ExpenseShareResourceJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseShareResourceJsonld._readExtras(
            ExpenseShareResourceJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseShareResourceJsonldToJson(
  ExpenseShareResourceJsonld instance,
) => <String, dynamic>{
  'membershipId': ?ExpenseShareResourceJsonld._write_membershipId(
    instance.membershipId,
  ),
  'memberName': ?ExpenseShareResourceJsonld._write_memberName(
    instance.memberName,
  ),
  'shareType': ?ExpenseShareResourceJsonld._write_shareType(instance.shareType),
  'value': ?ExpenseShareResourceJsonld._write_value(instance.value),
  'effectiveCents': ?ExpenseShareResourceJsonld._write_effectiveCents(
    instance.effectiveCents,
  ),
};
