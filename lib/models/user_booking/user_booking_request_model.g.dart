// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_booking_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserBookingRequestModel _$UserBookingRequestModelFromJson(
  Map<String, dynamic> json,
) => UserBookingRequestModel(
  userId: json['userId'] as String,
  page: (json['page'] as num?)?.toInt() ?? 1,
  limit: (json['limit'] as num?)?.toInt() ?? 10,
);

Map<String, dynamic> _$UserBookingRequestModelToJson(
  UserBookingRequestModel instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'page': instance.page,
  'limit': instance.limit,
};
