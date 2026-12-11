// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_create_event_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventCreateEventRequest _$EventCreateEventRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'title',
      'category',
      'responsibleMembershipId',
      'startsAt',
    ],
    disallowNullValues: const ['childIds', 'wholeFamily', 'allDay'],
  );
  return EventCreateEventRequest(
    title: json['title'] as String?,
    category: json['category'] as String?,
    responsibleMembershipId: json['responsibleMembershipId'] as String?,
    childIds: (json['childIds'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    wholeFamily:
        EventCreateEventRequest._presentValue(json, 'wholeFamily') == null
        ? false
        : EventCreateEventRequest._read_wholeFamily(
            EventCreateEventRequest._presentValue(json, 'wholeFamily')
                as Object,
          ),
    location: json['location'] as String?,
    description: json['description'] as String?,
    startsAt: json['startsAt'] as String?,
    endsAt: json['endsAt'] as String?,
    allDay: EventCreateEventRequest._presentValue(json, 'allDay') == null
        ? false
        : EventCreateEventRequest._read_allDay(
            EventCreateEventRequest._presentValue(json, 'allDay') as Object,
          ),
    recurrence: json['recurrence'] as Map<String, dynamic>?,
    additionalProperties:
        EventCreateEventRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : EventCreateEventRequest._readExtras(
            EventCreateEventRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EventCreateEventRequestToJson(
  EventCreateEventRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'category': instance.category,
  'responsibleMembershipId': instance.responsibleMembershipId,
  'childIds': ?instance.childIds,
  'wholeFamily': ?EventCreateEventRequest._write_wholeFamily(
    instance.wholeFamily,
  ),
  'location': ?instance.location,
  'description': ?instance.description,
  'startsAt': instance.startsAt,
  'endsAt': ?instance.endsAt,
  'allDay': ?EventCreateEventRequest._write_allDay(instance.allDay),
  'recurrence': ?instance.recurrence,
};
