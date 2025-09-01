// lib/repositories/authentication/auth_repository.dart
import 'package:dartz/dartz.dart';
import '../../models/authentication/auth_request_model.dart';
import '../../models/authentication/auth_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class AuthRepository {
  /// Login or check user status API
  /// 
  /// Takes a phone number and returns either:
  /// - Right(AuthResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, AuthResponseModel>> login({
    required int phoneNumber,
  });

  /// Alternative method with request model
  Future<Either<ErrorResponseModel, AuthResponseModel>> loginWithRequest({
    required AuthRequestModel request,
  });

  /// Logout user: clear all authentication data
  Future<void> logout();
}