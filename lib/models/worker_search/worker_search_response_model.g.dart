// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_search_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerSearchResponseModel _$WorkerSearchResponseModelFromJson(
  Map<String, dynamic> json,
) => WorkerSearchResponseModel(
  success: json['success'] as bool,
  workers:
      (json['workers'] as List<dynamic>?)
          ?.map((e) => WorkerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
  pagination:
      json['pagination'] == null
          ? null
          : PaginationData.fromJson(json['pagination'] as Map<String, dynamic>),
  message: json['message'] as String?,
);

Map<String, dynamic> _$WorkerSearchResponseModelToJson(
  WorkerSearchResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'workers': instance.workers,
  'pagination': instance.pagination,
  'message': instance.message,
};

PaginationData _$PaginationDataFromJson(Map<String, dynamic> json) =>
    PaginationData(
      currentPage: (json['currentPage'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      totalCount: (json['totalCount'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      hasNext: json['hasNext'] as bool,
      hasPrev: json['hasPrev'] as bool,
    );

Map<String, dynamic> _$PaginationDataToJson(PaginationData instance) =>
    <String, dynamic>{
      'currentPage': instance.currentPage,
      'totalPages': instance.totalPages,
      'totalCount': instance.totalCount,
      'limit': instance.limit,
      'hasNext': instance.hasNext,
      'hasPrev': instance.hasPrev,
    };
