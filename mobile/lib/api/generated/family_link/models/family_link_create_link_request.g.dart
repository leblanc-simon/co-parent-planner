// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_link_create_link_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyLinkCreateLinkRequest _$FamilyLinkCreateLinkRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, requiredKeys: const ['linkedFamilyId']);
  return FamilyLinkCreateLinkRequest(
    linkedFamilyId: json['linkedFamilyId'] as String?,
    additionalProperties:
        FamilyLinkCreateLinkRequest._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : FamilyLinkCreateLinkRequest._readExtras(
            FamilyLinkCreateLinkRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FamilyLinkCreateLinkRequestToJson(
  FamilyLinkCreateLinkRequest instance,
) => <String, dynamic>{'linkedFamilyId': instance.linkedFamilyId};
