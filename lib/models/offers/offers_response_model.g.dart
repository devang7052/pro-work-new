// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offers_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfferData _$OfferDataFromJson(Map<String, dynamic> json) => OfferData(
  id: json['OfferId'] as String?,
  heading: json['heading'] as String,
  subheading: json['subheading'] as String,
  details: json['details'] as String?,
  couponCode: json['CouponCode'] as String,
  createdAt: json['CreatedAt'] as String?,
  updatedAt: json['UpdatedAt'] as String?,
);

Map<String, dynamic> _$OfferDataToJson(OfferData instance) => <String, dynamic>{
  'OfferId': instance.id,
  'heading': instance.heading,
  'subheading': instance.subheading,
  'details': instance.details,
  'CouponCode': instance.couponCode,
  'CreatedAt': instance.createdAt,
  'UpdatedAt': instance.updatedAt,
};

OffersResponseModel _$OffersResponseModelFromJson(Map<String, dynamic> json) =>
    OffersResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => OfferData.fromJson(e as Map<String, dynamic>))
              .toList(),
      totalCount: (json['totalCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$OffersResponseModelToJson(
  OffersResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'totalCount': instance.totalCount,
};
