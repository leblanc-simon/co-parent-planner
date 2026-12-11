// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_color.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyColor _$CustodyColorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'targetMembershipId',
      'palette',
      'border',
      'soft',
      'ink',
    ],
  );
  return CustodyColor(
    targetMembershipId:
        CustodyColor._presentValue(json, 'targetMembershipId') == null
        ? ""
        : CustodyColor._read_targetMembershipId(
            CustodyColor._presentValue(json, 'targetMembershipId') as Object,
          ),
    palette: CustodyColor._presentValue(json, 'palette') == null
        ? ""
        : CustodyColor._read_palette(
            CustodyColor._presentValue(json, 'palette') as Object,
          ),
    border: CustodyColor._presentValue(json, 'border') == null
        ? ""
        : CustodyColor._read_border(
            CustodyColor._presentValue(json, 'border') as Object,
          ),
    soft: CustodyColor._presentValue(json, 'soft') == null
        ? ""
        : CustodyColor._read_soft(
            CustodyColor._presentValue(json, 'soft') as Object,
          ),
    ink: CustodyColor._presentValue(json, 'ink') == null
        ? ""
        : CustodyColor._read_ink(
            CustodyColor._presentValue(json, 'ink') as Object,
          ),
    additionalProperties:
        CustodyColor._extras(json, 'additionalProperties') == null
        ? const {}
        : CustodyColor._readExtras(
            CustodyColor._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustodyColorToJson(CustodyColor instance) =>
    <String, dynamic>{
      'targetMembershipId': ?CustodyColor._write_targetMembershipId(
        instance.targetMembershipId,
      ),
      'palette': ?CustodyColor._write_palette(instance.palette),
      'border': ?CustodyColor._write_border(instance.border),
      'soft': ?CustodyColor._write_soft(instance.soft),
      'ink': ?CustodyColor._write_ink(instance.ink),
    };
