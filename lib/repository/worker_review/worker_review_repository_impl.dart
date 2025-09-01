import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/worker_review/worker_review_request_model.dart';
import '../../models/worker_review/worker_review_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'worker_review_repository.dart';

class WorkerReviewRepositoryImpl implements WorkerReviewRepository {
  final Dio _dio;

  WorkerReviewRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, WorkerReviewFetchResponseModel>> getWorkerReviews({
    required WorkerReviewFetchRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.workerReviewEndpoint}/worker/${request.workerObjectID}',
        queryParameters: {
          'page': request.page,
          'limit': request.limit,
        },
      );

      final apiResponse = WorkerReviewFetchResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch worker reviews. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_REVIEW_FETCH_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerReviewSubmitResponseModel>> submitWorkerReview({
    required WorkerReviewSubmitRequestModel request,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.workerReviewEndpoint,
        data: request.toJson(),
      );

      final apiResponse = WorkerReviewSubmitResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to submit review. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_REVIEW_SUBMIT_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerReviewFetchResponseModel>> getWorkerReviewsByParams({
    required String workerId,
    int page = 1,
    int limit = 10,
  }) async {
    final request = WorkerReviewFetchRequestModel(
      workerObjectID: workerId,
      page: page,
      limit: limit,
    );
    return await getWorkerReviews(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerReviewSubmitResponseModel>> submitWorkerReviewByParams({
    required String workerId,
    required String userId,
    required int starRating,
    required String textReview,
  }) async {
    final request = WorkerReviewSubmitRequestModel(
      starRating: starRating,
      textReview: textReview,
      userObjectID: userId,
      workerObjectID: workerId,
    );
    return await submitWorkerReview(request: request);
  }
} 