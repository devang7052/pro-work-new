import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'user_address_response_model.g.dart';

@JsonSerializable()
class UserAddressResponseModel extends Equatable {
  final bool success;
  final ErrorResponseModel? error;

  const UserAddressResponseModel({
    required this.success,
    this.error,
  });

  factory UserAddressResponseModel.fromJson(Map<String, dynamic> json) {
    return UserAddressResponseModel(
      success: json['success'] as bool,
      error: json['error'] != null
          ? ErrorResponseModel.fromJson(json['error'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => _$UserAddressResponseModelToJson(this);

  @override
  List<Object?> get props => [success, error];
  
  UserAddressResponseModel copyWith({
    bool? success,
    ErrorResponseModel? error,
  }) {
    return UserAddressResponseModel(
      success: success ?? this.success,
      error: error ?? this.error,
    );
  }
} 