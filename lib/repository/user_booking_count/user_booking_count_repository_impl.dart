import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/user_booking_count/user_booking_count_request_model.dart';
import '../../models/user_booking_count/user_booking_count_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'user_booking_count_repository.dart';

class UserBookingCountRepositoryImpl implements UserBookingCountRepository {
  final Dio _dio;

  UserBookingCountRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, UserBookingCountResponseModel>> getUserBookingCount({
    required UserBookingCountRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.userBookingCountEndpoint,
        queryParameters: request.toQueryParams(),
      );

      final apiResponse = UserBookingCountResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to get user booking count. Please try again.',
          error: ErrorDetails(
            code: 'USER_BOOKING_COUNT_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, UserBookingCountResponseModel>> getUserBookingCountById({
    required String userId,
  }) async {
    final request = UserBookingCountRequestModel(userId: userId);
    return await getUserBookingCount(request: request);
  }
} 