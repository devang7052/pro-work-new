import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'popular_service_response_model.g.dart';

@JsonSerializable()
class ServiceData extends Equatable {
  
  final String workerId;
  final String fullName;
  final String shopPhoto;
  final String shopCategory;
  final double starRating;
  final int numberOfReviews;
  final String? description;
  final String? contactNumber;
  final String? email;
  final String? address;

  const ServiceData({
    required this.workerId,
    required this.fullName,
    required this.shopPhoto,
    required this.shopCategory,
    required this.starRating,
    required this.numberOfReviews,
    this.description,
    this.contactNumber,
    this.email,
    this.address,
  });

  factory ServiceData.fromJson(Map<String, dynamic> json) => 
    _$ServiceDataFromJson(json);
  
  Map<String, dynamic> toJson() => _$ServiceDataToJson(this);

  @override
  List<Object?> get props => [workerId, fullName, shopPhoto, shopCategory, starRating, numberOfReviews, description, contactNumber, email, address];
}

@JsonSerializable()
class PopularServiceResponseModel extends Equatable {
  final String status;
  final List<ServiceData>? data;
  final String? message;

  const PopularServiceResponseModel({
    required this.status,
    this.data,
    this.message,
  });

  factory PopularServiceResponseModel.fromJson(Map<String, dynamic> json) {
    return PopularServiceResponseModel(
      status: json['status'] as String,
      data: json['data'] != null 
        ? (json['data'] as List).map((item) => ServiceData.fromJson(item)).toList()
        : null,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$PopularServiceResponseModelToJson(this);

  @override
  List<Object?> get props => [status, data, message];

  // Helper getters
  bool get success => status == 'success';
  bool get hasData => data != null && data!.isNotEmpty;
  
  PopularServiceResponseModel copyWith({
    String? status,
    List<ServiceData>? data,
    String? message,
  }) {
    return PopularServiceResponseModel(
      status: status ?? this.status,
      data: data ?? this.data,
      message: message ?? this.message,
    );
  }
} 