// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_address_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAddressRequestModel _$UserAddressRequestModelFromJson(
  Map<String, dynamic> json,
) => UserAddressRequestModel(
  address: json['address'] as String,
  landmark: json['landmark'] as String,
  pinCode: (json['pinCode'] as num).toInt(),
  isAddress: json['isAddress'] as bool?,
  userObjectID: json['userObjectID'] as String,
);

Map<String, dynamic> _$UserAddressRequestModelToJson(
  UserAddressRequestModel instance,
) => <String, dynamic>{
  'address': instance.address,
  'landmark': instance.landmark,
  'pinCode': instance.pinCode,
  'isAddress': instance.isAddress,
  'userObjectID': instance.userObjectID,
};
