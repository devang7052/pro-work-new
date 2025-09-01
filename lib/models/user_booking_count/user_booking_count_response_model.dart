import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'user_booking_count_response_model.g.dart';

@JsonSerializable()
class UserBookingCountResponseModel extends Equatable {
  final bool success;
  final int? bookingCount;
  final String? message;

  const UserBookingCountResponseModel({
    required this.success,
    this.bookingCount,
    this.message,
  });

  factory UserBookingCountResponseModel.fromJson(Map<String, dynamic> json) {
    return UserBookingCountResponseModel(
      success: json['success'] as bool? ?? false,
      bookingCount: json['data'] != null 
        ? json['data']['bookingCount'] as int?
        : null,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$UserBookingCountResponseModelToJson(this);

  @override
  List<Object?> get props => [success, bookingCount, message];

  bool get hasBookingCount => bookingCount != null;
  
  UserBookingCountResponseModel copyWith({
    bool? success,
    int? bookingCount,
    String? message,
  }) {
    return UserBookingCountResponseModel(
      success: success ?? this.success,
      bookingCount: bookingCount ?? this.bookingCount,
      message: message ?? this.message,
    );
  }
} 