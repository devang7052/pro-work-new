import 'dart:async';
 
 
import '../../../models/wallet/wallet_transaction_response_model.dart';
 
import '../../../repository/wallet/wallet_repository.dart';
import 'wallet_state.dart';

class WalletController {
  final WalletRepository _repository;
  final StreamController<WalletState> _stateController;
  
  Stream<WalletState> get stateStream => _stateController.stream;
  WalletState _currentState = const WalletState();
  WalletState get currentState => _currentState;

  // Pagination constants
  static const int _pageSize = 10;

  // Cache variables
  static final Map<String, double> _balanceCache = {};
  static final Map<String, List<WalletTransactionData>> _transactionCache = {};
  static final Map<String, DateTime> _cacheTimestamp = {};
  static const Duration _cacheExpiration = Duration(minutes: 5);

  WalletController({required WalletRepository repository})
      : _repository = repository,
        _stateController = StreamController<WalletState>.broadcast() {
    // Initialize with default state
    _stateController.add(const WalletState());
  }

  /// Check if cached data is still valid
  bool _isCacheValid(String userId) {
    final timestamp = _cacheTimestamp[userId];
    if (timestamp == null) return false;
    return DateTime.now().difference(timestamp) < _cacheExpiration;
  }

  /// Load cached data if available and valid
  void _loadCachedData(String userId) {
    if (_isCacheValid(userId)) {
      final cachedBalance = _balanceCache[userId];
      final cachedTransactions = _transactionCache[userId] ?? <WalletTransactionData>[];
      
      if (cachedBalance != null || cachedTransactions.isNotEmpty) {
        _currentState = _currentState.copyWith(
          allTransactions: cachedTransactions,
          isDataCached: true,
          hasMoreTransactions: cachedTransactions.length >= _pageSize,
        );
        _stateController.add(_currentState);
      }
    }
  }

  /// Cache data
  void _cacheData(String userId, {double? balance, List<WalletTransactionData>? transactions}) {
    _cacheTimestamp[userId] = DateTime.now();
    if (balance != null) {
      _balanceCache[userId] = balance;
    }
    if (transactions != null) {
      _transactionCache[userId] = transactions;
    }
  }

  /// Clear cache for user
  void _clearCache(String userId) {
    _balanceCache.remove(userId);
    _transactionCache.remove(userId);
    _cacheTimestamp.remove(userId);
  }

