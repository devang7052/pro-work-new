// lib/repositories/authentication/auth_repository_mock.dart
import 'package:dartz/dartz.dart';
import '../../models/authentication/auth_request_model.dart';
import '../../models/authentication/auth_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/checksharedprefrence.dart';
import 'auth_repository.dart';

class AuthRepositoryMock implements AuthRepository {
  // Simulate network delay
  final Duration _networkDelay;

  AuthRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, AuthResponseModel>> login({
    required int phoneNumber,
  }) async {
    final request = AuthRequestModel(phoneNumber: phoneNumber);
    return await loginWithRequest(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, AuthResponseModel>> loginWithRequest({
    required AuthRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validate phone number
    if (request.phoneNumber.toString().length < 10) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Phone number is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Phone number field is missing or invalid',
          ),
        ),
      );
    }

    // Mock different scenarios based on phone number
    return _getMockResponse(request.phoneNumber);
  }

  Either<ErrorResponseModel, AuthResponseModel> _getMockResponse(int phoneNumber) {
    switch (phoneNumber) {
      // New user scenario (user only)
      case 1111111111:
        return Right(
          AuthResponseModel(
            success: true,
            userId: '507f1f77bcf86cd799439011',
            isWorker: false,
          ),
        );

      // Existing user (only in User table)
      case 2222222222:
        return Right(
          AuthResponseModel(
            success: true,
            userId: '507f1f77bcf86cd799439012',
            isWorker: false,
          ),
        );

      // User + Worker (registered as both)
      case 3333333333:
        return Right(
          AuthResponseModel(
            success: true,
            userId: '507f1f77bcf86cd799439013',
            isWorker: true,
          ),
        );

      // Another worker example
      case 4444444444:
        return Right(
          AuthResponseModel(
            success: true,
            userId: '507f1f77bcf86cd799439014',
            isWorker: true,
          ),
        );

      // Error scenario - invalid phone number
      case 9999999999:
        return Left(
          const ErrorResponseModel(
            success: false,
            message: 'Phone number is required',
            error: ErrorDetails(
              code: 'VALIDATION_ERROR',
              details: 'Phone number field is missing or invalid',
            ),
          ),
        );

      // Server error scenario
      case 5555555555:
        return Left(
          const ErrorResponseModel(
            success: false,
            message: 'Internal server error',
            error: ErrorDetails(
              code: 'SERVER_ERROR',
              details: 'Something went wrong on our end',
            ),
          ),
        );

      // Default: New user for any other phone number
      default:
        return Right(
          AuthResponseModel(
            success: true,
            userId: 'mock_user_${phoneNumber}_${DateTime.now().millisecondsSinceEpoch}',
            isWorker: false,
          ),
        );
    }
  }

  // Helper method to get specific mock scenarios for testing
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'phoneNumber': 1111111111,
        'description': 'New user scenario',
        'expected': 'userId only, workerId: null',
      },
      {
        'phoneNumber': 2222222222,
        'description': 'Existing user only',
        'expected': 'userId only, workerId: null',
      },
      {
        'phoneNumber': 3333333333,
        'description': 'User + Worker',
        'expected': 'userId + workerId both present',
      },
      {
        'phoneNumber': 4444444444,
        'description': 'Another User + Worker',
        'expected': 'userId + workerId both present',
      },
      {
        'phoneNumber': 9999999999,
        'description': 'Validation error',
        'expected': 'Error: VALIDATION_ERROR',
      },
      {
        'phoneNumber': 5555555555,
        'description': 'Server error',
        'expected': 'Error: SERVER_ERROR',
      },
    ];
  }
  
  @override
  Future<void> logout() async {
    await CheckSharedPreference.clearAuthData();
    print('✅ AuthRepositoryImpl: User data cleared from SharedPreferences');
  }
}