// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Expense _$ExpenseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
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
  return Expense(
    id: Expense._presentValue(json, 'id') == null
        ? ""
        : Expense._read_id(Expense._presentValue(json, 'id') as Object),
    title: Expense._presentValue(json, 'title') == null
        ? ""
        : Expense._read_title(Expense._presentValue(json, 'title') as Object),
    category: Expense._presentValue(json, 'category') == null
        ? ""
        : Expense._read_category(
            Expense._presentValue(json, 'category') as Object,
          ),
    payerMembershipId: json['payerMembershipId'] as String?,
    payerName: Expense._presentValue(json, 'payerName') == null
        ? ""
        : Expense._read_payerName(
            Expense._presentValue(json, 'payerName') as Object,
          ),
    amountCents: Expense._presentValue(json, 'amountCents') == null
        ? 0
        : Expense._read_amountCents(
            Expense._presentValue(json, 'amountCents') as Object,
          ),
    currency: Expense._presentValue(json, 'currency') == null
        ? "EUR"
        : Expense._read_currency(
            Expense._presentValue(json, 'currency') as Object,
          ),
    expenseDate: Expense._presentValue(json, 'expenseDate') == null
        ? ""
        : Expense._read_expenseDate(
            Expense._presentValue(json, 'expenseDate') as Object,
          ),
    settled: Expense._presentValue(json, 'settled') == null
        ? false
        : Expense._read_settled(
            Expense._presentValue(json, 'settled') as Object,
          ),
    childIds: (json['childIds'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    shares: (json['shares'] as List<dynamic>?)
        ?.map((e) => ExpenseShareResource.fromJson(e as Map<String, dynamic>))
        .toList(),
    reminderSentAt: json['reminderSentAt'] as String?,
    reminderAvailableAt: json['reminderAvailableAt'] as String?,
    additionalProperties: Expense._extras(json, 'additionalProperties') == null
        ? const {}
        : Expense._readExtras(Expense._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ExpenseToJson(Expense instance) => <String, dynamic>{
  'id': ?Expense._write_id(instance.id),
  'title': ?Expense._write_title(instance.title),
  'category': ?Expense._write_category(instance.category),
  'payerMembershipId': ?instance.payerMembershipId,
  'payerName': ?Expense._write_payerName(instance.payerName),
  'amountCents': ?Expense._write_amountCents(instance.amountCents),
  'currency': ?Expense._write_currency(instance.currency),
  'expenseDate': ?Expense._write_expenseDate(instance.expenseDate),
  'settled': ?Expense._write_settled(instance.settled),
  'childIds': ?instance.childIds,
  'shares': ?instance.shares?.map((e) => e.toJson()).toList(),
  'reminderSentAt': ?instance.reminderSentAt,
  'reminderAvailableAt': ?instance.reminderAvailableAt,
};
