import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_count_request_model.g.dart';

@JsonSerializable()
class WorkerCountRequestModel extends Equatable {
  final String category;  // Service category to count workers for

  const WorkerCountRequestModel({
    required this.category,
  });

  factory WorkerCountRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WorkerCountRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerCountRequestModelToJson(this);

  // Convert to query parameters for GET request
  Map<String, dynamic> toQueryParams() {
    return {
      'category': category,
    };
  }

  @override
  List<Object?> get props => [category];
} 