import 'package:dartz/dartz.dart';
import '../../models/user_address/user_address_request_model.dart';
import '../../models/user_address/user_address_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class UserAddressRepository {
  /// Create new user address
  /// 
  /// Takes UserAddressRequestModel and returns either:
  /// - Right(UserAddressResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, UserAddressResponseModel>> createUserAddress({
    required UserAddressRequestModel request,
  });

  /// Create user address with direct parameters
  Future<Either<ErrorResponseModel, UserAddressResponseModel>> createUserAddressByParams({
    required String address,
    required String landmark,
    required int pinCode,
    required String userObjectID,
    bool? isAddress,
  });
} 