// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'popular_service_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceData _$ServiceDataFromJson(Map<String, dynamic> json) => ServiceData(
  workerId: json['workerId'] as String,
  fullName: json['fullName'] as String,
  shopPhoto: json['shopPhoto'] as String,
  shopCategory: json['shopCategory'] as String,
  starRating: (json['starRating'] as num).toDouble(),
  numberOfReviews: (json['numberOfReviews'] as num).toInt(),
  description: json['description'] as String?,
  contactNumber: json['contactNumber'] as String?,
  email: json['email'] as String?,
  address: json['address'] as String?,
);

Map<String, dynamic> _$ServiceDataToJson(ServiceData instance) =>
    <String, dynamic>{
      'workerId': instance.workerId,
      'fullName': instance.fullName,
      'shopPhoto': instance.shopPhoto,
      'shopCategory': instance.shopCategory,
      'starRating': instance.starRating,
      'numberOfReviews': instance.numberOfReviews,
      'description': instance.description,
      'contactNumber': instance.contactNumber,
      'email': instance.email,
      'address': instance.address,
    };

PopularServiceResponseModel _$PopularServiceResponseModelFromJson(
  Map<String, dynamic> json,
) => PopularServiceResponseModel(
  status: json['status'] as String,
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => ServiceData.fromJson(e as Map<String, dynamic>))
          .toList(),
  message: json['message'] as String?,
);

Map<String, dynamic> _$PopularServiceResponseModelToJson(
  PopularServiceResponseModel instance,
) => <String, dynamic>{
  'status': instance.status,
  'data': instance.data,
  'message': instance.message,
};
