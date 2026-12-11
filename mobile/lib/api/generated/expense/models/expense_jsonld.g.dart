// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseJsonld _$ExpenseJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
      'id',
      'title',
      'category',
      'payerName',
      'amountCents',
      'currency',
      'expenseDate',
      'settled',
      'childIds',
      'shares',
    ],
  );
  return ExpenseJsonld(
    context: !json.containsKey('@context')
        ? null
        : ExpenseJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: ExpenseJsonld._presentValue(json, 'id') == null
        ? ""
        : ExpenseJsonld._read_id2(
            ExpenseJsonld._presentValue(json, 'id') as Object,
          ),
    title: ExpenseJsonld._presentValue(json, 'title') == null
        ? ""
        : ExpenseJsonld._read_title(
            ExpenseJsonld._presentValue(json, 'title') as Object,
          ),
    category: ExpenseJsonld._presentValue(json, 'category') == null
        ? ""
        : ExpenseJsonld._read_category(
            ExpenseJsonld._presentValue(json, 'category') as Object,
          ),
    payerMembershipId: json['payerMembershipId'] as String?,
    payerName: ExpenseJsonld._presentValue(json, 'payerName') == null
        ? ""
        : ExpenseJsonld._read_payerName(
            ExpenseJsonld._presentValue(json, 'payerName') as Object,
          ),
    amountCents: ExpenseJsonld._presentValue(json, 'amountCents') == null
        ? 0
        : ExpenseJsonld._read_amountCents(
            ExpenseJsonld._presentValue(json, 'amountCents') as Object,
          ),
    currency: ExpenseJsonld._presentValue(json, 'currency') == null
        ? "EUR"
        : ExpenseJsonld._read_currency(
            ExpenseJsonld._presentValue(json, 'currency') as Object,
          ),
    expenseDate: ExpenseJsonld._presentValue(json, 'expenseDate') == null
        ? ""
        : ExpenseJsonld._read_expenseDate(
            ExpenseJsonld._presentValue(json, 'expenseDate') as Object,
          ),
    settled: ExpenseJsonld._presentValue(json, 'settled') == null
        ? false
        : ExpenseJsonld._read_settled(
            ExpenseJsonld._presentValue(json, 'settled') as Object,
          ),
    childIds: (json['childIds'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    shares: (json['shares'] as List<dynamic>?)
        ?.map(
          (e) => ExpenseShareResourceJsonld.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    reminderSentAt: json['reminderSentAt'] as String?,
    reminderAvailableAt: json['reminderAvailableAt'] as String?,
    additionalProperties:
        ExpenseJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : ExpenseJsonld._readExtras(
            ExpenseJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseJsonldToJson(ExpenseJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': ExpenseJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?ExpenseJsonld._write_id2(instance.id2),
      'title': ?ExpenseJsonld._write_title(instance.title),
      'category': ?ExpenseJsonld._write_category(instance.category),
      'payerMembershipId': ?instance.payerMembershipId,
      'payerName': ?ExpenseJsonld._write_payerName(instance.payerName),
      'amountCents': ?ExpenseJsonld._write_amountCents(instance.amountCents),
      'currency': ?ExpenseJsonld._write_currency(instance.currency),
      'expenseDate': ?ExpenseJsonld._write_expenseDate(instance.expenseDate),
      'settled': ?ExpenseJsonld._write_settled(instance.settled),
      'childIds': ?instance.childIds,
      'shares': ?instance.shares?.map((e) => e.toJson()).toList(),
      'reminderSentAt': ?instance.reminderSentAt,
      'reminderAvailableAt': ?instance.reminderAvailableAt,
    };
