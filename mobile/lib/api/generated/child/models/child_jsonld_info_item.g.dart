// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_jsonld_info_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChildJsonldInfoItem _$ChildJsonldInfoItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['label', 'value'],
    requiredKeys: const ['label', 'value'],
    disallowNullValues: const ['label', 'value'],
  );
  return ChildJsonldInfoItem(
    label: json['label'] as String,
    value: json['value'] as String,
  );
}

Map<String, dynamic> _$ChildJsonldInfoItemToJson(
  ChildJsonldInfoItem instance,
) => <String, dynamic>{'label': instance.label, 'value': instance.value};
