import 'package:dartz/dartz.dart';
import '../../models/user_booking/user_booking_request_model.dart';
import '../../models/user_booking/user_booking_response_model.dart';
import '../../models/worker_booking/worker_booking_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../models/user_booking/add_user_booking_request.dart';

abstract class UserBookingRepository {
  /// Fetches user booking data by user ID with pagination support
  /// 
  /// Takes UserBookingRequestModel and returns either:
  /// - Right(UserBookingResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, UserBookingResponseModel>> getUserBookings({
    required UserBookingRequestModel request,
  });

  /// Alternative method with direct user ID parameter and pagination
  Future<Either<ErrorResponseModel, UserBookingResponseModel>> getUserBookingsById({
    required String userId,
    int page = 1,
    int limit = 10,
  });

  /// Checks if a user has booked services from a specific worker
  /// 
  /// Takes userId and workerId and returns either:
  /// - Right(bool) - true if user has booked this worker, false otherwise
  /// - Left(ErrorResponseModel) on failure/error
  Future<Either<ErrorResponseModel, bool>> isUserBookedThisWorker({
    required String userId,
    required String workerId,
  });

  /// Fetches worker booking data by worker ID with pagination support
  ///
  /// Takes workerId, page, and limit and returns either:
  /// - Right(WorkerBookingResponseModel) on success with user address and phone
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WorkerBookingResponseModel>> getWorkerBookings({
    required String workerId,
    int page,
    int limit,
  });

  // Add a new user booking (mock for now)
  Future<Either<ErrorResponseModel, bool>> addUserBooking({
    required AddUserBookingRequest request,
  });
} 