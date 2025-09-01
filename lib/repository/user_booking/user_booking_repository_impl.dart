import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/user_booking/user_booking_request_model.dart';
import '../../models/user_booking/user_booking_response_model.dart';
import '../../models/worker_booking/worker_booking_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'user_booking_repository.dart';
import '../../models/user_booking/add_user_booking_request.dart';

class UserBookingRepositoryImpl implements UserBookingRepository {
  final Dio _dio;

  UserBookingRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, UserBookingResponseModel>> getUserBookings({
    required UserBookingRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.userBookingEndpoint}/${request.userId}',
        queryParameters: {
          'page': request.page,
          'limit': request.limit,
        },
      );

      final apiResponse = UserBookingResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch user bookings. Please try again.',
          error: ErrorDetails(
            code: 'USER_BOOKING_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, UserBookingResponseModel>> getUserBookingsById({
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
    try {
      final response = await _dio.post(
        ApiConstants.userBookingAddEndpoint,
        data: request.toJson(),
      );
      final bool success = response.data['success'] as bool? ?? true;
      return Right(success);
    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to add user booking. Please try again.',
          error: ErrorDetails(
            code: 'USER_BOOKING_ADD_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, bool>> isUserBookedThisWorker({
    required String userId,
    required String workerId,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.userBookingEndpoint}/check-booking',
        queryParameters: {
          'userId': userId,
          'workerId': workerId,
        },
      );

      // Assuming the API returns { "hasBooked": true/false } or similar structure
      final hasBooked = response.data['hasBooked'] as bool? ?? false;
      return Right(hasBooked);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to check booking status. Please try again.',
          error: ErrorDetails(
            code: 'BOOKING_CHECK_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WorkerBookingResponseModel>> getWorkerBookings({
    required String workerId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.workerBookingsEndpoint}/$workerId',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      final apiResponse = WorkerBookingResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch worker bookings. Please try again.',
          error: ErrorDetails(
            code: 'WORKER_BOOKING_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }
} 