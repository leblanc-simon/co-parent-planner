// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_net_resource_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseNetResourceJsonld _$ExpenseNetResourceJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const ['membershipId', 'memberName', 'netCents'],
  );
  return ExpenseNetResourceJsonld(
    membershipId:
        ExpenseNetResourceJsonld._presentValue(json, 'membershipId') == null
        ? ""
        : ExpenseNetResourceJsonld._read_membershipId(
            ExpenseNetResourceJsonld._presentValue(json, 'membershipId')
                as Object,
          ),
    memberName:
        ExpenseNetResourceJsonld._presentValue(json, 'memberName') == null
        ? ""
        : ExpenseNetResourceJsonld._read_memberName(
            ExpenseNetResourceJsonld._presentValue(json, 'memberName')
                as Object,
          ),
    netCents: ExpenseNetResourceJsonld._presentValue(json, 'netCents') == null
        ? 0
        : ExpenseNetResourceJsonld._read_netCents(
            ExpenseNetResourceJsonld._presentValue(json, 'netCents') as Object,
          ),
    additionalProperties:
        ExpenseNetResourceJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseNetResourceJsonld._readExtras(
            ExpenseNetResourceJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseNetResourceJsonldToJson(
  ExpenseNetResourceJsonld instance,
) => <String, dynamic>{
  'membershipId': ?ExpenseNetResourceJsonld._write_membershipId(
    instance.membershipId,
  ),
  'memberName': ?ExpenseNetResourceJsonld._write_memberName(
    instance.memberName,
  ),
  'netCents': ?ExpenseNetResourceJsonld._write_netCents(instance.netCents),
};
