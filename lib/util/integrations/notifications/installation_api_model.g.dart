// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installation_api_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InstallationApiModel _$InstallationApiModelFromJson(
  Map<String, dynamic> json,
) => InstallationApiModel(
  fcmToken: json['fcmToken'] as String?,
  deviceType: $enumDecodeNullable(
    _$InstallationApiDeviceTypeEnumMap,
    json['deviceType'],
  ),
  appIdentifier: json['appIdentifier'] as String?,
  appName: json['appName'] as String?,
  appVersion: json['appVersion'] as String?,
  osVersion: json['osVersion'] as String?,
  locale: json['locale'] as String?,
  topicNames: (json['topicNames'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  timeZone: json['timeZone'] as String?,
);

Map<String, dynamic> _$InstallationApiModelToJson(
  InstallationApiModel instance,
) => <String, dynamic>{
  'fcmToken': instance.fcmToken,
  'deviceType': _$InstallationApiDeviceTypeEnumMap[instance.deviceType],
  'timeZone': instance.timeZone,
  'appIdentifier': instance.appIdentifier,
  'appName': instance.appName,
  'appVersion': instance.appVersion,
  'osVersion': instance.osVersion,
  'locale': instance.locale,
  'topicNames': instance.topicNames,
};

const _$InstallationApiDeviceTypeEnumMap = {
  InstallationApiDeviceType.ios: 'ios',
  InstallationApiDeviceType.android: 'android',
};
