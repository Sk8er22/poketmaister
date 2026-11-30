// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remote_message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RemoteMessageModel _$RemoteMessageModelFromJson(Map<String, dynamic> json) =>
    RemoteMessageModel(
      messageId: json['messageId'] as String?,
      notification: json['notification'] == null
          ? null
          : RemoteMessageNotificationModel.fromJson(
              json['notification'] as Map<String, dynamic>,
            ),
      data: json['data'] == null
          ? null
          : RemoteMessageDataModel.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

RemoteMessageNotificationModel _$RemoteMessageNotificationModelFromJson(
  Map<String, dynamic> json,
) => RemoteMessageNotificationModel(
  title: json['title'] as String?,
  body: json['body'] as String?,
);

RemoteMessageDataModel _$RemoteMessageDataModelFromJson(
  Map<String, dynamic> json,
) => RemoteMessageDataModel(branchLink: json['branchLink'] as String?);
