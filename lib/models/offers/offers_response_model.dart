import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'offers_response_model.g.dart';

@JsonSerializable()
class OfferData extends Equatable {
  @JsonKey(name: 'OfferId')
  final String? id;
  final String heading;
  final String subheading;
  final String? details;
  @JsonKey(name: 'CouponCode')
  final String couponCode;
  @JsonKey(name: 'CreatedAt')
  final String? createdAt;
  @JsonKey(name: 'UpdatedAt')
  final String? updatedAt;

  const OfferData({
    this.id,
    required this.heading,
    required this.subheading,
    this.details,
    required this.couponCode,
    this.createdAt,
    this.updatedAt,
  });

  factory OfferData.fromJson(Map<String, dynamic> json) => 
    _$OfferDataFromJson(json);
  
  Map<String, dynamic> toJson() => _$OfferDataToJson(this);

  @override
  List<Object?> get props => [
    id, 
    heading, 
    subheading, 
    details, 
    couponCode, 
    createdAt, 
    updatedAt
  ];
}

@JsonSerializable()
class OffersResponseModel extends Equatable {
  final bool success;
  final String? message;
  final List<OfferData>? data;
  final int? totalCount;

  const OffersResponseModel({
    required this.success,
    this.message,
    this.data,
    this.totalCount,
  });

  factory OffersResponseModel.fromJson(Map<String, dynamic> json) {
    return OffersResponseModel(
      success: json['success'] as bool? ?? true,
      message: json['message'] as String?,
      data: json['data'] != null 
        ? (json['data'] as List)
            .map((item) => OfferData.fromJson(item as Map<String, dynamic>))
            .toList()
        : null,
      totalCount: json['totalCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() => _$OffersResponseModelToJson(this);

  @override
  List<Object?> get props => [success, message, data, totalCount];

  // Helper getters
  bool get hasOffers => data != null && data!.isNotEmpty;
  int get offerCount => data?.length ?? 0;
  
  OffersResponseModel copyWith({
    bool? success,
    String? message,
    List<OfferData>? data,
    int? totalCount,
  }) {
    return OffersResponseModel(
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
      totalCount: totalCount ?? this.totalCount,
    );
  }
} 