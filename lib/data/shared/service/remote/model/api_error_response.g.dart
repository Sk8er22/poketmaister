// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_error_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiErrorResponse _$ApiErrorResponseFromJson(Map<String, dynamic> json) =>
    ApiErrorResponse(
      status: json['status'] == null
          ? null
          : ApiErrorStatus.fromJson(json['status'] as Map<String, dynamic>),
    );

ApiErrorStatus _$ApiErrorStatusFromJson(Map<String, dynamic> json) =>
    ApiErrorStatus(
      code: (json['code'] as num?)?.toInt(),
      message: (json['message'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
