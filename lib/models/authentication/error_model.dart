// lib/models/error_model.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'error_model.g.dart';

@JsonSerializable()
class ErrorDetails extends Equatable {
  final String code;
  final String details;

  const ErrorDetails({
    required this.code,
    required this.details,
  });

  factory ErrorDetails.fromJson(Map<String, dynamic> json) => _$ErrorDetailsFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorDetailsToJson(this);

  @override
  List<Object?> get props => [code, details];
}

@JsonSerializable()
class ErrorResponseModel extends Equatable {
  final bool success;
  final String message;
  final ErrorDetails? error;

  const ErrorResponseModel({
    required this.success,
    required this.message,
    this.error,
  });

  factory ErrorResponseModel.fromJson(Map<String, dynamic> json) => _$ErrorResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$ErrorResponseModelToJson(this);

  @override
  List<Object?> get props => [success, message, error];
}