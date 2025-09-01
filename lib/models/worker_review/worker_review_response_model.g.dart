// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_review_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerReviewModel _$WorkerReviewModelFromJson(Map<String, dynamic> json) =>
    WorkerReviewModel(
      id: json['_id'] as String,
      starRating: (json['StarRating'] as num).toInt(),
      textReview: json['TextReview'] as String,
      createdAt: json['createdAt'] as String,
      userInfo:
          json['UserObjectID'] == null
              ? null
              : UserReviewInfo.fromJson(
                json['UserObjectID'] as Map<String, dynamic>,
              ),
      workerObjectID: json['WorkerObjectID'] as String,
    );

Map<String, dynamic> _$WorkerReviewModelToJson(WorkerReviewModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'StarRating': instance.starRating,
      'TextReview': instance.textReview,
      'createdAt': instance.createdAt,
      'UserObjectID': instance.userInfo,
      'WorkerObjectID': instance.workerObjectID,
    };

UserReviewInfo _$UserReviewInfoFromJson(Map<String, dynamic> json) =>
    UserReviewInfo(
      id: json['_id'] as String,
      name: json['name'] as String,
      profileImage: json['profileImage'] as String?,
    );

Map<String, dynamic> _$UserReviewInfoToJson(UserReviewInfo instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'name': instance.name,
      'profileImage': instance.profileImage,
    };

WorkerReviewSubmitResponseModel _$WorkerReviewSubmitResponseModelFromJson(
  Map<String, dynamic> json,
) => WorkerReviewSubmitResponseModel(
  success: json['success'] as bool,
  message: json['message'] as String?,
  reviewId: json['reviewId'] as String?,
);

Map<String, dynamic> _$WorkerReviewSubmitResponseModelToJson(
  WorkerReviewSubmitResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'reviewId': instance.reviewId,
};

WorkerReviewFetchResponseModel _$WorkerReviewFetchResponseModelFromJson(
  Map<String, dynamic> json,
) => WorkerReviewFetchResponseModel(
  success: json['success'] as bool,
  reviews:
      (json['reviews'] as List<dynamic>)
          .map((e) => WorkerReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
  pagination: PaginationInfo.fromJson(
    json['pagination'] as Map<String, dynamic>,
  ),
  stats:
      json['stats'] == null
          ? null
          : ReviewStats.fromJson(json['stats'] as Map<String, dynamic>),
);

Map<String, dynamic> _$WorkerReviewFetchResponseModelToJson(
  WorkerReviewFetchResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'reviews': instance.reviews,
  'pagination': instance.pagination,
  'stats': instance.stats,
};

PaginationInfo _$PaginationInfoFromJson(Map<String, dynamic> json) =>
    PaginationInfo(
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
    );

Map<String, dynamic> _$PaginationInfoToJson(PaginationInfo instance) =>
    <String, dynamic>{
      'currentPage': instance.currentPage,
      'limit': instance.limit,
      'hasNextPage': instance.hasNextPage,
    };

ReviewStats _$ReviewStatsFromJson(Map<String, dynamic> json) => ReviewStats(
  averageRating: (json['averageRating'] as num).toDouble(),
  totalReviews: (json['totalReviews'] as num).toInt(),
  ratingDistribution: Map<String, int>.from(json['ratingDistribution'] as Map),
);

Map<String, dynamic> _$ReviewStatsToJson(ReviewStats instance) =>
    <String, dynamic>{
      'averageRating': instance.averageRating,
      'totalReviews': instance.totalReviews,
      'ratingDistribution': instance.ratingDistribution,
    };
