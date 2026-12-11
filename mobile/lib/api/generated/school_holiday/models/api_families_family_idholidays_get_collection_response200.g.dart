// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_family_idholidays_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesFamilyIdholidaysGetCollectionResponse200
_$ApiFamiliesFamilyIdholidaysGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesFamilyIdholidaysGetCollectionResponse200(
    totalItems:
        ApiFamiliesFamilyIdholidaysGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => SchoolHolidayJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesFamilyIdholidaysGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesFamilyIdholidaysGetCollectionResponse200._readExtras(
            ApiFamiliesFamilyIdholidaysGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$ApiFamiliesFamilyIdholidaysGetCollectionResponse200ToJson(
  ApiFamiliesFamilyIdholidaysGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiFamiliesFamilyIdholidaysGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
