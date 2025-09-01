import 'package:dartz/dartz.dart';
import '../../models/worker_service/worker_service_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class WorkerServiceRepository {
  /// Get worker services by worker ID
  /// 
  /// Takes worker ID as string and returns either:
  /// - Right(WorkerServiceResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerServiceResponseModel>> getWorkerServices({
    required String workerId,
  });

  /// Alternative method with direct worker ID parameter
  Future<Either<ErrorResponseModel, WorkerServiceResponseModel>> getWorkerServicesByWorkerId({
    required String workerId,
  });

  /// Update worker service details in the database
  /// 
  /// Takes WorkerServiceData with updated service details and returns either:
  /// - Right(WorkerServiceData) on successful update
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerServiceData>> updateWorkerService({
    required WorkerServiceData workerService,
  });
} 