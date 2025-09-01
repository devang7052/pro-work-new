// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_address_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAddressResponseModel _$UserAddressResponseModelFromJson(
  Map<String, dynamic> json,
) => UserAddressResponseModel(
  success: json['success'] as bool,
  error:
      json['error'] == null
          ? null
          : ErrorResponseModel.fromJson(json['error'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserAddressResponseModelToJson(
  UserAddressResponseModel instance,
) => <String, dynamic>{'success': instance.success, 'error': instance.error};
