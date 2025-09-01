import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controller/wallet_controller.dart';
import '../controller/wallet_state.dart';
import '../../../models/wallet/wallet_transaction_response_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/responsive_helper.dart';
import '../widgets/wallet_header_widget.dart';
import '../widgets/balance_card_widget.dart';
import '../widgets/transaction_header_widget.dart';
import '../widgets/transaction_card_widget.dart';
import '../widgets/load_more_widget.dart';
import '../widgets/deposit_button_widget.dart';
import '../widgets/empty_transactions_widget.dart';
import '../widgets/error_widget.dart';
import '../../../services/razorpay_services.dart';

class WalletScreen extends StatefulWidget {
  final String userId;
  final bool isWorker;

  const WalletScreen({
    super.key,
    required this.userId,
    this.isWorker = false,
  });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  late WalletController _controller;
  late RazorpayService _razorpayService;
  String selectedFilter = 'All Transactions';

  @override
  void initState() {
    super.initState();
    _controller = WalletController(
      repository: AppConfig.createWalletRepository(),
    );
    _razorpayService = RazorpayService();
    _loadWalletData();
  }

  void _loadWalletData() {
    _controller.fetchWalletData(userId: widget.userId);
  }

  @override
  void dispose() {
    _controller.dispose();
    _razorpayService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<WalletState>(
        stream: _controller.stateStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final state = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              await _controller.refreshWalletData(userId: widget.userId);
            },
            color: const Color(0xFF33816C),
            child: Column(
              children: [
                // Yellow Header with Back Button, Wallet Icon, Title and Balance
                WalletHeaderWidget(state: state),
                
                // White Content Section with Transaction History
                Expanded(
                  child: _buildTransactionContent(state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionContent(WalletState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 24, mediumTabletRadius: 28, largeTabletRadius: 32),
          ),
          topRight: Radius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 24, mediumTabletRadius: 28, largeTabletRadius: 32),
          ),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 10, mediumTabletSpacing: 13, largeTabletSpacing: 16)),
          
          // Current Balance Card
          BalanceCardWidget(state: state),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 5, mediumTabletSpacing: 6, largeTabletSpacing: 8)),
          
          // Transaction History Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TransactionHeaderWidget(
                  selectedFilter: selectedFilter,
                  onFilterChanged: (filter) {
                    setState(() {
                      selectedFilter = filter;
                    });
                  },
                ),
                Expanded(
                  child: _buildTransactionsList(state),
                ),
              ],
            ),
          ),
          
          // Withdraw Button at bottom - Fixed position
          Padding(
            padding: ResponsiveHelper.getResponsivePadding(context),
            child: WithdrawButtonWidget(onPressed: _handleWithdraw),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList(WalletState state) {
    if (state.isLoadingTransactions && state.transactions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF33816C)),
      );
    }

    if (state.hasError && state.transactions.isEmpty) {
      return WalletErrorWidget(
        errorMessage: state.errorMessage,
        onRetry: () => _controller.refreshWalletData(userId: widget.userId),
      );
    }

    // Filter transactions based on selected filter
    List<WalletTransactionData> filteredTransactions = _filterTransactions(state.transactions);

    if (filteredTransactions.isEmpty) {
      return EmptyTransactionsWidget(onDeposit: _handleWithdraw);
    }

    return SingleChildScrollView(
      padding: ResponsiveHelper.getResponsivePadding(context),
      child: Column(
        children: [
          // Transactions List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredTransactions.length + (state.hasMoreTransactions ? 1 : 0),
            separatorBuilder: (context, index) => SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 10, mediumTabletSpacing: 11, largeTabletSpacing: 12)),
            itemBuilder: (context, index) {
              if (index == filteredTransactions.length) {
                return LoadMoreWidget(
                  state: state,
                  onLoadMore: () => _controller.loadMoreTransactions(userId: widget.userId),
                );
              }
              final transaction = filteredTransactions[index];
              return TransactionCardWidget(transaction: transaction);
            },
          ),
          
          // Add bottom padding to account for fixed deposit button
          SizedBox(height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 80, mediumTabletHeight: 90, largeTabletHeight: 100)),
        ],
      ),
    );
  }



  Future<void> _handleWithdraw() async {
    final double? amountInInr = await _promptWithdrawAmount();
    if (amountInInr == null) return;
    
    // Check if user has sufficient balance
    final double currentBalance = _controller.currentState.balanceData?.totalAmount ?? 0.0;
    if (currentBalance < amountInInr) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient balance for withdrawal'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final int amountInPaise = (amountInInr * 100).round();

    try {
      // Use the new on-the-go withdrawal with custom bank details form
      final Map<String, dynamic> result = await _razorpayService.startWithdrawalWithBankDetails(
        amount: amountInPaise,
        currency: 'INR',
        purpose: 'worker_withdrawal',
        context: context,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Withdrawal initiated successfully. UTR: ${result['utr'] ?? 'N/A'}'),
            backgroundColor: const Color(0xFF33816C),
          ),
        );
        
        // Update repository balance and transactions
        await _controller.applyWithdrawal(
          userId: widget.userId,
          amountInInr: amountInInr,
          description: 'Withdrawal to bank account',
          utr: result['utr'] as String?,
        );
      } else {
        final String message = (result['message'] ?? 'Withdrawal failed').toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Withdrawal error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }



  Future<double?> _promptWithdrawAmount() async {
    final TextEditingController controller = TextEditingController();
    final double currentBalance = _controller.currentState.balanceData?.totalAmount ?? 0.0;
    
    final double? amount = await showDialog<double>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Enter withdrawal amount (INR)',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available balance: ₹${currentBalance.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'e.g. 500',
                  prefixText: '₹ ',
                  contentPadding: ResponsiveHelper.isTablet(context)
                      ? EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h)
                      : EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                ),
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                final String raw = controller.text.trim();
                final double? parsed = double.tryParse(raw);
                if (parsed == null || parsed <= 0) {
                  Navigator.of(context).pop(null);
                } else if (parsed > currentBalance) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Amount exceeds available balance'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  Navigator.of(context).pop(null);
                } else {
                  Navigator.of(context).pop(parsed);
                }
              },
              child: Text(
                'Withdraw',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                ),
              ),
            ),
          ],
        );
      },
    );
    return amount;
  }

  List<WalletTransactionData> _filterTransactions(List<WalletTransactionData> transactions) {
    switch (selectedFilter) {
      case 'Additions':
        return transactions.where((t) => t.isCredit).toList();
      case 'Deductions':
        return transactions.where((t) => t.isDebit).toList();
      default:
        return transactions;
    }
  }
} 