import 'package:dartz/dartz.dart';
import '../../models/popular_service/popular_service_request_model.dart';
import '../../models/popular_service/popular_service_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class PopularServiceRepository {
  /// Fetches popular services from the API
  /// 
  /// Takes PopularServiceRequestModel and returns either:
  /// - Right(PopularServiceResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, PopularServiceResponseModel>> getPopularServices({
    required PopularServiceRequestModel request,
  });

  /// Alternative method with direct parameters
  Future<Either<ErrorResponseModel, PopularServiceResponseModel>> getPopularServicesByLimit({
    int? limit,
  });
} 