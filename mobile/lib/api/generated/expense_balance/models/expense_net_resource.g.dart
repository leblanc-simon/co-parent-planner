// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_net_resource.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseNetResource _$ExpenseNetResourceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['membershipId', 'memberName', 'netCents'],
  );
  return ExpenseNetResource(
    membershipId: ExpenseNetResource._presentValue(json, 'membershipId') == null
        ? ""
        : ExpenseNetResource._read_membershipId(
            ExpenseNetResource._presentValue(json, 'membershipId') as Object,
          ),
    memberName: ExpenseNetResource._presentValue(json, 'memberName') == null
        ? ""
        : ExpenseNetResource._read_memberName(
            ExpenseNetResource._presentValue(json, 'memberName') as Object,
          ),
    netCents: ExpenseNetResource._presentValue(json, 'netCents') == null
        ? 0
        : ExpenseNetResource._read_netCents(
            ExpenseNetResource._presentValue(json, 'netCents') as Object,
          ),
    additionalProperties:
        ExpenseNetResource._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseNetResource._readExtras(
            ExpenseNetResource._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseNetResourceToJson(ExpenseNetResource instance) =>
    <String, dynamic>{
      'membershipId': ?ExpenseNetResource._write_membershipId(
        instance.membershipId,
      ),
      'memberName': ?ExpenseNetResource._write_memberName(instance.memberName),
      'netCents': ?ExpenseNetResource._write_netCents(instance.netCents),
    };
