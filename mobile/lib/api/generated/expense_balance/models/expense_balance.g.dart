// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_balance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseBalance _$ExpenseBalanceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'familyId',
      'net',
      'debtorName',
      'creditorName',
      'amountCents',
      'balanced',
      'totalCents',
      'settledCents',
      'unsettledCents',
      'expenseCount',
      'byCategory',
      'excludedFromBalanceCount',
    ],
  );
  return ExpenseBalance(
    familyId: ExpenseBalance._presentValue(json, 'familyId') == null
        ? ""
        : ExpenseBalance._read_familyId(
            ExpenseBalance._presentValue(json, 'familyId') as Object,
          ),
    net: (json['net'] as List<dynamic>?)
        ?.map((e) => ExpenseNetResource.fromJson(e as Map<String, dynamic>))
        .toList(),
    debtorMembershipId: json['debtorMembershipId'] as String?,
    debtorName: ExpenseBalance._presentValue(json, 'debtorName') == null
        ? ""
        : ExpenseBalance._read_debtorName(
            ExpenseBalance._presentValue(json, 'debtorName') as Object,
          ),
    creditorMembershipId: json['creditorMembershipId'] as String?,
    creditorName: ExpenseBalance._presentValue(json, 'creditorName') == null
        ? ""
        : ExpenseBalance._read_creditorName(
            ExpenseBalance._presentValue(json, 'creditorName') as Object,
          ),
    amountCents: ExpenseBalance._presentValue(json, 'amountCents') == null
        ? 0
        : ExpenseBalance._read_amountCents(
            ExpenseBalance._presentValue(json, 'amountCents') as Object,
          ),
    balanced: ExpenseBalance._presentValue(json, 'balanced') == null
        ? true
        : ExpenseBalance._read_balanced(
            ExpenseBalance._presentValue(json, 'balanced') as Object,
          ),
    totalCents: ExpenseBalance._presentValue(json, 'totalCents') == null
        ? 0
        : ExpenseBalance._read_totalCents(
            ExpenseBalance._presentValue(json, 'totalCents') as Object,
          ),
    settledCents: ExpenseBalance._presentValue(json, 'settledCents') == null
        ? 0
        : ExpenseBalance._read_settledCents(
            ExpenseBalance._presentValue(json, 'settledCents') as Object,
          ),
    unsettledCents: ExpenseBalance._presentValue(json, 'unsettledCents') == null
        ? 0
        : ExpenseBalance._read_unsettledCents(
            ExpenseBalance._presentValue(json, 'unsettledCents') as Object,
          ),
    expenseCount: ExpenseBalance._presentValue(json, 'expenseCount') == null
        ? 0
        : ExpenseBalance._read_expenseCount(
            ExpenseBalance._presentValue(json, 'expenseCount') as Object,
          ),
    byCategory: (json['byCategory'] as List<dynamic>?)
        ?.map(
          (e) =>
              ExpenseCategoryTotalResource.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    excludedFromBalanceCount:
        ExpenseBalance._presentValue(json, 'excludedFromBalanceCount') == null
        ? 0
        : ExpenseBalance._read_excludedFromBalanceCount(
            ExpenseBalance._presentValue(json, 'excludedFromBalanceCount')
                as Object,
          ),
    additionalProperties:
        ExpenseBalance._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseBalance._readExtras(
            ExpenseBalance._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseBalanceToJson(
  ExpenseBalance instance,
) => <String, dynamic>{
  'familyId': ?ExpenseBalance._write_familyId(instance.familyId),
  'net': ?instance.net?.map((e) => e.toJson()).toList(),
  'debtorMembershipId': ?instance.debtorMembershipId,
  'debtorName': ?ExpenseBalance._write_debtorName(instance.debtorName),
  'creditorMembershipId': ?instance.creditorMembershipId,
  'creditorName': ?ExpenseBalance._write_creditorName(instance.creditorName),
  'amountCents': ?ExpenseBalance._write_amountCents(instance.amountCents),
  'balanced': ?ExpenseBalance._write_balanced(instance.balanced),
  'totalCents': ?ExpenseBalance._write_totalCents(instance.totalCents),
  'settledCents': ?ExpenseBalance._write_settledCents(instance.settledCents),
  'unsettledCents': ?ExpenseBalance._write_unsettledCents(
    instance.unsettledCents,
  ),
  'expenseCount': ?ExpenseBalance._write_expenseCount(instance.expenseCount),
  'byCategory': ?instance.byCategory?.map((e) => e.toJson()).toList(),
  'excludedFromBalanceCount': ?ExpenseBalance._write_excludedFromBalanceCount(
    instance.excludedFromBalanceCount,
  ),
};
