import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'user_booking_count_request_model.g.dart';

@JsonSerializable()
class UserBookingCountRequestModel extends Equatable {
  final String userId;  // User ObjectID to get booking count for

  const UserBookingCountRequestModel({
    required this.userId,
  });

  factory UserBookingCountRequestModel.fromJson(Map<String, dynamic> json) => 
    _$UserBookingCountRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserBookingCountRequestModelToJson(this);

  // Convert to query parameters for GET request
  Map<String, dynamic> toQueryParams() {
    return {
      'userId': userId,
    };
  }

  @override
  List<Object?> get props => [userId];

  UserBookingCountRequestModel copyWith({
    String? userId,
  }) {
    return UserBookingCountRequestModel(
      userId: userId ?? this.userId,
    );
  }
} 