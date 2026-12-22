// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FamilyLink _$FamilyLinkFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'status',
      'otherFamilyId',
      'otherFamilyName',
      'initiatedByMe',
      'overlayAvailable',
    ],
  );
  return FamilyLink(
    id: FamilyLink._presentValue(json, 'id') == null
        ? ""
        : FamilyLink._read_id(FamilyLink._presentValue(json, 'id') as Object),
    status: FamilyLink._presentValue(json, 'status') == null
        ? ""
        : FamilyLink._read_status(
            FamilyLink._presentValue(json, 'status') as Object,
          ),
    otherFamilyId: FamilyLink._presentValue(json, 'otherFamilyId') == null
        ? ""
        : FamilyLink._read_otherFamilyId(
            FamilyLink._presentValue(json, 'otherFamilyId') as Object,
          ),
    otherFamilyName: FamilyLink._presentValue(json, 'otherFamilyName') == null
        ? ""
        : FamilyLink._read_otherFamilyName(
            FamilyLink._presentValue(json, 'otherFamilyName') as Object,
          ),
    initiatedByMe: FamilyLink._presentValue(json, 'initiatedByMe') == null
        ? false
        : FamilyLink._read_initiatedByMe(
            FamilyLink._presentValue(json, 'initiatedByMe') as Object,
          ),
    overlayAvailable: FamilyLink._presentValue(json, 'overlayAvailable') == null
        ? false
        : FamilyLink._read_overlayAvailable(
            FamilyLink._presentValue(json, 'overlayAvailable') as Object,
          ),
    additionalProperties:
        FamilyLink._extras(json, 'additionalProperties') == null
        ? const {}
        : FamilyLink._readExtras(
            FamilyLink._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FamilyLinkToJson(FamilyLink instance) =>
    <String, dynamic>{
      'id': ?FamilyLink._write_id(instance.id),
      'status': ?FamilyLink._write_status(instance.status),
      'otherFamilyId': ?FamilyLink._write_otherFamilyId(instance.otherFamilyId),
      'otherFamilyName': ?FamilyLink._write_otherFamilyName(
        instance.otherFamilyName,
      ),
      'initiatedByMe': ?FamilyLink._write_initiatedByMe(instance.initiatedByMe),
      'overlayAvailable': ?FamilyLink._write_overlayAvailable(
        instance.overlayAvailable,
      ),
    };
