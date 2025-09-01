import 'package:dartz/dartz.dart';
import '../../models/user_personal/user_personal_request_model.dart';
import '../../models/user_personal/user_personal_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class UserPersonalRepository {
  /// Fetches user personal data by user ID
  /// 
  /// Takes UserPersonalRequestModel and returns either:
  /// - Right(UserPersonalResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> getUserPersonalData({
    required UserPersonalRequestModel request,
  });

  /// Alternative method with direct user ID parameter
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> getUserPersonalDataById({
    required String userId,
  });

  /// Updates user profile data
  /// 
  /// Takes UserPersonalRequestModel and returns either:
  /// - Right(UserPersonalResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> updateUserPersonalData({
    required UserPersonalRequestModel request,
    required String name,
    required String email,
  });

  /// Alternative method with direct parameters
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> updateUserPersonalDataByParams({
    required String userId,
    required String name,
    required String email,
  });
} 
