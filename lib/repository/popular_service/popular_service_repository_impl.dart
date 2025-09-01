import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/popular_service/popular_service_request_model.dart';
import '../../models/popular_service/popular_service_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'popular_service_repository.dart';

class PopularServiceRepositoryImpl implements PopularServiceRepository {
  final Dio _dio;

  PopularServiceRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, PopularServiceResponseModel>> getPopularServices({
    required PopularServiceRequestModel request,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (request.limit != null) {
        queryParams['limit'] = request.limit;
      }

      final response = await _dio.get(
        ApiConstants.popularServiceEndpoint,
        queryParameters: queryParams,
      );

      final apiResponse = PopularServiceResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch popular services. Please try again.',
          error: ErrorDetails(
            code: 'POPULAR_SERVICE_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, PopularServiceResponseModel>> getPopularServicesByLimit({
    int? limit,
  }) async {
    final request = PopularServiceRequestModel(
      limit: limit,
    );
    return await getPopularServices(request: request);
  }
} 