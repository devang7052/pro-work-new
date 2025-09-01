import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/user_personal/user_personal_request_model.dart';
import '../../models/user_personal/user_personal_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'user_personal_repository.dart';

class UserPersonalRepositoryImpl implements UserPersonalRepository {
  final Dio _dio;

  UserPersonalRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, UserPersonalResponseModel>> getUserPersonalData({
    required UserPersonalRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.userPersonalEndpoint}/${request.userId}',
      );

      final apiResponse = UserPersonalResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch user personal data. Please try again.',
          error: ErrorDetails(
            code: 'USER_PERSONAL_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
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
     try {
      final response = await _dio.put(
        '${ApiConstants.userPersonalEndpoint}/${request.userId}',
        data: {
          'Name': name,
          'Email': email,
          'isPersonal': true,
        },
      );

      final apiResponse = UserPersonalResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Profile update failed. Please try again.',
          error: ErrorDetails(
            code: 'USER_PERSONAL_UPDATE_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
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
} 