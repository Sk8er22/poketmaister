import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_error_response.g.dart';

@JsonSerializable(createToJson: false)
class ApiErrorResponse {
  final ApiErrorStatus? status;

  const ApiErrorResponse({
    this.status,
  });

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorResponseFromJson(json);
}

@JsonSerializable(createToJson: false)
class ApiErrorStatus {
  final int? code;
  final List<String>? message;

  const ApiErrorStatus({
    this.code,
    this.message,
  });

  factory ApiErrorStatus.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorStatusFromJson(json);
}
