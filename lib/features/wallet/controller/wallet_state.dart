import 'package:equatable/equatable.dart';
import '../../../models/wallet/wallet_balance_response_model.dart';
import '../../../models/wallet/wallet_transaction_response_model.dart';

class WalletState extends Equatable {
  final bool isLoadingBalance;
  final bool isLoadingTransactions;
  final bool isLoadingMoreTransactions;
  final WalletBalanceResponseModel? balanceData;
  final WalletTransactionResponseModel? transactionData;
  final List<WalletTransactionData> allTransactions;
  final int currentPage;
  final bool hasMoreTransactions;
  final String? errorMessage;
  final bool hasError;
  final bool isDataCached;

  const WalletState({
    this.isLoadingBalance = false,
    this.isLoadingTransactions = false,
    this.isLoadingMoreTransactions = false,
    this.balanceData,
    this.transactionData,
    this.allTransactions = const [],
    this.currentPage = 0,
    this.hasMoreTransactions = true,
    this.errorMessage,
    this.hasError = false,
    this.isDataCached = false,
  });

  WalletState copyWith({
    bool? isLoadingBalance,
    bool? isLoadingTransactions,
    bool? isLoadingMoreTransactions,
    WalletBalanceResponseModel? balanceData,
    WalletTransactionResponseModel? transactionData,
    List<WalletTransactionData>? allTransactions,
    int? currentPage,
    bool? hasMoreTransactions,
    String? errorMessage,
    bool? hasError,
    bool? isDataCached,
  }) {
    return WalletState(
      isLoadingBalance: isLoadingBalance ?? this.isLoadingBalance,
      isLoadingTransactions: isLoadingTransactions ?? this.isLoadingTransactions,
      isLoadingMoreTransactions: isLoadingMoreTransactions ?? this.isLoadingMoreTransactions,
      balanceData: balanceData ?? this.balanceData,
      transactionData: transactionData ?? this.transactionData,
      allTransactions: allTransactions ?? this.allTransactions,
      currentPage: currentPage ?? this.currentPage,
      hasMoreTransactions: hasMoreTransactions ?? this.hasMoreTransactions,
      errorMessage: errorMessage,
      hasError: hasError ?? this.hasError,
      isDataCached: isDataCached ?? this.isDataCached,
    );
  }

  @override
  List<Object?> get props => [
    isLoadingBalance,
    isLoadingTransactions,
    isLoadingMoreTransactions,
    balanceData,
    transactionData,
    allTransactions,
    currentPage,
    hasMoreTransactions,
    errorMessage,
    hasError,
    isDataCached,
  ];

  // Helper getters
  bool get hasBalanceData => balanceData != null && balanceData!.hasData;
  bool get hasTransactionData => allTransactions.isNotEmpty;
  double get currentBalance => balanceData?.totalAmount ?? 0.0;
  List<WalletTransactionData> get transactions => allTransactions;
} 