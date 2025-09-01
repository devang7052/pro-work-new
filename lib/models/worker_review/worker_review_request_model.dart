import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_review_request_model.g.dart';

@JsonSerializable()
class WorkerReviewSubmitRequestModel extends Equatable {
  final int starRating;
  final String textReview;
  final String userObjectID;
  final String workerObjectID;

  const WorkerReviewSubmitRequestModel({
    required this.starRating,
    required this.textReview,
    required this.userObjectID,
    required this.workerObjectID,
  });

  factory WorkerReviewSubmitRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WorkerReviewSubmitRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerReviewSubmitRequestModelToJson(this);

  @override
  List<Object?> get props => [starRating, textReview, userObjectID, workerObjectID];
}

@JsonSerializable()
class WorkerReviewFetchRequestModel extends Equatable {
  final String workerObjectID;
  final int page;
  final int limit;

  const WorkerReviewFetchRequestModel({
    required this.workerObjectID,
    this.page = 1,
    this.limit = 10,
  });

  factory WorkerReviewFetchRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WorkerReviewFetchRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerReviewFetchRequestModelToJson(this);

  @override
  List<Object?> get props => [workerObjectID, page, limit];
} 