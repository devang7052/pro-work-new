import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'worker_review_response_model.g.dart';

@JsonSerializable()
class WorkerReviewModel extends Equatable {
  @JsonKey(name: '_id')
  final String id;
  @JsonKey(name: 'StarRating')
  final int starRating;
  @JsonKey(name: 'TextReview')
  final String textReview;
  final String createdAt;
  @JsonKey(name: 'UserObjectID')
  final UserReviewInfo? userInfo;
  @JsonKey(name: 'WorkerObjectID')
  final String workerObjectID;

  const WorkerReviewModel({
    required this.id,
    required this.starRating,
    required this.textReview,
    required this.createdAt,
    this.userInfo,
    required this.workerObjectID,
  });

  factory WorkerReviewModel.fromJson(Map<String, dynamic> json) =>
      _$WorkerReviewModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkerReviewModelToJson(this);

  @override
  List<Object?> get props => [id, starRating, textReview, createdAt, userInfo, workerObjectID];

  // Helper methods
  DateTime get createdDate => DateTime.parse(createdAt);
  String get formattedDate {
    final date = createdDate;
    return '${date.day}/${date.month}/${date.year}';
  }
  
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdDate);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }
}

@JsonSerializable()
class UserReviewInfo extends Equatable {
  @JsonKey(name: '_id')
  final String id;
  final String name;
  final String? profileImage;

  const UserReviewInfo({
    required this.id,
    required this.name,
    this.profileImage,
  });

  factory UserReviewInfo.fromJson(Map<String, dynamic> json) =>
      _$UserReviewInfoFromJson(json);

  Map<String, dynamic> toJson() => _$UserReviewInfoToJson(this);

  @override
  List<Object?> get props => [id, name, profileImage];
}

@JsonSerializable()
class WorkerReviewSubmitResponseModel extends Equatable {
  final bool success;
  final String? message;
  final String? reviewId;

  const WorkerReviewSubmitResponseModel({
    required this.success,
    this.message,
    this.reviewId,
  });

  factory WorkerReviewSubmitResponseModel.fromJson(Map<String, dynamic> json) {
    return WorkerReviewSubmitResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String?,
      reviewId: json['data'] != null ? json['data']['_id'] as String? : null,
    );
  }

  Map<String, dynamic> toJson() => _$WorkerReviewSubmitResponseModelToJson(this);

  @override
  List<Object?> get props => [success, message, reviewId];
}

@JsonSerializable()
class WorkerReviewFetchResponseModel extends Equatable {
  final bool success;
  final List<WorkerReviewModel> reviews;
  final PaginationInfo pagination;
  final ReviewStats? stats;

  const WorkerReviewFetchResponseModel({
    required this.success,
    required this.reviews,
    required this.pagination,
    this.stats,
  });

  factory WorkerReviewFetchResponseModel.fromJson(Map<String, dynamic> json) {
    return WorkerReviewFetchResponseModel(
      success: json['success'] as bool,
      reviews: (json['data'] as List? ?? [])
          .map((item) => WorkerReviewModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: PaginationInfo.fromJson(json['pagination'] as Map<String, dynamic>? ?? {}),
      stats: json['stats'] != null 
          ? ReviewStats.fromJson(json['stats'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => _$WorkerReviewFetchResponseModelToJson(this);

  @override
  List<Object?> get props => [success, reviews, pagination, stats];

  bool get hasData => reviews.isNotEmpty;
  bool get hasMorePages => pagination.hasNextPage;
}

@JsonSerializable()
class PaginationInfo extends Equatable {
  final int currentPage;
  final int limit;
  final bool hasNextPage;

  const PaginationInfo({
    this.currentPage = 1,
    this.limit = 10,
    this.hasNextPage = false,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) =>
      _$PaginationInfoFromJson(json);

  Map<String, dynamic> toJson() => _$PaginationInfoToJson(this);

  @override
  List<Object?> get props => [currentPage, limit, hasNextPage];
}

@JsonSerializable()
class ReviewStats extends Equatable {
  final double averageRating;
  final int totalReviews;
  final Map<String, int> ratingDistribution;

  const ReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  factory ReviewStats.fromJson(Map<String, dynamic> json) =>
      _$ReviewStatsFromJson(json);

  Map<String, dynamic> toJson() => _$ReviewStatsToJson(this);

  @override
  List<Object?> get props => [averageRating, totalReviews, ratingDistribution];

  String get formattedRating => averageRating.toStringAsFixed(1);
} 