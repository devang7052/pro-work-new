import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/wallet/wallet_balance_request_model.dart';
import '../../models/wallet/wallet_balance_response_model.dart';
import '../../models/wallet/wallet_transaction_request_model.dart';
import '../../models/wallet/wallet_transaction_response_model.dart';
import '../../models/wallet/wallet_balance_update_request_model.dart';
import '../../models/wallet/wallet_balance_update_response_model.dart';
import '../../models/wallet/wallet_transaction_update_request_model.dart';
import '../../models/wallet/wallet_transaction_update_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../utils/constants/api_constants.dart';
import 'wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  final Dio _dio;

  WalletRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, WalletBalanceResponseModel>> getWalletBalance({
    required WalletBalanceRequestModel request,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.walletBalanceEndpoint}/${request.userId}',
      );

      final apiResponse = WalletBalanceResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch wallet balance. Please try again.',
          error: ErrorDetails(
            code: 'WALLET_BALANCE_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WalletTransactionResponseModel>> getWalletTransactions({
    required WalletTransactionRequestModel request,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'userId': request.userId,
      };
      
      if (request.limit != null) {
        queryParams['limit'] = request.limit;
      }
      if (request.offset != null) {
        queryParams['offset'] = request.offset;
      }

      final response = await _dio.get(
        ApiConstants.walletTransactionEndpoint,
        queryParameters: queryParams,
      );

      final apiResponse = WalletTransactionResponseModel.fromJson(response.data);
      
      // Filter out expired transactions and only return credit/debit transactions
      final filteredTransactions = apiResponse.transactions?.where((t) => 
        t.transactionType.toLowerCase() == 'credit' || 
        t.transactionType.toLowerCase() == 'debit'
      ).toList();
      
      final filteredResponse = apiResponse.copyWith(transactions: filteredTransactions);
      return Right(filteredResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to fetch wallet transactions. Please try again.',
          error: ErrorDetails(
            code: 'WALLET_TRANSACTION_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WalletBalanceUpdateResponseModel>> updateWalletBalance({
    required WalletBalanceUpdateRequestModel request,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.walletBalanceUpdateEndpoint,
        data: request.toJson(),
      );
      final data = WalletBalanceUpdateResponseModel.fromJson(response.data as Map<String, dynamic>);
      return Right(data);
    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to update wallet balance.',
          error: ErrorDetails(code: 'WALLET_BALANCE_UPDATE_ERROR', details: e.toString()),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WalletBalanceUpdateResponseModel>> updateWalletBalanceByParams({
    required String userId,
    required double totalAmount,
  }) async {
    final request = WalletBalanceUpdateRequestModel(userId: userId, totalAmount: totalAmount);
    return updateWalletBalance(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WalletTransactionUpdateResponseModel>> updateWalletTransaction({
    required WalletTransactionUpdateRequestModel request,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.walletTransactionUpdateEndpoint,
        data: request.toJson(),
      );
      final data = WalletTransactionUpdateResponseModel.fromJson(response.data as Map<String, dynamic>);
      return Right(data);
    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: 'Failed to update wallet transaction.',
          error: ErrorDetails(code: 'WALLET_TRANSACTION_UPDATE_ERROR', details: e.toString()),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, WalletTransactionUpdateResponseModel>> updateWalletTransactionByParams({
    required String userId,
    required double amount,
    required String transactionType,
    String? description,
    DateTime? transactionDate,
  }) async {
    final request = WalletTransactionUpdateRequestModel(
      userId: userId,
      amount: amount,
      transactionType: transactionType,
      description: description,
      transactionDate: transactionDate,
    );
    return updateWalletTransaction(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WalletBalanceResponseModel>> getWalletBalanceByUserId({
    required String userId,
  }) async {
    final request = WalletBalanceRequestModel(userId: userId);
    return await getWalletBalance(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WalletTransactionResponseModel>> getWalletTransactionsByUserId({
    required String userId,
    int? limit,
    int? offset,
  }) async {
    final request = WalletTransactionRequestModel(
      userId: userId,
      limit: limit,
      offset: offset,
    );
    return await getWalletTransactions(request: request);
  }
} 