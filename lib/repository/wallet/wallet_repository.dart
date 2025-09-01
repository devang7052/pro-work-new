import 'package:dartz/dartz.dart';
import '../../models/wallet/wallet_balance_request_model.dart';
import '../../models/wallet/wallet_balance_response_model.dart';
import '../../models/wallet/wallet_transaction_request_model.dart';
import '../../models/wallet/wallet_transaction_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../models/wallet/wallet_balance_update_request_model.dart';
import '../../models/wallet/wallet_balance_update_response_model.dart';
import '../../models/wallet/wallet_transaction_update_request_model.dart';
import '../../models/wallet/wallet_transaction_update_response_model.dart';

abstract class WalletRepository {
  /// Get wallet balance for a specific user
  /// 
  /// Takes WalletBalanceRequestModel and returns either:
  /// - Right(WalletBalanceResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, WalletBalanceResponseModel>> getWalletBalance({
    required WalletBalanceRequestModel request,
  });

  /// Get wallet transactions for a specific user
  /// 
  /// Takes WalletTransactionRequestModel and returns either:
  /// - Right(WalletTransactionResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  /// 
  /// Only returns credit and debit transactions (no expired transactions)
  Future<Either<ErrorResponseModel, WalletTransactionResponseModel>> getWalletTransactions({
    required WalletTransactionRequestModel request,
  });

  /// Alternative method with direct parameters for balance
  Future<Either<ErrorResponseModel, WalletBalanceResponseModel>> getWalletBalanceByUserId({
    required String userId,
  });

  /// Alternative method with direct parameters for transactions
  /// 
  /// Only returns credit and debit transactions (no expired transactions)
  Future<Either<ErrorResponseModel, WalletTransactionResponseModel>> getWalletTransactionsByUserId({
    required String userId,
    int? limit,
    int? offset,
  });

  // Update wallet balance (mock API)
  Future<Either<ErrorResponseModel, WalletBalanceUpdateResponseModel>> updateWalletBalance({
    required WalletBalanceUpdateRequestModel request,
  });

  Future<Either<ErrorResponseModel, WalletBalanceUpdateResponseModel>> updateWalletBalanceByParams({
    required String userId,
    required double totalAmount,
  });

  // Update wallet transaction (mock API)
  Future<Either<ErrorResponseModel, WalletTransactionUpdateResponseModel>> updateWalletTransaction({
    required WalletTransactionUpdateRequestModel request,
  });

  Future<Either<ErrorResponseModel, WalletTransactionUpdateResponseModel>> updateWalletTransactionByParams({
    required String userId,
    required double amount,
    required String transactionType,
    String? description,
    DateTime? transactionDate,
  });
} 