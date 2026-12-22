// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_recurrence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventRecurrence _$EventRecurrenceFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['count', 'excludeHolidays', 'freq', 'until'],
    requiredKeys: const ['freq'],
    disallowNullValues: const ['excludeHolidays', 'freq'],
  );
  return EventRecurrence(
    count: EventRecurrence._read_count(json['count']),
    excludeHolidays: json['excludeHolidays'] as bool?,
    freq: json['freq'] as String,
    until: json['until'] as String?,
  );
}

Map<String, dynamic> _$EventRecurrenceToJson(EventRecurrence instance) =>
    <String, dynamic>{
      'count': ?EventRecurrence._write_count(instance.count),
      'excludeHolidays': ?instance.excludeHolidays,
      'freq': instance.freq,
      'until': ?instance.until,
    };
