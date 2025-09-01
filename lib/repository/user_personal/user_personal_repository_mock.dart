import 'package:dartz/dartz.dart';
import '../../models/user_personal/user_personal_request_model.dart';
import '../../models/user_personal/user_personal_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'user_personal_repository.dart';

class UserPersonalRepositoryMock implements UserPersonalRepository {
  final Duration _networkDelay;

  UserPersonalRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> getUserPersonalData({
    required UserPersonalRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed
    if (request.userId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User ID cannot be empty',
          ),
        ),
      );
    }

    // Return mock success response
    return Right(
      UserPersonalResponseModel(
        success: true,
        data: null,
        
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> getUserPersonalDataById({
    required String userId,
  }) async {
    final request = UserPersonalRequestModel(userId: userId);
    return await getUserPersonalData(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> updateUserPersonalData({
    required UserPersonalRequestModel request,
    required String name,
    required String email,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed
    if (request.userId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User ID cannot be empty',
          ),
        ),
      );
    }

    if (name.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Name is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Name cannot be empty',
          ),
        ),
      );
    }

    if (email.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Email is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Email cannot be empty',
          ),
        ),
      );
    }

    // Return mock success response
    return Right(
      UserPersonalResponseModel(
        success: true,
        data: UserPersonalData(
          id: 'mock_profile_id_${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          email: email,
          isPersonal: true,
          userObjectId: request.userId,
        ),
        message: 'Profile updated successfully',
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> updateUserPersonalDataByParams({
    required String userId,
    required String name,
    required String email,
  }) async {
    final request = UserPersonalRequestModel(userId: userId);
    return await updateUserPersonalData(
      request: request,
      name: name,
      email: email,
    );
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario',
        'input': {'userId': 'user123'},
        'expected': 'success: true, data: present',
      },
      {
        'description': 'Validation error',
        'input': {'userId': ''},
        'expected': 'Error: VALIDATION_ERROR',
      },
      {
        'description': 'Update success scenario',
        'input': {'userId': 'user123', 'name': 'John Doe', 'email': 'john@example.com'},
        'expected': 'success: true, data: updated',
      },
      {
        'description': 'Update validation error - empty name',
        'input': {'userId': 'user123', 'name': '', 'email': 'john@example.com'},
        'expected': 'Error: VALIDATION_ERROR',
      },
    ];
  }
} 