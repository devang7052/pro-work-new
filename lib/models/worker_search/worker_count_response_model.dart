import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_count_response_model.g.dart';

@JsonSerializable()
class WorkerCountResponseModel extends Equatable {
  final String status;
  final String message;
  final WorkerCountData data;

  const WorkerCountResponseModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory WorkerCountResponseModel.fromJson(Map<String, dynamic> json) => 
    _$WorkerCountResponseModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerCountResponseModelToJson(this);

  @override
  List<Object?> get props => [status, message, data];
}

@JsonSerializable()
class WorkerCountData extends Equatable {
  final String category;
  final int count;

  const WorkerCountData({
    required this.category,
    required this.count,
  });

  factory WorkerCountData.fromJson(Map<String, dynamic> json) => 
    _$WorkerCountDataFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerCountDataToJson(this);

  @override
  List<Object?> get props => [category, count];
} 