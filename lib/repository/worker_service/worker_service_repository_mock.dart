import 'package:dartz/dartz.dart';
import '../../models/worker_service/worker_service_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'worker_service_repository.dart';

class WorkerServiceRepositoryMock implements WorkerServiceRepository {
  final Duration _networkDelay;

  WorkerServiceRepositoryMock({Duration? networkDelay})
    : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, WorkerServiceResponseModel>>
  getWorkerServices({required String workerId}) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed
    if (workerId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Worker ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Worker ID cannot be empty',
          ),
        ),
      );
    }

    // Return mock success response with detailed services matching category_helper structure
    return Right(
      WorkerServiceResponseModel(
        success: true,
        message: 'Worker services retrieved successfully',
        data: WorkerServiceData(
          category: 'beautician',
          services: [
            // Facial Services
            WorkerService(
              serviceName: 'Facial',
              subServices: [
                SubService(
                  service: 'Bridal Facial',
                  details: [
                    ServiceDetail(detail: 'Gold Facial', charge: 1200.0),
                    ServiceDetail(detail: 'Diamond Facial', charge: 1500.0),
                  ],
                ),
                SubService(
                  service: 'Normal Facial',
                  details: [
                    ServiceDetail(detail: 'Normal Facial', charge: 800.0),
                  ],
                ),
              ],
            ),

            // Makeup Services
            WorkerService(
              serviceName: 'Makeup',
              subServices: [
                SubService(
                  service: 'Bridal Makeup',
                  details: [
                    ServiceDetail(detail: 'HD Bridal', charge: 2500.0),
                    ServiceDetail(detail: 'Airbrush Bridal', charge: 2200.0),
                  ],
                ),
                SubService(
                  service: 'Party Makeup',
                  details: [
                    ServiceDetail(detail: 'Light Party', charge: 1200.0),
                    ServiceDetail(detail: 'Heavy Party', charge: 1800.0),
                  ],
                ),
                SubService(
                  service: 'Normal Makeup',
                  details: [
                    ServiceDetail(detail: 'Normal Makeup', charge: 1000.0),
                  ],
                ),
              ],
            ),

            // Waxing Services
            WorkerService(
              serviceName: 'Waxing',
              subServices: [
                SubService(
                  service: 'Full Body Waxing',
                  details: [
                    ServiceDetail(detail: 'Full Body Waxing', charge: 1500.0),
                  ],
                ),
                SubService(
                  service: 'Half Body Waxing',
                  details: [
                    ServiceDetail(detail: 'Half Body Waxing', charge: 900.0),
                  ],
                ),
              ],
            ),

            // Manicure Services
            WorkerService(
              serviceName: 'Manicure',
              subServices: [
                SubService(
                  service: 'Basic Manicure',
                  details: [
                    ServiceDetail(detail: 'Basic Manicure', charge: 400.0),
                  ],
                ),
              ],
            ),

            // Pedicure Services
            WorkerService(
              serviceName: 'Pedicure',
              subServices: [
                SubService(
                  service: 'Basic Pedicure',
                  details: [
                    ServiceDetail(detail: 'Basic Pedicure', charge: 500.0),
                  ],
                ),
              ],
            ),
          ],
          isService: true,
          userObjectId: 'mock_user_id',
          workerObjectId: workerId,
        ),
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WorkerServiceResponseModel>>
  getWorkerServicesByWorkerId({required String workerId}) async {
    return await getWorkerServices(workerId: workerId);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerServiceData>> updateWorkerService({
    required WorkerServiceData workerService,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation checks
    if (workerService.workerObjectId == null ||
        workerService.workerObjectId!.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Worker ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Worker ID cannot be empty',
          ),
        ),
      );
    }

    // Validate category is not empty
    if (workerService.category.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Category is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Category cannot be empty',
          ),
        ),
      );
    }

    // Validate services list is not empty
    if (workerService.services.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Services are required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'At least one service must be provided',
          ),
        ),
      );
    }

    // Validate service charges are positive
    for (final service in workerService.services) {
      for (final subService in service.subServices) {
        for (final detail in subService.details) {
          if (detail.charge < 0) {
            return Left(
              const ErrorResponseModel(
                success: false,
                message: 'Service charges cannot be negative',
                error: ErrorDetails(
                  code: 'VALIDATION_ERROR',
                  details: 'All service charges must be positive values',
                ),
              ),
            );
          }
        }
      }
    }

    // Validate service names are not empty
    for (final service in workerService.services) {
      if (service.serviceName.isEmpty) {
        return Left(
          const ErrorResponseModel(
            success: false,
            message: 'Service names are required',
            error: ErrorDetails(
              code: 'VALIDATION_ERROR',
              details: 'All service names must be provided',
            ),
          ),
        );
      }

      for (final subService in service.subServices) {
        if (subService.service.isEmpty) {
          return Left(
            const ErrorResponseModel(
              success: false,
              message: 'Sub service names are required',
              error: ErrorDetails(
                code: 'VALIDATION_ERROR',
                details: 'All sub service names must be provided',
              ),
            ),
          );
        }

        for (final detail in subService.details) {
          if (detail.detail.isEmpty) {
            return Left(
              const ErrorResponseModel(
                success: false,
                message: 'Service detail names are required',
                error: ErrorDetails(
                  code: 'VALIDATION_ERROR',
                  details: 'All service detail names must be provided',
                ),
              ),
            );
          }
        }
      }
    }

    // Simulate error scenarios (12% chance)
    if (DateTime.now().millisecond % 8 == 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Failed to update worker service details',
          error: ErrorDetails(
            code: 'UPDATE_ERROR',
            details: 'Mock network simulation error during service update',
          ),
        ),
      );
    }

    // Simulate service not found scenario (8% chance) - based on workerObjectId now
    // For mock, we can assume if workerObjectId is 'non_existent_worker', it's not found
    if (workerService.workerObjectId == 'non_existent_worker') {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Worker service not found',
          error: ErrorDetails(
            code: 'NOT_FOUND',
            details: 'Worker service for the provided Worker ID does not exist',
          ),
        ),
      );
    }

    // Simulate successful update
    // Return the updated worker service data
    final updatedWorkerService = workerService;

    return Right(updatedWorkerService);
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario - Beautician services',
        'input': {'workerId': 'worker_123'},
        'expected':
            'success: true, 5 main services (Facial, Makeup, Waxing, Manicure, Pedicure) with detailed sub-services and pricing',
      },
      {
        'description': 'Validation error for empty workerId',
        'input': {'workerId': ''},
        'expected': 'Error: VALIDATION_ERROR',
      },
      {
        'description': 'Worker service not found scenario',
        'input': {'workerId': 'non_existent_worker'},
        'expected': 'Error: NOT_FOUND',
      },
      {
        'description': 'Facial service details',
        'input': {'workerId': 'worker_123', 'service': 'Facial'},
        'expected':
            'Bridal Facial (Gold Facial: ₹1200, Diamond Facial: ₹1500), Normal Facial (₹800)',
      },
      {
        'description': 'Makeup service details',
        'input': {'workerId': 'worker_123', 'service': 'Makeup'},
        'expected':
            'Bridal Makeup (HD: ₹2500, Airbrush: ₹2200), Party Makeup (Light: ₹1200, Heavy: ₹1800), Normal Makeup (₹1000)',
      },
    ];
  }
}
