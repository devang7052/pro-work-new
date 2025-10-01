import 'package:dartz/dartz.dart';
import '../../models/user_booking/user_booking_request_model.dart';
import '../../models/user_booking/user_booking_response_model.dart';
import '../../models/worker_booking/worker_booking_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'user_booking_repository.dart';
import '../../models/user_booking/add_user_booking_request.dart';

class UserBookingRepositoryMock implements UserBookingRepository {
  final Duration _networkDelay;

  UserBookingRepositoryMock({Duration? networkDelay})
    : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, UserBookingResponseModel>> getUserBookings({
    required UserBookingRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed/'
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

    // Generate all mock booking data (simulating a larger dataset)
    final allBookings = _generateAllMockBookings(request.userId);

    // Calculate pagination
    final totalCount = allBookings.length;
    final startIndex = (request.page - 1) * request.limit;
    final endIndex = (startIndex + request.limit).clamp(0, totalCount);

    // Get the current page of bookings
    final pageBookings = allBookings.sublist(
      startIndex.clamp(0, totalCount),
      endIndex,
    );

    // Create pagination metadata
    final pagination = PaginationMetadata.create(
      totalCount: totalCount,
      currentPage: request.page,
      limit: request.limit,
    );

    // Return mock success response with paginated data
    return Right(
      UserBookingResponseModel(
        success: true,
        data: pageBookings,
        message: 'Bookings fetched successfully',
        pagination: pagination,
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, UserBookingResponseModel>>
  getUserBookingsById({
    required String userId,
    int page = 1,
    int limit = 10,
  }) async {
    final request = UserBookingRequestModel(
      userId: userId,
      page: page,
      limit: limit,
    );
    return await getUserBookings(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, bool>> addUserBooking({
    required AddUserBookingRequest request,
  }) async {
    await Future.delayed(_networkDelay);
    if (request.userId.isEmpty || request.workerId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User and Worker IDs are required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Missing identifiers',
          ),
        ),
      );
    }
    return const Right(true);
  }

  @override
  Future<Either<ErrorResponseModel, bool>> isUserBookedThisWorker({
    required String userId,
    required String workerId,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation
    if (userId.isEmpty || workerId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID and Worker ID are required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Both User ID and Worker ID cannot be empty',
          ),
        ),
      );
    }

    // Generate mock booking data to check against
    final allBookings = _generateAllMockBookings(userId);

    // Check if any booking exists for this worker
    final hasBooked = allBookings.any(
      (booking) =>
          booking.workerObjectId == workerId &&
          (booking.paymentStatus == 'Completed' ||
              booking.paymentStatus == 'No Show'),
    );

    return Right(hasBooked);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerBookingResponseModel>>
  getWorkerBookings({
    required String workerId,
    int page = 1,
    int limit = 10,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Simulate error scenarios (10% chance)
    // if (DateTime.now().millisecond % 10 == 0) {
    //   return Left(
    //     const ErrorResponseModel(
    //       success: false,
    //       message: 'Network error occurred',
    //       error: ErrorDetails(
    //         code: 'NETWORK_ERROR',
    //         details: 'Mock network simulation error',
    //       ),
    //     ),
    //   );
    // }

    // Generate all mock booking data for the given worker (simulating a larger dataset)
    final allWorkerBookings = _generateAllMockWorkerBookings(workerId);

    // Calculate pagination
    final totalCount = allWorkerBookings.length;
    final startIndex = (page - 1) * limit;
    final endIndex = (startIndex + limit).clamp(0, totalCount);

    // Get the current page of bookings
    final pageBookings = allWorkerBookings.sublist(
      startIndex.clamp(0, totalCount),
      endIndex,
    );

    // Create pagination metadata
    final pagination = PaginationMetadata.create(
      totalCount: totalCount,
      currentPage: page,
      limit: limit,
    );

    // Return mock success response with paginated data
    return Right(
      WorkerBookingResponseModel(
        success: true,
        data: pageBookings,
        message: 'Worker bookings fetched successfully',
        pagination: pagination,
      ),
    );
  }

  // Generate a larger set of mock booking data for pagination testing
  List<UserBookingData> _generateAllMockBookings(String userId) {
    final services = [
      {
        'category': 'Beauty',
        'service': 'Beautician',
        'shopName': 'Shreya Shah',
      },
      {'category': 'Plumbing', 'service': 'Plumber', 'shopName': 'Rajiv Mehta'},
      {
        'category': 'Religious',
        'service': 'Priest',
        'shopName': 'Sanjiv Shukla',
      },
      {
        'category': 'Carpentry',
        'service': 'Carpenter',
        'shopName': 'Ravi Kumar',
      },
      {
        'category': 'Electrical',
        'service': 'Electrician',
        'shopName': 'Suresh Patel',
      },
      {
        'category': 'Cleaning',
        'service': 'House Help',
        'shopName': 'Meera Devi',
      },
      {'category': 'Painting', 'service': 'Painter', 'shopName': 'Ajay Singh'},
      {'category': 'Education', 'service': 'Tutor', 'shopName': 'Priya Sharma'},
    ];

    final statuses = ['Completed', 'Cancelled', 'No Show', 'Completed'];
    final List<UserBookingData> bookings = [];

    // Generate 25 mock bookings to test pagination
    for (int i = 0; i < 25; i++) {
      final service = services[i % services.length];
      final status = statuses[i % statuses.length];
      final baseAmount = 300 + (i * 50);
      final platformFees = 49;
      final totalAmount = baseAmount + platformFees;

      bookings.add(
        UserBookingData(
          id: 'booking_${i + 1}',
          paymentStatus: status,
          bookingCategory: service['category']!,
          bookingService: service['service']!,
          shopName: service['shopName']!,
          bookingDateTime: DateTime(
            2025,
            6 - (i ~/ 5),
            15 - i,
            9 + (i % 12),
            0,
          ),
          serviceAmount: baseAmount.toString(),
          platformFees: platformFees.toString(),
          totalAmount: totalAmount.toString(),
          userObjectId: userId,
          workerObjectId: 'worker_${i + 1}',
        ),
      );
    }

    // Sort by date (most recent first)
    bookings.sort((a, b) => b.bookingDateTime.compareTo(a.bookingDateTime));

    return bookings;
  }

  List<WorkerBookingData> _generateAllMockWorkerBookings(String workerId) {
    final services = [
      {
        'category': 'Beauty',
        'service': 'Beautician',
        'shopName': 'Shreya Shah',
      },
      {'category': 'Plumbing', 'service': 'Plumber', 'shopName': 'Rajiv Mehta'},
      {
        'category': 'Religious',
        'service': 'Priest',
        'shopName': 'Sanjiv Shukla',
      },
      {
        'category': 'Carpentry',
        'service': 'Carpenter',
        'shopName': 'Ravi Kumar',
      },
      {
        'category': 'Electrical',
        'service': 'Electrician',
        'shopName': 'Suresh Patel',
      },
      {
        'category': 'Cleaning',
        'service': 'House Help',
        'shopName': 'Meera Devi',
      },
      {'category': 'Painting', 'service': 'Painter', 'shopName': 'Ajay Singh'},
      {'category': 'Education', 'service': 'Tutor', 'shopName': 'Priya Sharma'},
    ];

    final statuses = ['Completed', 'Cancelled', 'No Show', 'Completed'];
    final userAddresses = [
      '123 MG Road, Civil Lines, Prayagraj',
      '45 Nehru Colony, Naini, Prayagraj',
      '67 Gandhi Nagar, Mama Bhanja, Prayagraj',
      '89 Shivaji Park, Jhunsi, Prayagraj',
      '12 Rajendra Nagar, Civil Lines, Prayagraj',
    ];
    final userPhones = [
      '+91 9876543210',
      '+91 8765432109',
      '+91 7654321098',
      '+91 6543210987',
      '+91 5432109876',
    ];
    final List<WorkerBookingData> bookings = [];

    // Generate 25 mock bookings with mixed past and upcoming dates
    final now = DateTime.now();
    for (int i = 0; i < 25; i++) {
      final service = services[i % services.length];
      final status = statuses[i % statuses.length];
      final baseAmount = 300 + (i * 50);
      final platformFees = 49;
      final totalAmount = baseAmount + platformFees;

      // Create a mix of past and upcoming bookings
      DateTime bookingDateTime;
      if (i < 10) {
        // Past bookings (last 30 days)
        bookingDateTime = now.subtract(Duration(days: (i + 1) * 3));
      } else if (i < 15) {
        // Today's bookings
        bookingDateTime = now.add(Duration(hours: i - 10));
      } else {
        // Upcoming bookings (next 30 days)
        bookingDateTime = now.add(Duration(days: (i - 15 + 1) * 2));
      }

      bookings.add(
        WorkerBookingData(
          id: 'worker_booking_${workerId}_${i + 1}',
          paymentStatus: status,
          bookingCategory: service['category']!,
          bookingService: service['service']!,
          shopName: service['shopName']!,
          bookingDateTime: bookingDateTime,
          serviceAmount: baseAmount.toString(),
          platformFees: platformFees.toString(),
          totalAmount: totalAmount.toString(),
          userObjectId: 'user_${i + 1}',
          workerObjectId: workerId,
          userAddress: userAddresses[i % userAddresses.length],
          userPhone: userPhones[i % userPhones.length],
        ),
      );
    }

    // Sort by date (most recent first)
    bookings.sort((a, b) => b.bookingDateTime.compareTo(a.bookingDateTime));

    return bookings;
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario - Page 1',
        'input': {'userId': 'user123', 'page': 1, 'limit': 10},
        'expected': 'success: true, data: 10 items, hasMore: true',
      },
      {
        'description': 'Success scenario - Page 3',
        'input': {'userId': 'user123', 'page': 3, 'limit': 10},
        'expected': 'success: true, data: 5 items, hasMore: false',
      },
      {
        'description': 'Validation error',
        'input': {'userId': '', 'page': 1, 'limit': 10},
        'expected': 'Error: VALIDATION_ERROR',
      },
    ];
  }
}
