// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_me_write_json_merge_patch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeMeWriteJsonMergePatch _$MeMeWriteJsonMergePatchFromJson(
  Map<String, dynamic> json,
) => MeMeWriteJsonMergePatch(
  locale: json['locale'] as String?,
  fullName: json['fullName'] as String?,
  phone: json['phone'] as String?,
  additionalProperties:
      MeMeWriteJsonMergePatch._extras(json, 'additionalProperties') == null
      ? const {}
      : MeMeWriteJsonMergePatch._readExtras(
          MeMeWriteJsonMergePatch._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$MeMeWriteJsonMergePatchToJson(
  MeMeWriteJsonMergePatch instance,
) => <String, dynamic>{
  'locale': ?instance.locale,
  'fullName': ?instance.fullName,
  'phone': ?instance.phone,
};
