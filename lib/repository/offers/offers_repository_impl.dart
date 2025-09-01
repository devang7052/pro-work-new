import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/offers/offers_request_model.dart';
import '../../models/offers/offers_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'offers_repository.dart';

class OffersRepositoryImpl implements OffersRepository {
  final Dio _dio;

  OffersRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, OffersResponseModel>> getAllOffers({
    required OffersRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        ApiConstants.offersEndpoint,
      );

      final apiResponse = OffersResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch offers. Please try again.',
          error: ErrorDetails(
            code: 'OFFERS_FETCH_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }
} 