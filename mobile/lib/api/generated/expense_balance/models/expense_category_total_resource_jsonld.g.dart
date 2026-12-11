// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_total_resource_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryTotalResourceJsonld _$ExpenseCategoryTotalResourceJsonldFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const ['category', 'amountCents', 'count', 'percent'],
  );
  return ExpenseCategoryTotalResourceJsonld(
    category:
        ExpenseCategoryTotalResourceJsonld._presentValue(json, 'category') ==
            null
        ? ""
        : ExpenseCategoryTotalResourceJsonld._read_category(
            ExpenseCategoryTotalResourceJsonld._presentValue(json, 'category')
                as Object,
          ),
    amountCents:
        ExpenseCategoryTotalResourceJsonld._presentValue(json, 'amountCents') ==
            null
        ? 0
        : ExpenseCategoryTotalResourceJsonld._read_amountCents(
            ExpenseCategoryTotalResourceJsonld._presentValue(
              json,
              'amountCents',
            ) as Object,
          ),
    count:
        ExpenseCategoryTotalResourceJsonld._presentValue(json, 'count') == null
        ? 0
        : ExpenseCategoryTotalResourceJsonld._read_count(
            ExpenseCategoryTotalResourceJsonld._presentValue(json, 'count')
                as Object,
          ),
    percent:
        ExpenseCategoryTotalResourceJsonld._presentValue(json, 'percent') ==
            null
        ? 0
        : ExpenseCategoryTotalResourceJsonld._read_percent(
            ExpenseCategoryTotalResourceJsonld._presentValue(json, 'percent')
                as Object,
          ),
    additionalProperties:
        ExpenseCategoryTotalResourceJsonld._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ExpenseCategoryTotalResourceJsonld._readExtras(
            ExpenseCategoryTotalResourceJsonld._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ExpenseCategoryTotalResourceJsonldToJson(
  ExpenseCategoryTotalResourceJsonld instance,
) => <String, dynamic>{
  'category': ?ExpenseCategoryTotalResourceJsonld._write_category(
    instance.category,
  ),
  'amountCents': ?ExpenseCategoryTotalResourceJsonld._write_amountCents(
    instance.amountCents,
  ),
  'count': ?ExpenseCategoryTotalResourceJsonld._write_count(instance.count),
  'percent': ?ExpenseCategoryTotalResourceJsonld._write_percent(
    instance.percent,
  ),
};
