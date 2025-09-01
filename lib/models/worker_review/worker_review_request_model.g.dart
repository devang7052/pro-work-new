// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_review_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerReviewSubmitRequestModel _$WorkerReviewSubmitRequestModelFromJson(
  Map<String, dynamic> json,
) => WorkerReviewSubmitRequestModel(
  starRating: (json['starRating'] as num).toInt(),
  textReview: json['textReview'] as String,
  userObjectID: json['userObjectID'] as String,
  workerObjectID: json['workerObjectID'] as String,
);

Map<String, dynamic> _$WorkerReviewSubmitRequestModelToJson(
  WorkerReviewSubmitRequestModel instance,
) => <String, dynamic>{
  'starRating': instance.starRating,
  'textReview': instance.textReview,
  'userObjectID': instance.userObjectID,
  'workerObjectID': instance.workerObjectID,
};

WorkerReviewFetchRequestModel _$WorkerReviewFetchRequestModelFromJson(
  Map<String, dynamic> json,
) => WorkerReviewFetchRequestModel(
  workerObjectID: json['workerObjectID'] as String,
  page: (json['page'] as num?)?.toInt() ?? 1,
  limit: (json['limit'] as num?)?.toInt() ?? 10,
);

Map<String, dynamic> _$WorkerReviewFetchRequestModelToJson(
  WorkerReviewFetchRequestModel instance,
) => <String, dynamic>{
  'workerObjectID': instance.workerObjectID,
  'page': instance.page,
  'limit': instance.limit,
};
