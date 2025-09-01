import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/worker_service/worker_service_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'worker_service_repository.dart';

class WorkerServiceRepositoryImpl implements WorkerServiceRepository {
  final Dio _dio;

  WorkerServiceRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, WorkerServiceResponseModel>> getWorkerServices({
    required String workerId,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.workerServiceEndpoint}/$workerId',
      );

      final apiResponse = WorkerServiceResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to get worker services. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_SERVICE_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerServiceResponseModel>> getWorkerServicesByWorkerId({
    required String workerId,
  }) async {
    return await getWorkerServices(workerId: workerId);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerServiceData>> updateWorkerService({
    required WorkerServiceData workerService,
  }) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.workerServiceEndpoint}/${workerService.workerObjectId}',
        data: workerService.toJson(),
      );

      final updatedWorkerService = WorkerServiceData.fromJson(response.data);
      return Right(updatedWorkerService);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to update worker service details. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_SERVICE_UPDATE_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }
} 