// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefreshRequest _$RefreshRequestFromJson(Map<String, dynamic> json) =>
    RefreshRequest(
      refreshToken: json['refreshToken'] as String?,
      additionalProperties:
          RefreshRequest._extras(json, 'additionalProperties') == null
          ? const {}
          : RefreshRequest._readExtras(
              RefreshRequest._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$RefreshRequestToJson(RefreshRequest instance) =>
    <String, dynamic>{'refreshToken': ?instance.refreshToken};
