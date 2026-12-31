// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_info_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildInfoItem _$ChildInfoItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['label', 'value'],
    requiredKeys: const ['label', 'value'],
    disallowNullValues: const ['label', 'value'],
  );
  return ChildInfoItem(
    label: json['label'] as String,
    value: json['value'] as String,
  );
}

Map<String, dynamic> _$ChildInfoItemToJson(ChildInfoItem instance) =>
    <String, dynamic>{'label': instance.label, 'value': instance.value};
