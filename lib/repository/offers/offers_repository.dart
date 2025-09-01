import 'package:dartz/dartz.dart';
import '../../models/offers/offers_request_model.dart';
import '../../models/offers/offers_response_model.dart';
import '../../models/authentication/error_model.dart';

abstract class OffersRepository {
  /// Get all offers from database
  /// 
  /// Takes OffersRequestModel (with optional pagination) and returns either:
  /// - Right(OffersResponseModel) on success with list of offers
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, OffersResponseModel>> getAllOffers({
    required OffersRequestModel request,
  });
} 