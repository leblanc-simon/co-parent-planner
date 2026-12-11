// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_family_idchildren_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesFamilyIdchildrenGetCollectionResponse200
_$ApiFamiliesFamilyIdchildrenGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesFamilyIdchildrenGetCollectionResponse200(
    totalItems:
        ApiFamiliesFamilyIdchildrenGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => ChildJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesFamilyIdchildrenGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesFamilyIdchildrenGetCollectionResponse200._readExtras(
            ApiFamiliesFamilyIdchildrenGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$ApiFamiliesFamilyIdchildrenGetCollectionResponse200ToJson(
  ApiFamiliesFamilyIdchildrenGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiFamiliesFamilyIdchildrenGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
