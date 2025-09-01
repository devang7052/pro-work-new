import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/worker_search/worker_search_request_model.dart';
import '../../models/worker_search/worker_search_response_model.dart';
import '../../models/worker_search/worker_count_request_model.dart';
import '../../models/worker_search/worker_count_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../models/worker_model/worker_model.dart';
import '../../utils/constants/api_constants.dart';
import 'worker_repository.dart';

class WorkerRepositoryImpl implements WorkerRepository {
  final Dio _dio;

  WorkerRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> searchWorkers({
    required WorkerSearchRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.workerSearchEndpoint,
        queryParameters: request.toQueryParams(),
      );

      final apiResponse = WorkerSearchResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Worker search failed. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_SEARCH_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> searchWorkersByParams({
    String? query,
    int page = 1,
    int limit = 5,
  }) async {
    final request = WorkerSearchRequestModel(
      query: query,
      page: page,
      limit: limit,
    );
    return await searchWorkers(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerCountResponseModel>> getWorkerCount({
    required WorkerCountRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.workerCountEndpoint,
        queryParameters: request.toQueryParams(),
      );

      final apiResponse = WorkerCountResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Worker count fetch failed. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_COUNT_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerCountResponseModel>> getWorkerCountByCategory({
    required String category,
  }) async {
    final request = WorkerCountRequestModel(category: category);
    return await getWorkerCount(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> getWorkersByCategory({
    required String serviceType,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.categoryWorkersEndpoint,
        queryParameters: {
          'serviceType': serviceType,
          'page': page,
          'limit': limit,
        },
      );

      final apiResponse = WorkerSearchResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch workers for category. Please try again.',
          error: ErrorDetails(
            code: 'CATEGORY_WORKERS_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerModel>> updateWorker({
    required WorkerModel worker,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.workerUpdateEndpoint}/${worker.id}',
        data: worker.toJson(),
      );

      final updatedWorker = WorkerModel.fromJson(response.data);
      return Right(updatedWorker);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to update worker details. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_UPDATE_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerModel>> getWorkerByUserId({
    required String userId,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.workerEndpoint}/$userId',
      );

      final worker = WorkerModel.fromJson(response.data);
      return Right(worker);
    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch worker details. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_FETCH_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }
} 