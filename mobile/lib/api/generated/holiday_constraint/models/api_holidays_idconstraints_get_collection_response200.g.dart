// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_holidays_idconstraints_get_collection_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiHolidaysIdconstraintsGetCollectionResponse200
_$ApiHolidaysIdconstraintsGetCollectionResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['member'],
    disallowNullValues: const ['totalItems', 'search', 'member'],
  );
  return ApiHolidaysIdconstraintsGetCollectionResponse200(
    totalItems:
        ApiHolidaysIdconstraintsGetCollectionResponse200._read_totalItems(
          json['totalItems'],
        ),
    search: json['search'] == null
        ? null
        : HydraCollectionBaseSchemaSearch.fromJson(
            json['search'] as Map<String, dynamic>,
          ),
    member: (json['member'] as List<dynamic>)
        .map((e) => HolidayConstraintJsonld.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ApiHolidaysIdconstraintsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ApiHolidaysIdconstraintsGetCollectionResponse200._readExtras(
            ApiHolidaysIdconstraintsGetCollectionResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ApiHolidaysIdconstraintsGetCollectionResponse200ToJson(
  ApiHolidaysIdconstraintsGetCollectionResponse200 instance,
) => <String, dynamic>{
  'totalItems':
      ?ApiHolidaysIdconstraintsGetCollectionResponse200._write_totalItems(
        instance.totalItems,
      ),
  'search': ?instance.search?.toJson(),
  'member': instance.member.map((e) => e.toJson()).toList(),
};
