// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_category_total_resource.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseCategoryTotalResource _$ExpenseCategoryTotalResourceFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const ['category', 'amountCents', 'count', 'percent'],
  );
  return ExpenseCategoryTotalResource(
    category:
        ExpenseCategoryTotalResource._presentValue(json, 'category') == null
        ? ""
        : ExpenseCategoryTotalResource._read_category(
            ExpenseCategoryTotalResource._presentValue(json, 'category')
                as Object,
          ),
    amountCents:
        ExpenseCategoryTotalResource._presentValue(json, 'amountCents') == null
        ? 0
        : ExpenseCategoryTotalResource._read_amountCents(
            ExpenseCategoryTotalResource._presentValue(json, 'amountCents')
                as Object,
          ),
    count: ExpenseCategoryTotalResource._presentValue(json, 'count') == null
        ? 0
        : ExpenseCategoryTotalResource._read_count(
            ExpenseCategoryTotalResource._presentValue(json, 'count') as Object,
          ),
    percent: ExpenseCategoryTotalResource._presentValue(json, 'percent') == null
        ? 0
        : ExpenseCategoryTotalResource._read_percent(
            ExpenseCategoryTotalResource._presentValue(json, 'percent')
                as Object,
          ),
    additionalProperties:
        ExpenseCategoryTotalResource._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ExpenseCategoryTotalResource._readExtras(
            ExpenseCategoryTotalResource._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExpenseCategoryTotalResourceToJson(
  ExpenseCategoryTotalResource instance,
) => <String, dynamic>{
  'category': ?ExpenseCategoryTotalResource._write_category(instance.category),
  'amountCents': ?ExpenseCategoryTotalResource._write_amountCents(
    instance.amountCents,
  ),
  'count': ?ExpenseCategoryTotalResource._write_count(instance.count),
  'percent': ?ExpenseCategoryTotalResource._write_percent(instance.percent),
};