  /// Fetch wallet balance for a specific user
  Future<void> fetchWalletBalance({required String userId}) async {
    try {
      // Update state to loading
      _currentState = _currentState.copyWith(
        isLoadingBalance: true,
        hasError: false,
        errorMessage: null,
      );
      _stateController.add(_currentState);

      final result = await _repository.getWalletBalanceByUserId(userId: userId);

      result.fold(
        (error) {
          // Handle error
          _currentState = _currentState.copyWith(
            isLoadingBalance: false,
            hasError: true,
            errorMessage: error.message,
          );
          _stateController.add(_currentState);
        },
        (response) {
          // Handle success
          final balance = response.totalAmount ?? 0.0;
          _cacheData(userId, balance: balance);
          
          _currentState = _currentState.copyWith(
            isLoadingBalance: false,
            balanceData: response,
            hasError: false,
            errorMessage: null,
          );
          _stateController.add(_currentState);
        },
      );
    } catch (e) {
      // Handle unexpected error
      _currentState = _currentState.copyWith(
        isLoadingBalance: false,
        hasError: true,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
      _stateController.add(_currentState);
    }
  }

  /// Fetch wallet transactions for a specific user (initial load)
  Future<void> fetchWalletTransactions({required String userId, bool isRefresh = false}) async {
    try {
      // Update state to loading
      _currentState = _currentState.copyWith(
        isLoadingTransactions: true,
        hasError: false,
        errorMessage: null,
        currentPage: 0,
      );
      _stateController.add(_currentState);

      final result = await _repository.getWalletTransactionsByUserId(
        userId: userId,
        limit: _pageSize,
        offset: 0,
      );

      result.fold(
        (error) {
          // Handle error
          _currentState = _currentState.copyWith(
            isLoadingTransactions: false,
            hasError: true,
            errorMessage: error.message,
          );
          _stateController.add(_currentState);
        },
        (response) {
          // Handle success - filter out any expired transactions
          final allTransactions = response.transactions ?? [];
          final validTransactions = allTransactions.where((t) => 
            t.transactionType.toLowerCase() == 'credit' || 
            t.transactionType.toLowerCase() == 'debit'
          ).toList();
          
          final hasMore = validTransactions.length >= _pageSize;
          
          if (!isRefresh) {
            _cacheData(userId, transactions: validTransactions);
          }
          
          _currentState = _currentState.copyWith(
            isLoadingTransactions: false,
            transactionData: response,
            allTransactions: validTransactions,
            currentPage: 1,
            hasMoreTransactions: hasMore,
            hasError: false,
            errorMessage: null,
            isDataCached: !isRefresh,
          );
          _stateController.add(_currentState);
        },
      );
    } catch (e) {
      // Handle unexpected error
      _currentState = _currentState.copyWith(
        isLoadingTransactions: false,
        hasError: true,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
      _stateController.add(_currentState);
    }
  }

  /// Load more transactions (pagination)
  Future<void> loadMoreTransactions({required String userId}) async {
    if (_currentState.isLoadingMoreTransactions || !_currentState.hasMoreTransactions) {
      return;
    }

    try {
      // Update state to loading more
      _currentState = _currentState.copyWith(
        isLoadingMoreTransactions: true,
        hasError: false,
        errorMessage: null,
      );
      _stateController.add(_currentState);

      final offset = _currentState.currentPage * _pageSize;
      final result = await _repository.getWalletTransactionsByUserId(
        userId: userId,
        limit: _pageSize,
        offset: offset,
      );

      result.fold(
        (error) {
          // Handle error
          _currentState = _currentState.copyWith(
            isLoadingMoreTransactions: false,
            hasError: true,
            errorMessage: error.message,
          );
          _stateController.add(_currentState);
        },
        (response) {
          // Handle success - filter out any expired transactions
          final newTransactions = response.transactions ?? [];
          final validNewTransactions = newTransactions.where((t) => 
            t.transactionType.toLowerCase() == 'credit' || 
            t.transactionType.toLowerCase() == 'debit'
          ).toList();
          
          final allTransactions = [..._currentState.allTransactions, ...validNewTransactions];
          final hasMore = validNewTransactions.length >= _pageSize;
          
          // Update cache with all transactions
          _cacheData(userId, transactions: allTransactions);
          
          _currentState = _currentState.copyWith(
            isLoadingMoreTransactions: false,
            allTransactions: allTransactions,
            currentPage: _currentState.currentPage + 1,
            hasMoreTransactions: hasMore,
            hasError: false,
            errorMessage: null,
          );
          _stateController.add(_currentState);
        },
      );
    } catch (e) {
      // Handle unexpected error
      _currentState = _currentState.copyWith(
        isLoadingMoreTransactions: false,
        hasError: true,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
      _stateController.add(_currentState);
    }
  }

  /// Fetch both balance and transactions for a user
  Future<void> fetchWalletData({required String userId, bool useCache = true}) async {
    // Load cached data first if available and requested
    if (useCache) {
      _loadCachedData(userId);
    }
    
    await Future.wait([
      fetchWalletBalance(userId: userId),
      fetchWalletTransactions(userId: userId, isRefresh: !useCache),
    ]);
  }

  /// Refresh wallet data (clear cache and reload)
  Future<void> refreshWalletData({required String userId}) async {
    _clearCache(userId);
    await fetchWalletData(userId: userId, useCache: false);
  }

  /// Apply a successful deposit by creating a credit transaction and updating balance
  Future<void> applyDeposit({
    required String userId,
    required double amountInInr,
    String? description,
  }) async {
    // Create credit transaction first
    final txResult = await _repository.updateWalletTransactionByParams(
      userId: userId,
      amount: amountInInr,
      transactionType: 'Credit',
      description: description ?? 'Wallet top-up',
      transactionDate: DateTime.now(),
    );

    // If transaction creation fails, surface error and return
    final bool txOk = txResult.isRight();
    if (!txOk) {
      txResult.fold((err) {
        _currentState = _currentState.copyWith(
          hasError: true,
          errorMessage: err.message,
        );
        _stateController.add(_currentState);
      }, (_) {});
      return;
    }

    // Compute new balance based on current state (fallback to 0)
    final double currentBalance = _currentState.balanceData?.totalAmount ?? _balanceCache[userId] ?? 0.0;
    final double newBalance = (currentBalance + amountInInr);

    // Update balance
    final balResult = await _repository.updateWalletBalanceByParams(
      userId: userId,
      totalAmount: newBalance,
    );

    final bool balOk = balResult.isRight();
    if (!balOk) {
      balResult.fold((err) {
        _currentState = _currentState.copyWith(
          hasError: true,
          errorMessage: err.message,
        );
        _stateController.add(_currentState);
      }, (_) {});
      return;
    }

    // Reload wallet data
    await refreshWalletData(userId: userId);
  }

  /// Apply a successful withdrawal by creating a debit transaction and updating balance
  Future<void> applyWithdrawal({
    required String userId,
    required double amountInInr,
    String? description,
    String? utr,
  }) async {
    // Check if user has sufficient balance
    final double currentBalance = _currentState.balanceData?.totalAmount ?? _balanceCache[userId] ?? 0.0;
    if (currentBalance < amountInInr) {
      _currentState = _currentState.copyWith(
        hasError: true,
        errorMessage: 'Insufficient balance for withdrawal',
      );
      _stateController.add(_currentState);
      return;
    }

    // Create debit transaction first
    final String transactionDescription = description ?? 'Withdrawal to bank account';
    final String finalDescription = utr != null ? '$transactionDescription (UTR: $utr)' : transactionDescription;
    
    final txResult = await _repository.updateWalletTransactionByParams(
      userId: userId,
      amount: amountInInr,
      transactionType: 'Debit',
      description: finalDescription,
      transactionDate: DateTime.now(),
    );

    // If transaction creation fails, surface error and return
    final bool txOk = txResult.isRight();
    if (!txOk) {
      txResult.fold((err) {
        _currentState = _currentState.copyWith(
          hasError: true,
          errorMessage: err.message,
        );
        _stateController.add(_currentState);
      }, (_) {});
      return;
    }

    // Compute new balance (subtract withdrawal amount)
    final double newBalance = (currentBalance - amountInInr);

    // Update balance
    final balResult = await _repository.updateWalletBalanceByParams(
      userId: userId,
      totalAmount: newBalance,
    );

    final bool balOk = balResult.isRight();
    if (!balOk) {
      balResult.fold((err) {
        _currentState = _currentState.copyWith(
          hasError: true,
          errorMessage: err.message,
        );
        _stateController.add(_currentState);
      }, (_) {});
      return;
    }

    // Reload wallet data
    await refreshWalletData(userId: userId);
  }

  /// Clear error state
  void clearError() {
    _currentState = _currentState.copyWith(
      hasError: false,
      errorMessage: null,
    );
    _stateController.add(_currentState);
  }

  /// Dispose the controller
  void dispose() {
    _stateController.close();
  }
} 