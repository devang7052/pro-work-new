import 'package:dartz/dartz.dart';
import '../../models/worker_search/worker_search_request_model.dart';
import '../../models/worker_search/worker_search_response_model.dart';
import '../../models/worker_search/worker_count_request_model.dart';
import '../../models/worker_search/worker_count_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../models/worker_model/worker_model.dart';

abstract class WorkerRepository {
  /// Search for workers based on query parameters with pagination
  /// 
  /// Takes WorkerSearchRequestModel and returns either:
  /// - Right(WorkerSearchResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> searchWorkers({
    required WorkerSearchRequestModel request,
  });

  /// Search workers with direct parameters for convenience
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> searchWorkersByParams({
    String? query,
    int page = 1,
    int limit = 5,
  });

  /// Get worker count for a specific category
  /// 
  /// Takes WorkerCountRequestModel and returns either:
  /// - Right(WorkerCountResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerCountResponseModel>> getWorkerCount({
    required WorkerCountRequestModel request,
  });

  /// Get worker count with direct category parameter for convenience
  Future<Either<ErrorResponseModel, WorkerCountResponseModel>> getWorkerCountByCategory({
    required String category,
  });

  /// Get workers by service type/category with pagination
  /// 
  /// Takes service type and pagination parameters and returns either:
  /// - Right(WorkerSearchResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> getWorkersByCategory({
    required String serviceType,
    int page = 1,
    int limit = 10,
  });

  /// Update worker details in the database
  /// 
  /// Takes WorkerModel with updated details and returns either:
  /// - Right(WorkerModel) on successful update
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerModel>> updateWorker({
    required WorkerModel worker,
  });

  /// Get worker details by user ID
  ///
  /// Takes userId and returns either:
  /// - Right(WorkerModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerModel>> getWorkerByUserId({
    required String userId,
  });
} 