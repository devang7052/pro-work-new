// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_booking_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginationMetadata _$PaginationMetadataFromJson(Map<String, dynamic> json) =>
    PaginationMetadata(
      totalCount: (json['totalCount'] as num).toInt(),
      currentPage: (json['currentPage'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      hasMore: json['hasMore'] as bool,
    );

Map<String, dynamic> _$PaginationMetadataToJson(PaginationMetadata instance) =>
    <String, dynamic>{
      'totalCount': instance.totalCount,
      'currentPage': instance.currentPage,
      'totalPages': instance.totalPages,
      'limit': instance.limit,
      'hasMore': instance.hasMore,
    };

UserBookingData _$UserBookingDataFromJson(Map<String, dynamic> json) =>
    UserBookingData(
      id: json['_id'] as String,
      paymentStatus: json['PaymentStatus'] as String,
      bookingCategory: json['BookingCategory'] as String,
      bookingService: json['BookingService'] as String,
      shopName: json['ShopName'] as String,
      bookingDateTime: DateTime.parse(json['BookingDateTime'] as String),
      serviceAmount: json['ServiceAmount'] as String,
      travelAmount: json['TravelAmount'] as String,
      totalAmount: json['TotalAmount'] as String,
      userObjectId: json['UserObjectID'] as String,
      workerObjectId: json['WorkerObjectID'] as String,
    );

Map<String, dynamic> _$UserBookingDataToJson(UserBookingData instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'PaymentStatus': instance.paymentStatus,
      'BookingCategory': instance.bookingCategory,
      'BookingService': instance.bookingService,
      'ShopName': instance.shopName,
      'BookingDateTime': instance.bookingDateTime.toIso8601String(),
      'ServiceAmount': instance.serviceAmount,
      'TravelAmount': instance.travelAmount,
      'TotalAmount': instance.totalAmount,
      'UserObjectID': instance.userObjectId,
      'WorkerObjectID': instance.workerObjectId,
    };

UserBookingResponseModel _$UserBookingResponseModelFromJson(
  Map<String, dynamic> json,
) => UserBookingResponseModel(
  success: json['success'] as bool,
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => UserBookingData.fromJson(e as Map<String, dynamic>))
          .toList(),
  message: json['message'] as String?,
  pagination:
      json['pagination'] == null
          ? null
          : PaginationMetadata.fromJson(
            json['pagination'] as Map<String, dynamic>,
          ),
);

Map<String, dynamic> _$UserBookingResponseModelToJson(
  UserBookingResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'data': instance.data,
  'message': instance.message,
  'pagination': instance.pagination,
};
