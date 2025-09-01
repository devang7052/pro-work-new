import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'offers_request_model.g.dart';

@JsonSerializable()
class OffersRequestModel extends Equatable {
  // Request model is empty as no specific parameters are needed for fetching all offers
  // if you need to add any specific parameter just add it here 
  const OffersRequestModel();

  factory OffersRequestModel.fromJson(Map<String, dynamic> json) => 
    _$OffersRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$OffersRequestModelToJson(this);

  @override
  List<Object?> get props => [];
} 