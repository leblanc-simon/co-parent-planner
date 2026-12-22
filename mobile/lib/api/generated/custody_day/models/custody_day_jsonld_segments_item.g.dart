// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_day_jsonld_segments_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyDayJsonldSegmentsItem _$CustodyDayJsonldSegmentsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['from', 'parent', 'source', 'to'],
    requiredKeys: const ['from', 'parent', 'source', 'to'],
    disallowNullValues: const ['from', 'source', 'to'],
  );
  return CustodyDayJsonldSegmentsItem(
    from: json['from'] as String,
    parent: json['parent'] as String?,
    source: json['source'] as String,
    to: json['to'] as String,
  );
}

Map<String, dynamic> _$CustodyDayJsonldSegmentsItemToJson(
  CustodyDayJsonldSegmentsItem instance,
) => <String, dynamic>{
  'from': instance.from,
  'parent': instance.parent,
  'source': instance.source,
  'to': instance.to,
};
