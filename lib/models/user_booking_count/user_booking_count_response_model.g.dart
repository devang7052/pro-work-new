// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_booking_count_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserBookingCountResponseModel _$UserBookingCountResponseModelFromJson(
  Map<String, dynamic> json,
) => UserBookingCountResponseModel(
  success: json['success'] as bool,
  bookingCount: (json['bookingCount'] as num?)?.toInt(),
  message: json['message'] as String?,
);

Map<String, dynamic> _$UserBookingCountResponseModelToJson(
  UserBookingCountResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'bookingCount': instance.bookingCount,
  'message': instance.message,
};
