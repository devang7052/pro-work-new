import 'package:dartz/dartz.dart';
import '../../models/wallet/wallet_balance_request_model.dart';
import '../../models/wallet/wallet_balance_response_model.dart';
import '../../models/wallet/wallet_transaction_request_model.dart';
import '../../models/wallet/wallet_transaction_response_model.dart';
import '../../models/wallet/wallet_balance_update_request_model.dart';
import '../../models/wallet/wallet_balance_update_response_model.dart';
import '../../models/wallet/wallet_transaction_update_request_model.dart';
import '../../models/wallet/wallet_transaction_update_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'wallet_repository.dart';

class WalletRepositoryMock implements WalletRepository {
  final Duration _networkDelay;

  WalletRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, WalletBalanceResponseModel>> getWalletBalance({
    required WalletBalanceRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed
    if (request.userId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User ID cannot be empty',
          ),
        ),
      );
    }

    // Return mock success response
    return Right(
      WalletBalanceResponseModel(
        success: true,
        totalAmount: 1250.75,
        userId: request.userId,
        lastUpdated: DateTime.now(),
      ),
    );
  }


  @override
  Future<Either<ErrorResponseModel, WalletTransactionResponseModel>> getWalletTransactions({
    required WalletTransactionRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed
    if (request.userId.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User ID cannot be empty',
          ),
        ),
      );
    }

    // Create mock transactions
    final mockTransactions = [
      WalletTransactionData(
        id: 'trans_001',
        userId: request.userId,
        amount: 500.0,
        transactionType: 'Credit',
        transactionDate: DateTime.now().subtract(const Duration(days: 1)),
        description: 'Payment received for service',
      ),
      WalletTransactionData(
        id: 'trans_002',
        userId: request.userId,
        amount: 250.25,
        transactionType: 'Debit',
        transactionDate: DateTime.now().subtract(const Duration(days: 2)),
        description: 'Service booking payment',
      ),
      WalletTransactionData(
        id: 'trans_003',
        userId: request.userId,
        amount: 1000.0,
        transactionType: 'Credit',
        transactionDate: DateTime.now().subtract(const Duration(days: 3)),
        description: 'Wallet recharge',
      ),
    ];

    // Apply limit and offset if provided
    List<WalletTransactionData> filteredTransactions = mockTransactions;
    if (request.limit != null) {
      filteredTransactions = filteredTransactions.take(request.limit!).toList();
    }
    if (request.offset != null) {
      filteredTransactions = filteredTransactions.skip(request.offset!).toList();
    }

    // Return mock success response
    return Right(
      WalletTransactionResponseModel(
        success: true,
        transactions: filteredTransactions,
        totalCount: mockTransactions.length,
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WalletBalanceUpdateResponseModel>> updateWalletBalance({
    required WalletBalanceUpdateRequestModel request,
  }) async {
    await Future.delayed(_networkDelay);

    if (request.userId.isEmpty || request.totalAmount < 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Invalid input',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User ID required and amount must be non-negative',
          ),
        ),
      );
    }

    return Right(
      WalletBalanceUpdateResponseModel(
        success: true,
        totalAmount: request.totalAmount,
        userId: request.userId,
        lastUpdated: DateTime.now(),
      ),
    );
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
    await Future.delayed(_networkDelay);

    if (request.userId.isEmpty || request.amount <= 0 || request.transactionType.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Invalid input',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'User ID, positive amount and transaction type are required',
          ),
        ),
      );
    }

    final created = WalletTransactionData(
      id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      userId: request.userId,
      amount: request.amount,
      transactionType: request.transactionType,
      transactionDate: request.transactionDate ?? DateTime.now(),
      description: request.description,
    );

    return Right(
      WalletTransactionUpdateResponseModel(
        success: true,
        transaction: created,
      ),
    );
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

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario - Balance',
        'input': {'userId': 'user123'},
        'expected': 'success: true, totalAmount: 1250.75',
      },
      {
        'description': 'Success scenario - Transactions',
        'input': {'userId': 'user123', 'limit': 10},
        'expected': 'success: true, transactions: 3 items',
      },
      {
        'description': 'Validation error',
        'input': {'userId': ''},
        'expected': 'Error: VALIDATION_ERROR',
      },
    ];
  }
} 