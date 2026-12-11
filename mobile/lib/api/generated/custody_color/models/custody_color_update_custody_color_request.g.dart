// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_color_update_custody_color_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyColorUpdateCustodyColorRequest
_$CustodyColorUpdateCustodyColorRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['targetMembershipId', 'palette'],
    disallowNullValues: const ['palette'],
  );
  return CustodyColorUpdateCustodyColorRequest(
    targetMembershipId: json['targetMembershipId'] as String?,
    palette: CustodyColorUpdateCustodyColorRequest._read_palette(
      json['palette'],
    ),
    additionalProperties:
        CustodyColorUpdateCustodyColorRequest._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : CustodyColorUpdateCustodyColorRequest._readExtras(
            CustodyColorUpdateCustodyColorRequest._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$CustodyColorUpdateCustodyColorRequestToJson(
  CustodyColorUpdateCustodyColorRequest instance,
) => <String, dynamic>{
  'targetMembershipId': instance.targetMembershipId,
  'palette': ?CustodyColorUpdateCustodyColorRequest._write_palette(
    instance.palette,
  ),
};
