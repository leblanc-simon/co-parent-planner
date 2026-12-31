// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_jsonld.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventJsonld _$EventJsonldFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['@id', '@type'],
    disallowNullValues: const [
      '@id',
      '@type',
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
  return EventJsonld(
    context: !json.containsKey('@context')
        ? null
        : EventJsonld._read_context(json['@context']),
    id: json['@id'] as String,
    type: json['@type'] as String,
    id2: EventJsonld._presentValue(json, 'id') == null
        ? ""
        : EventJsonld._read_id2(
            EventJsonld._presentValue(json, 'id') as Object,
          ),
    seriesId: json['seriesId'] as String?,
    title: EventJsonld._presentValue(json, 'title') == null
        ? ""
        : EventJsonld._read_title(
            EventJsonld._presentValue(json, 'title') as Object,
          ),
    category: EventJsonld._presentValue(json, 'category') == null
        ? ""
        : EventJsonld._read_category(
            EventJsonld._presentValue(json, 'category') as Object,
          ),
    responsibleMembershipId: json['responsibleMembershipId'] as String?,
    wholeFamily: EventJsonld._presentValue(json, 'wholeFamily') == null
        ? false
        : EventJsonld._read_wholeFamily(
            EventJsonld._presentValue(json, 'wholeFamily') as Object,
          ),
    childIds: (json['childIds'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    location: json['location'] as String?,
    description: json['description'] as String?,
    startsAt: EventJsonld._presentValue(json, 'startsAt') == null
        ? ""
        : EventJsonld._read_startsAt(
            EventJsonld._presentValue(json, 'startsAt') as Object,
          ),
    endsAt: json['endsAt'] as String?,
    allDay: EventJsonld._presentValue(json, 'allDay') == null
        ? false
        : EventJsonld._read_allDay(
            EventJsonld._presentValue(json, 'allDay') as Object,
          ),
    recurrenceDate: json['recurrenceDate'] as String?,
    isRecurring: EventJsonld._presentValue(json, 'isRecurring') == null
        ? false
        : EventJsonld._read_isRecurring(
            EventJsonld._presentValue(json, 'isRecurring') as Object,
          ),
    isOverride: EventJsonld._presentValue(json, 'isOverride') == null
        ? false
        : EventJsonld._read_isOverride(
            EventJsonld._presentValue(json, 'isOverride') as Object,
          ),
    version: EventJsonld._presentValue(json, 'version') == null
        ? 1
        : EventJsonld._read_version(
            EventJsonld._presentValue(json, 'version') as Object,
          ),
    recurrence: json['recurrence'] == null
        ? null
        : EventJsonldRecurrence.fromJson(
            json['recurrence'] as Map<String, dynamic>,
          ),
    source: EventJsonld._presentValue(json, 'source') == null
        ? "own"
        : EventJsonld._read_source(
            EventJsonld._presentValue(json, 'source') as Object,
          ),
    color: json['color'] as String?,
    editable: EventJsonld._presentValue(json, 'editable') == null
        ? true
        : EventJsonld._read_editable(
            EventJsonld._presentValue(json, 'editable') as Object,
          ),
    linkedFamilyId: json['linkedFamilyId'] as String?,
    additionalProperties:
        EventJsonld._extras(json, 'additionalProperties') == null
        ? const {}
        : EventJsonld._readExtras(
            EventJsonld._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EventJsonldToJson(EventJsonld instance) =>
    <String, dynamic>{
      if (instance.context case final $value?)
        '@context': EventJsonld._write_context($value),
      '@id': instance.id,
      '@type': instance.type,
      'id': ?EventJsonld._write_id2(instance.id2),
      'seriesId': ?instance.seriesId,
      'title': ?EventJsonld._write_title(instance.title),
      'category': ?EventJsonld._write_category(instance.category),
      'responsibleMembershipId': ?instance.responsibleMembershipId,
      'wholeFamily': ?EventJsonld._write_wholeFamily(instance.wholeFamily),
      'childIds': ?instance.childIds,
      'location': ?instance.location,
      'description': ?instance.description,
      'startsAt': ?EventJsonld._write_startsAt(instance.startsAt),
      'endsAt': ?instance.endsAt,
      'allDay': ?EventJsonld._write_allDay(instance.allDay),
      'recurrenceDate': ?instance.recurrenceDate,
      'isRecurring': ?EventJsonld._write_isRecurring(instance.isRecurring),
      'isOverride': ?EventJsonld._write_isOverride(instance.isOverride),
      'version': ?EventJsonld._write_version(instance.version),
      'recurrence': ?instance.recurrence?.toJson(),
      'source': ?EventJsonld._write_source(instance.source),
      'color': ?instance.color,
      'editable': ?EventJsonld._write_editable(instance.editable),
      'linkedFamilyId': ?instance.linkedFamilyId,
    };
