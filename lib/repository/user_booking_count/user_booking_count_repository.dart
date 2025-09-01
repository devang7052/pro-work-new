import 'package:dartz/dartz.dart';
import '../../models/user_booking_count/user_booking_count_request_model.dart';
import '../../models/user_booking_count/user_booking_count_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class UserBookingCountRepository {
  /// Get booking count for a specific user
  /// 
  /// Takes UserBookingCountRequestModel and returns either:
  /// - Right(UserBookingCountResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, UserBookingCountResponseModel>> getUserBookingCount({
    required UserBookingCountRequestModel request,
  });

  /// Get booking count with direct user ID parameter for convenience
  Future<Either<ErrorResponseModel, UserBookingCountResponseModel>> getUserBookingCountById({
    required String userId,
  });
} 