// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_family_idcustodyexceptions_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200
_$ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200(
    totalItems:
        ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => CustodyExceptionJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200._readExtras(
            ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200ToJson(
  ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiFamiliesFamilyIdcustodyexceptionsGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
