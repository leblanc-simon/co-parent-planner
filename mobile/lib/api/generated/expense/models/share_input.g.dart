// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareInput _$ShareInputFromJson(Map<String, dynamic> json) => ShareInput(
  membershipId: json['membershipId'] as String?,
  shareType: json['shareType'] as String?,
  value: ShareInput._read_value(json['value']),
  additionalProperties: ShareInput._extras(json, 'additionalProperties') == null
      ? const {}
      : ShareInput._readExtras(
          ShareInput._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$ShareInputToJson(ShareInput instance) =>
    <String, dynamic>{
      'membershipId': ?instance.membershipId,
      'shareType': ?instance.shareType,
      'value': ?ShareInput._write_value(instance.value),
    };
