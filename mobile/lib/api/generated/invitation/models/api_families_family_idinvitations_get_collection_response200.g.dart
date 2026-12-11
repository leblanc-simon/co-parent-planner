// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_families_family_idinvitations_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiFamiliesFamilyIdinvitationsGetCollectionResponse200
_$ApiFamiliesFamilyIdinvitationsGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiFamiliesFamilyIdinvitationsGetCollectionResponse200(
    totalItems:
        ApiFamiliesFamilyIdinvitationsGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => InvitationJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiFamiliesFamilyIdinvitationsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiFamiliesFamilyIdinvitationsGetCollectionResponse200._readExtras(
            ApiFamiliesFamilyIdinvitationsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic>
_$ApiFamiliesFamilyIdinvitationsGetCollectionResponse200ToJson(
  ApiFamiliesFamilyIdinvitationsGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiFamiliesFamilyIdinvitationsGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
