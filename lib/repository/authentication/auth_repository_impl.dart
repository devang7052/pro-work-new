import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/authentication/auth_request_model.dart';
import '../../models/authentication/auth_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import '../../utils/checksharedprefrence.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;

  AuthRepositoryImpl({required Dio dio}) : _dio = dio;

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
    try {
      // Make API call
      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: request.toJson(),
      );

      // Parse success response
      final authResponse = AuthResponseModel.fromJson(response.data);
      return Right(authResponse); // Success case

    } catch (e) {
      // Any error - just return a simple error
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Login failed. Please try again.',
          error: ErrorDetails(
            code: 'LOGIN_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<void> logout() async {
    await CheckSharedPreference.clearAuthData();
    print('✅ AuthRepositoryImpl: User data cleared from SharedPreferences');
  }
}
