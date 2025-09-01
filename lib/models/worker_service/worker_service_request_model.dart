import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_service_request_model.g.dart';

@JsonSerializable()
class WorkerServiceRequestModel extends Equatable {
  final String workerId;

  const WorkerServiceRequestModel({
    required this.workerId,
  });

  factory WorkerServiceRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WorkerServiceRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerServiceRequestModelToJson(this);

  @override
  List<Object?> get props => [workerId];
} 