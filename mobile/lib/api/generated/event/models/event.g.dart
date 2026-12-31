// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Event _$EventFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'id',
      'title',
      'category',
      'wholeFamily',
      'childIds',
      'startsAt',
      'allDay',
      'isRecurring',
      'isOverride',
      'version',
      'source',
      'editable',
    ],
  );
  return Event(
    id: Event._presentValue(json, 'id') == null
        ? ""
        : Event._read_id(Event._presentValue(json, 'id') as Object),
    seriesId: json['seriesId'] as String?,
    title: Event._presentValue(json, 'title') == null
        ? ""
        : Event._read_title(Event._presentValue(json, 'title') as Object),
    category: Event._presentValue(json, 'category') == null
        ? ""
        : Event._read_category(Event._presentValue(json, 'category') as Object),
    responsibleMembershipId: json['responsibleMembershipId'] as String?,
    wholeFamily: Event._presentValue(json, 'wholeFamily') == null
        ? false
        : Event._read_wholeFamily(
            Event._presentValue(json, 'wholeFamily') as Object,
          ),
    childIds: (json['childIds'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    location: json['location'] as String?,
    description: json['description'] as String?,
    startsAt: Event._presentValue(json, 'startsAt') == null
        ? ""
        : Event._read_startsAt(Event._presentValue(json, 'startsAt') as Object),
    endsAt: json['endsAt'] as String?,
    allDay: Event._presentValue(json, 'allDay') == null
        ? false
        : Event._read_allDay(Event._presentValue(json, 'allDay') as Object),
    recurrenceDate: json['recurrenceDate'] as String?,
    isRecurring: Event._presentValue(json, 'isRecurring') == null
        ? false
        : Event._read_isRecurring(
            Event._presentValue(json, 'isRecurring') as Object,
          ),
    isOverride: Event._presentValue(json, 'isOverride') == null
        ? false
        : Event._read_isOverride(
            Event._presentValue(json, 'isOverride') as Object,
          ),
    version: Event._presentValue(json, 'version') == null
        ? 1
        : Event._read_version(Event._presentValue(json, 'version') as Object),
    recurrence: json['recurrence'] == null
        ? null
        : EventRecurrence.fromJson(json['recurrence'] as Map<String, dynamic>),
    source: Event._presentValue(json, 'source') == null
        ? "own"
        : Event._read_source(Event._presentValue(json, 'source') as Object),
    color: json['color'] as String?,
    editable: Event._presentValue(json, 'editable') == null
        ? true
        : Event._read_editable(Event._presentValue(json, 'editable') as Object),
    linkedFamilyId: json['linkedFamilyId'] as String?,
    additionalProperties: Event._extras(json, 'additionalProperties') == null
        ? const {}
        : Event._readExtras(Event._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$EventToJson(Event instance) => <String, dynamic>{
  'id': ?Event._write_id(instance.id),
  'seriesId': ?instance.seriesId,
  'title': ?Event._write_title(instance.title),
  'category': ?Event._write_category(instance.category),
  'responsibleMembershipId': ?instance.responsibleMembershipId,
  'wholeFamily': ?Event._write_wholeFamily(instance.wholeFamily),
  'childIds': ?instance.childIds,
  'location': ?instance.location,
  'description': ?instance.description,
  'startsAt': ?Event._write_startsAt(instance.startsAt),
  'endsAt': ?instance.endsAt,
  'allDay': ?Event._write_allDay(instance.allDay),
  'recurrenceDate': ?instance.recurrenceDate,
  'isRecurring': ?Event._write_isRecurring(instance.isRecurring),
  'isOverride': ?Event._write_isOverride(instance.isOverride),
  'version': ?Event._write_version(instance.version),
  'recurrence': ?instance.recurrence?.toJson(),
  'source': ?Event._write_source(instance.source),
  'color': ?instance.color,
  'editable': ?Event._write_editable(instance.editable),
  'linkedFamilyId': ?instance.linkedFamilyId,
};
