// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_booking_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerBookingData _$WorkerBookingDataFromJson(Map<String, dynamic> json) =>
    WorkerBookingData(
      id: json['_id'] as String,
      paymentStatus: json['PaymentStatus'] as String,
      bookingCategory: json['BookingCategory'] as String,
      bookingService: json['BookingService'] as String,
      shopName: json['ShopName'] as String,
      bookingDateTime: DateTime.parse(json['BookingDateTime'] as String),
      serviceAmount: json['ServiceAmount'] as String,
      platformFees: json['PlatformFees'] as String,
      totalAmount: json['TotalAmount'] as String,
      userObjectId: json['UserObjectID'] as String,
      workerObjectId: json['WorkerObjectID'] as String,
      userAddress: json['UserAddress'] as String,
      userPhone: json['UserPhone'] as String,
    );

Map<String, dynamic> _$WorkerBookingDataToJson(WorkerBookingData instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'PaymentStatus': instance.paymentStatus,
      'BookingCategory': instance.bookingCategory,
      'BookingService': instance.bookingService,
      'ShopName': instance.shopName,
      'BookingDateTime': instance.bookingDateTime.toIso8601String(),
      'ServiceAmount': instance.serviceAmount,
      'PlatformFees': instance.platformFees,
      'TotalAmount': instance.totalAmount,
      'UserObjectID': instance.userObjectId,
      'WorkerObjectID': instance.workerObjectId,
      'UserAddress': instance.userAddress,
      'UserPhone': instance.userPhone,
    };

WorkerBookingResponseModel _$WorkerBookingResponseModelFromJson(
  Map<String, dynamic> json,
) => WorkerBookingResponseModel(
  success: json['success'] as bool,
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => WorkerBookingData.fromJson(e as Map<String, dynamic>))
          .toList(),
  message: json['message'] as String?,
  pagination:
      json['pagination'] == null
          ? null
          : PaginationMetadata.fromJson(
            json['pagination'] as Map<String, dynamic>,
          ),
);

Map<String, dynamic> _$WorkerBookingResponseModelToJson(
  WorkerBookingResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'data': instance.data,
  'message': instance.message,
  'pagination': instance.pagination,
};
