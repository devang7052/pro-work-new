import 'package:dartz/dartz.dart';
import '../../models/user_address/user_address_request_model.dart';
import '../../models/user_address/user_address_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'user_address_repository.dart';

class UserAddressRepositoryMock implements UserAddressRepository {
  final Duration _networkDelay;

  UserAddressRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, UserAddressResponseModel>> createUserAddress({
    required UserAddressRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation
    if (request.address.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Address is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Address cannot be empty',
          ),
        ),
      );
    }

    if (request.landmark.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Landmark is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Landmark cannot be empty',
          ),
        ),
      );
    }

    if (request.pinCode <= 0 || request.pinCode.toString().length != 6) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Valid PIN code is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'PIN code must be 6 digits',
          ),
        ),
      );
    }

    if (request.userObjectID.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User Object ID cannot be empty',
          ),
        ),
      );
    }

    // Return mock success response
    return Right(
      const UserAddressResponseModel(
        success: true,
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, UserAddressResponseModel>> createUserAddressByParams({
    required String address,
    required String landmark,
    required int pinCode,
    required String userObjectID,
    bool? isAddress,
  }) async {
    final request = UserAddressRequestModel(
      address: address,
      landmark: landmark,
      pinCode: pinCode,
      userObjectID: userObjectID,
      isAddress: isAddress,
    );
    return await createUserAddress(request: request);
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario',
        'input': {
          'address': '123 Test Street',
          'landmark': 'Near Test Mall',
          'pinCode': 123456,
          'userObjectID': '507f1f77bcf86cd799439011'
        },
        'expected': 'success: true',
      },
      {
        'description': 'Empty address validation error',
        'input': {
          'address': '',
          'landmark': 'Near Test Mall',
          'pinCode': 123456,
          'userObjectID': '507f1f77bcf86cd799439011'
        },
        'expected': 'Error: VALIDATION_ERROR - Address cannot be empty',
      },
      {
        'description': 'Invalid PIN code validation error',
        'input': {
          'address': '123 Test Street',
          'landmark': 'Near Test Mall',
          'pinCode': 123,
          'userObjectID': '507f1f77bcf86cd799439011'
        },
        'expected': 'Error: VALIDATION_ERROR - PIN code must be 6 digits',
      },
    ];
  }
} 