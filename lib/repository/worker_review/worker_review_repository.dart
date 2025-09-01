import 'package:dartz/dartz.dart';
import '../../models/worker_review/worker_review_request_model.dart';
import '../../models/worker_review/worker_review_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class WorkerReviewRepository {
  /// Fetches reviews for a specific worker with pagination
  /// 
  /// Takes [WorkerReviewFetchRequestModel] and returns either:
  /// - Right(WorkerReviewFetchResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerReviewFetchResponseModel>> getWorkerReviews({
    required WorkerReviewFetchRequestModel request,
  });

  /// Submits a review for a worker
  /// 
  /// Takes [WorkerReviewSubmitRequestModel] and returns either:
  /// - Right(WorkerReviewSubmitResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerReviewSubmitResponseModel>> submitWorkerReview({
    required WorkerReviewSubmitRequestModel request,
  });

  /// Alternative method to fetch reviews with direct parameters
  Future<Either<ErrorResponseModel, WorkerReviewFetchResponseModel>> getWorkerReviewsByParams({
    required String workerId,
    int page = 1,
    int limit = 10,
  });

  /// Alternative method to submit review with direct parameters
  Future<Either<ErrorResponseModel, WorkerReviewSubmitResponseModel>> submitWorkerReviewByParams({
    required String workerId,
    required String userId,
    required int starRating,
    required String textReview,
  });
} 