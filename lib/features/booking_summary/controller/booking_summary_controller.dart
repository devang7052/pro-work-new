import 'dart:async';
import 'package:flutter/material.dart';
import 'booking_summary_state.dart';
import '../../../utils/checksharedprefrence.dart';
import '../../location/screens/map_selection_screen.dart';
import '../../../services/razorpay_services.dart';
import '../../../repository/wallet/wallet_repository.dart';
import '../../../repository/user_booking/user_booking_repository.dart';
import '../../../repository/worker/worker_repository.dart';
import '../../../models/user_booking/add_user_booking_request.dart';
import '../../../utils/app_config.dart';

class BookingSummaryController {
  final StreamController<BookingSummaryState> _stateController = StreamController<BookingSummaryState>.broadcast();
  BookingSummaryState _currentState;
  RazorpayService? _razorpay;
  late final WalletRepository _walletRepository;
  late final UserBookingRepository _userBookingRepository;
  late final WorkerRepository _workerRepository;

  Stream<BookingSummaryState> get stateStream => _stateController.stream;
  BookingSummaryState get currentState => _currentState;

  BookingSummaryController({
    required String workerId,
    required String workerName,
    required String categoryName,
    required String serviceName,
    required double serviceCharge,
    double additionalCharges = 0.0,
  }) : _currentState = BookingSummaryState.initial(
          workerId: workerId,
          workerName: workerName,
          categoryName: categoryName,
          serviceName: serviceName,
          serviceCharge: serviceCharge,
          additionalCharges: additionalCharges,
        );

  void dispose() {
    _razorpay?.dispose();
    _stateController.close();
  }

  void _updateState(BookingSummaryState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  /// Initialize the controller and load user address
  Future<void> initialize() async {
    _razorpay = RazorpayService();
    _walletRepository = AppConfig.createWalletRepository();
    _userBookingRepository = AppConfig.createUserBookingRepository();
    _workerRepository = AppConfig.createWorkerRepository();
    await _loadUserAddress();
  }

  /// Load user address from shared preferences
  Future<void> _loadUserAddress() async {
    _updateState(_currentState.copyWith(isLoadingLocation: true));
    
    try {
      final address = await CheckSharedPreference.getUserAddress();
      _updateState(_currentState.copyWith(
        userAddress: address.toString(),
        isLoadingLocation: false,
      ));
    } catch (e) {
      _updateState(_currentState.copyWith(
        userAddress: 'Error loading address',
        isLoadingLocation: false,
        errorMessage: 'Failed to load address: $e',
      ));
    }
  }

  /// Handle location tap to open map selection
  void onLocationTap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MapSelectionScreen(
          initialLatitude: null,
          initialLongitude: null,
        ),
      ),
    ).then((_) {
      // Reload address after returning from map selection
      _loadUserAddress();
    });
  }

  /// Handle date selection
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _currentState.selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF33816C),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _updateState(_currentState.copyWith(selectedDate: picked));
    }
  }

  /// Handle time selection
  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF33816C),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // Format time to 12-hour format
      final String formattedTime = picked.format(context);
      _updateState(_currentState.copyWith(selectedTime: formattedTime));
    }
  }

  /// Handle proceed to payment
  Future<void> proceedToPayment(BuildContext context) async {
    if (!_currentState.isReadyToBook) {
      String message = 'Please complete all required fields:';
      if (_currentState.selectedDate == null) message += '\n• Select a date';
      if (_currentState.selectedTime == null) message += '\n• Select a time';
      if (_currentState.userAddress.isEmpty || _currentState.userAddress == 'Loading location...') {
        message += '\n• Set your location';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    _updateState(_currentState.copyWith(isProcessingPayment: true));

    try {
      final int amountInPaise = (_currentState.totalPrice * 100).round();

      final result = await _razorpay!.startPayment(
        amount: amountInPaise,
        currency: 'INR',
        customerDetails: null,
      );

      _updateState(_currentState.copyWith(isProcessingPayment: false));

      if (!context.mounted) return;

      if (result['success'] == true) {
        // Show loading while updating backend/mock state before navigation
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );

        try {
          // Update wallet: add debit transaction and reduce balance for user
          final String? userId = await CheckSharedPreference.getUserId();

          if (userId != null) {
            await _walletRepository.updateWalletTransactionByParams(
              userId: userId,
              amount: _currentState.totalPrice,
              transactionType: 'Debit',
              description: 'Service booking: ${_currentState.serviceName}',
              transactionDate: DateTime.now(),
            );

            // Get current user balance, subtract and update
            final balanceResult = await _walletRepository.getWalletBalanceByUserId(userId: userId);
            balanceResult.fold((_) {}, (balanceResp) async {
              final double currentBal = balanceResp.totalAmount ?? 0.0;
              final double newBal = (currentBal - _currentState.totalPrice);
              await _walletRepository.updateWalletBalanceByParams(
                userId: userId,
                totalAmount: newBal,
              );
            });

            // Also credit the worker's wallet balance
            final workerUserId = await _getWorkerUserId();
            if (workerUserId != null) {
              final workerBalance = await _walletRepository.getWalletBalanceByUserId(userId: workerUserId);
              workerBalance.fold((_) {}, (balanceResp) async {
                final double currentWorkerBal = balanceResp.totalAmount ?? 0.0;
                final double newWorkerBal = (currentWorkerBal + (_currentState.totalPrice * 0.8));
                await _walletRepository.updateWalletBalanceByParams(
                  userId: workerUserId,
                  totalAmount: newWorkerBal,
                );
              });
            }

            // Create user booking
            if (_currentState.selectedDate != null) {
              final DateTime bookingDateTime = _currentState.selectedDate!;
              final request = AddUserBookingRequest(
                userId: userId,
                workerId: _currentState.workerId,
                categoryName: _currentState.categoryName,
                serviceName: _currentState.serviceName,
                bookingDateTime: bookingDateTime,
                userAddress: _currentState.userAddress,
                serviceAmount: _currentState.serviceCharge,
                additionalCharges: _currentState.additionalCharges,
                totalAmount: _currentState.totalPrice,
              );
              await _userBookingRepository.addUserBooking(request: request);
            }
          }
        } finally {
          if (context.mounted) Navigator.of(context).pop();
        }

        // Show success and navigate to home
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Service booked'),
            backgroundColor: Color(0xFF33816C),
          ),
        );
        Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text((result['message'] ?? 'Payment failed').toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      _updateState(_currentState.copyWith(isProcessingPayment: false));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  /// Update additional charges (can be called from pricing widget)
  void updateAdditionalCharges(double additionalCharges) {
    final newTotal = _currentState.serviceCharge + additionalCharges;
    _updateState(_currentState.copyWith(
      additionalCharges: additionalCharges,
      totalPrice: newTotal,
    ));
  }

  /// Clear any error messages
  void clearError() {
    _updateState(_currentState.copyWith(errorMessage: null));
  }

  /// Get worker's user ID by searching for the worker
  Future<String?> _getWorkerUserId() async {
    try {
      // Search for the worker using the worker ID as query
      final result = await _workerRepository.searchWorkersByParams(
        query: _currentState.workerId,
        page: 1,
        limit: 10,
      );

      return result.fold(
        (error) {
          print('Error searching for worker: ${error.message}');
          return null;
        },
        (response) {
          // Find the worker with matching ID
          if (response.workers != null) {
            for (final worker in response.workers!) {
              if (worker.id == _currentState.workerId) {
                return worker.userObjectId;
              }
            }
          }
          return null;
        },
      );
    } catch (e) {
      print('Exception getting worker user ID: $e');
      return null;
    }
  }
} 