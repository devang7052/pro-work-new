import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'user_booking_request_model.g.dart';

@JsonSerializable()
class UserBookingRequestModel extends Equatable {
  final String userId;
  final int page;
  final int limit;

  const UserBookingRequestModel({
    required this.userId,
    this.page = 1,
    this.limit = 10,
  });

  factory UserBookingRequestModel.fromJson(Map<String, dynamic> json) => 
    _$UserBookingRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserBookingRequestModelToJson(this);

  @override
  List<Object?> get props => [userId, page, limit];

  UserBookingRequestModel copyWith({
    String? userId,
    int? page,
    int? limit,
  }) {
    return UserBookingRequestModel(
      userId: userId ?? this.userId,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
} 