import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:json_annotation/json_annotation.dart';

part 'remote_message_model.g.dart';

@JsonSerializable(createToJson: false)
class RemoteMessageModel {
  final String? messageId;
  final RemoteMessageNotificationModel? notification;
  final RemoteMessageDataModel? data;

  const RemoteMessageModel({
    this.messageId,
    this.notification,
    this.data,
  });

  factory RemoteMessageModel.fromFcm(RemoteMessage message) {
    return RemoteMessageModel(
      messageId: message.messageId,
      notification: message.notification != null
          ? RemoteMessageNotificationModel(
              title: message.notification?.title,
              body: message.notification?.body,
            )
          : null,
      data: RemoteMessageDataModel.fromJson(message.data),
    );
  }

  factory RemoteMessageModel.fromJson(Map<String, dynamic> json) =>
      _$RemoteMessageModelFromJson(json);

  @override
  String toString() {
    return 'RemoteMessageModel{messageId: $messageId, notification: $notification, data: $data}';
  }
}

@JsonSerializable(createToJson: false)
class RemoteMessageNotificationModel {
  final String? title;
  final String? body;

  const RemoteMessageNotificationModel({
    this.title,
    this.body,
  });

  factory RemoteMessageNotificationModel.fromJson(Map<String, dynamic> json) =>
      _$RemoteMessageNotificationModelFromJson(json);

  @override
  String toString() {
    return 'RemoteMessageNotificationModel{title: $title, body: $body}';
  }
}

@JsonSerializable(createToJson: false)
class RemoteMessageDataModel {
  final String? branchLink;

  const RemoteMessageDataModel({
    this.branchLink,
  });

  factory RemoteMessageDataModel.fromJson(Map<String, dynamic> json) =>
      _$RemoteMessageDataModelFromJson(json);

  @override
  String toString() {
    return 'RemoteMessageDataModel{branchLink: $branchLink}';
  }
}
