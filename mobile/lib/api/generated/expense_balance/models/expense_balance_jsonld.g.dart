// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_balance_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseBalanceJsonld _$ExpenseBalanceJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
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
  return ExpenseBalanceJsonld(
    context: !json.containsKey('@context')
        ? null
        : ExpenseBalanceJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    familyId: ExpenseBalanceJsonld._presentValue(json, 'familyId') == null
        ? ""
        : ExpenseBalanceJsonld._read_familyId(
            ExpenseBalanceJsonld._presentValue(json, 'familyId') as Object,
          ),
    net: (json['net'] as List<dynamic>?)
        ?.map(
          (e) => ExpenseNetResourceJsonld.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    debtorMembershipId: json['debtorMembershipId'] as String?,
    debtorName: ExpenseBalanceJsonld._presentValue(json, 'debtorName') == null
        ? ""
        : ExpenseBalanceJsonld._read_debtorName(
            ExpenseBalanceJsonld._presentValue(json, 'debtorName') as Object,
          ),
    creditorMembershipId: json['creditorMembershipId'] as String?,
    creditorName:
        ExpenseBalanceJsonld._presentValue(json, 'creditorName') == null
        ? ""
        : ExpenseBalanceJsonld._read_creditorName(
            ExpenseBalanceJsonld._presentValue(json, 'creditorName') as Object,
          ),
    amountCents: ExpenseBalanceJsonld._presentValue(json, 'amountCents') == null
        ? 0
        : ExpenseBalanceJsonld._read_amountCents(
            ExpenseBalanceJsonld._presentValue(json, 'amountCents') as Object,
          ),
    balanced: ExpenseBalanceJsonld._presentValue(json, 'balanced') == null
        ? true
        : ExpenseBalanceJsonld._read_balanced(
            ExpenseBalanceJsonld._presentValue(json, 'balanced') as Object,
          ),
    totalCents: ExpenseBalanceJsonld._presentValue(json, 'totalCents') == null
        ? 0
        : ExpenseBalanceJsonld._read_totalCents(
            ExpenseBalanceJsonld._presentValue(json, 'totalCents') as Object,
          ),
    settledCents:
        ExpenseBalanceJsonld._presentValue(json, 'settledCents') == null
        ? 0
        : ExpenseBalanceJsonld._read_settledCents(
            ExpenseBalanceJsonld._presentValue(json, 'settledCents') as Object,
          ),
    unsettledCents:
        ExpenseBalanceJsonld._presentValue(json, 'unsettledCents') == null
        ? 0
        : ExpenseBalanceJsonld._read_unsettledCents(
            ExpenseBalanceJsonld._presentValue(json, 'unsettledCents')
                as Object,
          ),
    expenseCount:
        ExpenseBalanceJsonld._presentValue(json, 'expenseCount') == null
        ? 0
        : ExpenseBalanceJsonld._read_expenseCount(
            ExpenseBalanceJsonld._presentValue(json, 'expenseCount') as Object,
          ),
    byCategory: (json['byCategory'] as List<dynamic>?)
        ?.map(
          (e) => ExpenseCategoryTotalResourceJsonld.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    excludedFromBalanceCount:
        ExpenseBalanceJsonld._presentValue(json, 'excludedFromBalanceCount') ==
            null
        ? 0
        : ExpenseBalanceJsonld._read_excludedFromBalanceCount(
            ExpenseBalanceJsonld._presentValue(json, 'excludedFromBalanceCount')
                as Object,
          ),
    additionalProperties:
        ExpenseBalanceJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseBalanceJsonld._readExtras(
            ExpenseBalanceJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseBalanceJsonldToJson(
  ExpenseBalanceJsonld instance,
) => <String, dynamic>{
  if (instance.context case final $value?)
    '@context': ExpenseBalanceJsonld._write_context($value),
  '@id': instance.id,
  '@type': instance.type,
  'familyId': ?ExpenseBalanceJsonld._write_familyId(instance.familyId),
  'net': ?instance.net?.map((e) => e.toJson()).toList(),
  'debtorMembershipId': ?instance.debtorMembershipId,
  'debtorName': ?ExpenseBalanceJsonld._write_debtorName(instance.debtorName),
  'creditorMembershipId': ?instance.creditorMembershipId,
  'creditorName': ?ExpenseBalanceJsonld._write_creditorName(
    instance.creditorName,
  ),
  'amountCents': ?ExpenseBalanceJsonld._write_amountCents(instance.amountCents),
  'balanced': ?ExpenseBalanceJsonld._write_balanced(instance.balanced),
  'totalCents': ?ExpenseBalanceJsonld._write_totalCents(instance.totalCents),
  'settledCents': ?ExpenseBalanceJsonld._write_settledCents(
    instance.settledCents,
  ),
  'unsettledCents': ?ExpenseBalanceJsonld._write_unsettledCents(
    instance.unsettledCents,
  ),
  'expenseCount': ?ExpenseBalanceJsonld._write_expenseCount(
    instance.expenseCount,
  ),
  'byCategory': ?instance.byCategory?.map((e) => e.toJson()).toList(),
  'excludedFromBalanceCount':
      ?ExpenseBalanceJsonld._write_excludedFromBalanceCount(
        instance.excludedFromBalanceCount,
      ),
};
