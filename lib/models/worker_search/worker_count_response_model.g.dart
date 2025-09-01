// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_count_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerCountResponseModel _$WorkerCountResponseModelFromJson(
  Map<String, dynamic> json,
) => WorkerCountResponseModel(
  status: json['status'] as String,
  message: json['message'] as String,
  data: WorkerCountData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$WorkerCountResponseModelToJson(
  WorkerCountResponseModel instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

WorkerCountData _$WorkerCountDataFromJson(Map<String, dynamic> json) =>
    WorkerCountData(
      category: json['category'] as String,
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$WorkerCountDataToJson(WorkerCountData instance) =>
    <String, dynamic>{'category': instance.category, 'count': instance.count};
