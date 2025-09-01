import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'popular_service_request_model.g.dart';

@JsonSerializable()
class PopularServiceRequestModel extends Equatable {
  final int? limit;

  const PopularServiceRequestModel({
    this.limit,
  });

  factory PopularServiceRequestModel.fromJson(Map<String, dynamic> json) => 
    _$PopularServiceRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$PopularServiceRequestModelToJson(this);

  @override
  List<Object?> get props => [limit];
} 