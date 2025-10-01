import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../user_booking/user_booking_response_model.dart';

part 'worker_booking_response_model.g.dart';

@JsonSerializable()
class WorkerBookingData extends Equatable {
  @JsonKey(name: '_id')
  final String id;
  @JsonKey(name: 'PaymentStatus')
  final String paymentStatus;
  @JsonKey(name: 'BookingCategory')
  final String bookingCategory;
  @JsonKey(name: 'BookingService')
  final String bookingService;
  @JsonKey(name: 'ShopName')
  final String shopName;
  @JsonKey(name: 'BookingDateTime')
  final DateTime bookingDateTime;
  @JsonKey(name: 'ServiceAmount')
  final String serviceAmount;
  @JsonKey(name: 'PlatformFees')
  final String platformFees;
  @JsonKey(name: 'TotalAmount')
  final String totalAmount;
  @JsonKey(name: 'UserObjectID')
  final String userObjectId;
  @JsonKey(name: 'WorkerObjectID')
  final String workerObjectId;

  // Additional fields for user information
  @JsonKey(name: 'UserAddress')
  final String userAddress;
  @JsonKey(name: 'UserPhone')
  final String userPhone;

  const WorkerBookingData({
    required this.id,
    required this.paymentStatus,
    required this.bookingCategory,
    required this.bookingService,
    required this.shopName,
    required this.bookingDateTime,
    required this.serviceAmount,
    required this.platformFees,
    required this.totalAmount,
    required this.userObjectId,
    required this.workerObjectId,
    required this.userAddress,
    required this.userPhone,
  });

  factory WorkerBookingData.fromJson(Map<String, dynamic> json) =>
      _$WorkerBookingDataFromJson(json);

  Map<String, dynamic> toJson() => _$WorkerBookingDataToJson(this);

  @override
  List<Object?> get props => [
    id,
    paymentStatus,
    bookingCategory,
    bookingService,
    shopName,
    bookingDateTime,
    serviceAmount,
    platformFees,
    totalAmount,
    userObjectId,
    workerObjectId,
    userAddress,
    userPhone,
  ];

  // Helper method to determine booking status
  String get bookingStatus {
    final now = DateTime.now();
    if (bookingDateTime.isBefore(now) && paymentStatus != "Pending") {
      return "Completed";
    } else {
      return "Pending";
    }
  }

  // Helper method to format date and time
  String get formattedDateTime {
    final months = [
      'jan',
      'feb',
      'mar',
      'apr',
      'may',
      'jun',
      'jul',
      'aug',
      'sep',
      'oct',
      'nov',
      'dec',
    ];

    final day = bookingDateTime.day;
    final month = months[bookingDateTime.month - 1];
    final year = bookingDateTime.year;
    final hour = bookingDateTime.hour;
    final minute = bookingDateTime.minute;
    final ampm = hour >= 12 ? 'pm' : 'am';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');

    return "$day $month $year - $displayHour:$displayMinute $ampm";
  }

  /// Convert UserBookingData to WorkerBookingData
  /// Used when we need to add user address and phone information
  factory WorkerBookingData.fromUserBookingData(
    UserBookingData userBooking, {
    required String userAddress,
    required String userPhone,
  }) {
    return WorkerBookingData(
      id: userBooking.id,
      paymentStatus: userBooking.paymentStatus,
      bookingCategory: userBooking.bookingCategory,
      bookingService: userBooking.bookingService,
      shopName: userBooking.shopName,
      bookingDateTime: userBooking.bookingDateTime,
      serviceAmount: userBooking.serviceAmount,
      platformFees: userBooking.platformFees,
      totalAmount: userBooking.totalAmount,
      userObjectId: userBooking.userObjectId,
      workerObjectId: userBooking.workerObjectId,
      userAddress: userAddress,
      userPhone: userPhone,
    );
  }
}

@JsonSerializable()
class WorkerBookingResponseModel extends Equatable {
  final bool success;
  final List<WorkerBookingData>? data;
  final String? message;
  final PaginationMetadata? pagination;

  const WorkerBookingResponseModel({
    required this.success,
    this.data,
    this.message,
    this.pagination,
  });

  factory WorkerBookingResponseModel.fromJson(Map<String, dynamic> json) {
    return WorkerBookingResponseModel(
      success: json['success'] as bool? ?? false,
      data:
          json['data'] != null
              ? (json['data'] as List)
                  .map((item) => WorkerBookingData.fromJson(item))
                  .toList()
              : null,
      message: json['message'] as String?,
      pagination:
          json['pagination'] != null
              ? PaginationMetadata.fromJson(json['pagination'])
              : null,
    );
  }

  Map<String, dynamic> toJson() => _$WorkerBookingResponseModelToJson(this);

  @override
  List<Object?> get props => [success, data, message, pagination];

  bool get hasData => data != null && data!.isNotEmpty;
  bool get hasMore => pagination?.hasMore ?? false;

  WorkerBookingResponseModel copyWith({
    bool? success,
    List<WorkerBookingData>? data,
    String? message,
    PaginationMetadata? pagination,
  }) {
    return WorkerBookingResponseModel(
      success: success ?? this.success,
      data: data ?? this.data,
      message: message ?? this.message,
      pagination: pagination ?? this.pagination,
    );
  }
}
