import 'package:dartz/dartz.dart';
import '../../models/user_booking_count/user_booking_count_request_model.dart';
import '../../models/user_booking_count/user_booking_count_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'user_booking_count_repository.dart';

class UserBookingCountRepositoryMock implements UserBookingCountRepository {
  final Duration _networkDelay;

  UserBookingCountRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1000);

  @override
  Future<Either<ErrorResponseModel, UserBookingCountResponseModel>> getUserBookingCount({
    required UserBookingCountRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validate userId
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

    // Simulate invalid user ID (non-MongoDB ObjectId format)
    if (!RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(request.userId)) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Invalid user ID format',
          error: ErrorDetails(
            code: 'INVALID_USER_ID',
            details: 'User ID must be a valid MongoDB ObjectId',
          ),
        ),
      );
    }

    // Simulate error scenarios (5% chance)
    if (DateTime.now().millisecond % 20 == 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Database connection error',
          error: ErrorDetails(
            code: 'DATABASE_ERROR',
            details: 'Mock database simulation error',
          ),
        ),
      );
    }

    // Generate mock booking count based on user ID
    final bookingCount = _generateMockBookingCount(request.userId);
    
    return Right(
      UserBookingCountResponseModel(
        success: true,
        bookingCount: bookingCount,
        message: 'Booking count retrieved successfully',
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, UserBookingCountResponseModel>> getUserBookingCountById({
    required String userId,
  }) async {
    final request = UserBookingCountRequestModel(userId: userId);
    return await getUserBookingCount(request: request);
  }

  int _generateMockBookingCount(String userId) {
    // Generate deterministic count based on userId hash
    final hash = userId.hashCode.abs();
    
    // Different scenarios based on hash
    final scenarios = [
      0,    // New user with no bookings
      1,    // User with 1 booking
      3,    // User with few bookings
      7,    // User with moderate bookings
      15,   // User with many bookings
      25,   // User with lots of bookings
    ];
    
    return scenarios[hash % scenarios.length];
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Valid user with no bookings',
        'input': {'userId': '507f1f77bcf86cd799439011'},
        'expected': 'success: true, bookingCount: 0',
      },
      {
        'description': 'Valid user with bookings',
        'input': {'userId': '507f1f77bcf86cd799439012'},
        'expected': 'success: true, bookingCount: >0',
      },
      {
        'description': 'Empty user ID',
        'input': {'userId': ''},
        'expected': 'Error: VALIDATION_ERROR',
      },
      {
        'description': 'Invalid user ID format',
        'input': {'userId': 'invalid-id'},
        'expected': 'Error: INVALID_USER_ID',
      },
      {
        'description': 'Valid MongoDB ObjectId format',
        'input': {'userId': '507f1f77bcf86cd799439013'},
        'expected': 'success: true, bookingCount available',
      },
    ];
  }

  // Helper method to get sample valid user IDs for testing
  static List<String> getSampleUserIds() {
    return [
      '507f1f77bcf86cd799439011', // New user (0 bookings)
      '507f1f77bcf86cd799439012', // User with 1 booking
      '507f1f77bcf86cd799439013', // User with few bookings
      '507f1f77bcf86cd799439014', // User with moderate bookings
      '507f1f77bcf86cd799439015', // User with many bookings
      '507f1f77bcf86cd799439016', // User with lots of bookings
    ];
  }
} 