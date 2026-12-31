// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_jsonld_recurrence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventJsonldRecurrence _$EventJsonldRecurrenceFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['count', 'excludeHolidays', 'freq', 'until'],
    requiredKeys: const ['freq'],
    disallowNullValues: const ['excludeHolidays', 'freq'],
  );
  return EventJsonldRecurrence(
    count: EventJsonldRecurrence._read_count(json['count']),
    excludeHolidays: json['excludeHolidays'] as bool?,
    freq: json['freq'] as String,
    until: json['until'] as String?,
  );
}

Map<String, dynamic> _$EventJsonldRecurrenceToJson(
  EventJsonldRecurrence instance,
) => <String, dynamic>{
  'count': ?EventJsonldRecurrence._write_count(instance.count),
  'excludeHolidays': ?instance.excludeHolidays,
  'freq': instance.freq,
  'until': ?instance.until,
};
