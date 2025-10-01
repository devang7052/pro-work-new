import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'user_booking_response_model.g.dart';

@JsonSerializable()
class PaginationMetadata extends Equatable {
  final int totalCount;
  final int currentPage;
  final int totalPages;
  final int limit;
  final bool hasMore;

  const PaginationMetadata({
    required this.totalCount,
    required this.currentPage,
    required this.totalPages,
    required this.limit,
    required this.hasMore,
  });

  factory PaginationMetadata.fromJson(Map<String, dynamic> json) =>
      _$PaginationMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$PaginationMetadataToJson(this);

  @override
  List<Object?> get props => [
    totalCount,
    currentPage,
    totalPages,
    limit,
    hasMore,
  ];

  factory PaginationMetadata.create({
    required int totalCount,
    required int currentPage,
    required int limit,
  }) {
    final totalPages = (totalCount / limit).ceil();
    final hasMore = currentPage < totalPages;

    return PaginationMetadata(
      totalCount: totalCount,
      currentPage: currentPage,
      totalPages: totalPages,
      limit: limit,
      hasMore: hasMore,
    );
  }
}

@JsonSerializable()
class UserBookingData extends Equatable {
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

  const UserBookingData({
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
  });

  factory UserBookingData.fromJson(Map<String, dynamic> json) =>
      _$UserBookingDataFromJson(json);

  Map<String, dynamic> toJson() => _$UserBookingDataToJson(this);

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
}

@JsonSerializable()
class UserBookingResponseModel extends Equatable {
  final bool success;
  final List<UserBookingData>? data;
  final String? message;
  final PaginationMetadata? pagination;

  const UserBookingResponseModel({
    required this.success,
    this.data,
    this.message,
    this.pagination,
  });

  factory UserBookingResponseModel.fromJson(Map<String, dynamic> json) {
    return UserBookingResponseModel(
      success: json['success'] as bool? ?? false,
      data:
          json['data'] != null
              ? (json['data'] as List)
                  .map((item) => UserBookingData.fromJson(item))
                  .toList()
              : null,
      message: json['message'] as String?,
      pagination:
          json['pagination'] != null
              ? PaginationMetadata.fromJson(json['pagination'])
              : null,
    );
  }

  Map<String, dynamic> toJson() => _$UserBookingResponseModelToJson(this);

  @override
  List<Object?> get props => [success, data, message, pagination];

  bool get hasData => data != null && data!.isNotEmpty;
  bool get hasMore => pagination?.hasMore ?? false;

  UserBookingResponseModel copyWith({
    bool? success,
    List<UserBookingData>? data,
    String? message,
    PaginationMetadata? pagination,
  }) {
    return UserBookingResponseModel(
      success: success ?? this.success,
      data: data ?? this.data,
      message: message ?? this.message,
      pagination: pagination ?? this.pagination,
    );
  }
}
