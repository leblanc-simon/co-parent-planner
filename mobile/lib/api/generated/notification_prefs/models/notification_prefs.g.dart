// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_prefs.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPrefs _$NotificationPrefsFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['email', 'push', 'locale']);
  return NotificationPrefs(
    email: (json['email'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as bool),
    ),
    push: (json['push'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as bool),
    ),
    quietHoursStart: json['quietHoursStart'] as String?,
    quietHoursEnd: json['quietHoursEnd'] as String?,
    locale: NotificationPrefs._presentValue(json, 'locale') == null
        ? "fr-FR"
        : NotificationPrefs._read_locale(
            NotificationPrefs._presentValue(json, 'locale') as Object,
          ),
    additionalProperties:
        NotificationPrefs._extras(json, 'additionalProperties') == null
        ? const {}
        : NotificationPrefs._readExtras(
            NotificationPrefs._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NotificationPrefsToJson(NotificationPrefs instance) =>
    <String, dynamic>{
      'email': ?instance.email,
      'push': ?instance.push,
      'quietHoursStart': ?instance.quietHoursStart,
      'quietHoursEnd': ?instance.quietHoursEnd,
      'locale': ?NotificationPrefs._write_locale(instance.locale),
    };
