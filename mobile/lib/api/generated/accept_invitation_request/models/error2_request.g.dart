// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error2_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Error2$Request _$Error2$RequestFromJson(Map<String, dynamic> json) =>
    Error2$Request(
      status: Error2$Request._presentValue(json, 'status') == null
          ? 400
          : Error2$Request._read_status(
              Error2$Request._presentValue(json, 'status') as Object,
            ),
      additionalProperties:
          Error2$Request._extras(json, 'additionalProperties') == null
          ? const {}
          : Error2$Request._readExtras(
              Error2$Request._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$Error2$RequestToJson(Error2$Request instance) =>
    <String, dynamic>{'status': Error2$Request._write_status(instance.status)};
