// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_search_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerSearchRequestModel _$WorkerSearchRequestModelFromJson(
  Map<String, dynamic> json,
) => WorkerSearchRequestModel(
  query: json['query'] as String?,
  page: (json['page'] as num?)?.toInt() ?? 1,
  limit: (json['limit'] as num?)?.toInt() ?? 5,
);

Map<String, dynamic> _$WorkerSearchRequestModelToJson(
  WorkerSearchRequestModel instance,
) => <String, dynamic>{
  'query': instance.query,
  'page': instance.page,
  'limit': instance.limit,
};
