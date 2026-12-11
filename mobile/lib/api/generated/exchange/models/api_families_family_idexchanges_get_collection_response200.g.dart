// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_family_idexchanges_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesFamilyIdexchangesGetCollectionResponse200
_$ApiFamiliesFamilyIdexchangesGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesFamilyIdexchangesGetCollectionResponse200(
    totalItems:
        ApiFamiliesFamilyIdexchangesGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => ExchangeJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesFamilyIdexchangesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesFamilyIdexchangesGetCollectionResponse200._readExtras(
            ApiFamiliesFamilyIdexchangesGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$ApiFamiliesFamilyIdexchangesGetCollectionResponse200ToJson(
  ApiFamiliesFamilyIdexchangesGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiFamiliesFamilyIdexchangesGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
