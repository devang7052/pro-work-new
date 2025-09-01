import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/user_address/user_address_request_model.dart';
import '../../models/user_address/user_address_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'user_address_repository.dart';

class UserAddressRepositoryImpl implements UserAddressRepository {
  final Dio _dio;

  UserAddressRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, UserAddressResponseModel>> createUserAddress({
    required UserAddressRequestModel request,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.userAddressEndpoint,
        data: {
          'Address': request.address,
          'Landmark': request.landmark,
          'PinCode': request.pinCode,
          'isAddress': request.isAddress ?? false,
          'UserObjectID': request.userObjectID,
        },
      );

      final apiResponse = UserAddressResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } on DioException catch (e) {
      // Handle Dio errors specifically
      ErrorResponseModel errorResponse;
      if (e.response != null && e.response!.data != null) {
        // Assuming API returns error in a specific format
        errorResponse = ErrorResponseModel.fromJson(e.response!.data);
      } else {
        errorResponse = const ErrorResponseModel(
          success: false,
          message: 'Network error or unexpected response.',
          error: ErrorDetails(code: 'NETWORK_ERROR', details: 'No response data'),
        );
      }
      return Left(errorResponse);

    } catch (e) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'An unexpected error occurred.',
          error: ErrorDetails(
            code: 'UNKNOWN_ERROR',
            details: 'Unknown error occurred',
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, UserAddressResponseModel>> createUserAddressByParams({
    required String address,
    required String landmark,
    required int pinCode,
    required String userObjectID,
    bool? isAddress,
  }) async {
    final request = UserAddressRequestModel(
      address: address,
      landmark: landmark,
      pinCode: pinCode,
      userObjectID: userObjectID,
      isAddress: isAddress,
    );
    return await createUserAddress(request: request);
  }
} 