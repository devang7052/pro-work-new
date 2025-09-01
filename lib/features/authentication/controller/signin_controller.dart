// lib/features/authentication/controller/signin_controller.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proworkandroidapp/utils/routes/app_routes.dart';
import '../../../repository/authentication/auth_repository.dart';
import '../../../services/otp/otp_service.dart';
import '../../../utils/app_config.dart';
import '../../../utils/checksharedprefrence.dart';

class SignInController {
  final AuthRepository _authRepository;
  final OtpService _otpService;
  
  // OTP Management
  String? _generatedOtp;
  int? _currentPhoneNumber;
  DateTime? _otpGeneratedTime;
  static const int _otpExpiryMinutes = 5; // OTP expires after 5 minutes
  static const int _otpResendMinutes = 1; // Can resend after 1 minute
  static const int _otpLength = 6;

  SignInController({
    AuthRepository? authRepository,
    OtpService? otpService,
  }) : _authRepository = authRepository ?? AppConfig.createAuthRepository(),
       _otpService = otpService ?? AppConfig.createOtpService();

  // Phone number validation
  bool isValidPhoneNumber(String phoneNumber) {
    return phoneNumber.length == 10 && int.tryParse(phoneNumber) != null;
  }

  // OTP validation
  bool isValidOtp(String otp) {
    return otp.length == _otpLength && int.tryParse(otp) != null;
  }

  // Generate and send OTP
  Future<bool> sendOtp(int phoneNumber) async {
    try {
      // Clear any existing OTP
      await _clearOtpData();
      
      // Generate 6-digit OTP
      // final Random random = Random();
      // _generatedOtp = (100000 + random.nextInt(900000)).toString();
      _generatedOtp = '123456';
      _currentPhoneNumber = phoneNumber;
      _otpGeneratedTime = DateTime.now();
      
      // Store OTP data in local storage
      await _storeOtpData();
      
      // Call service to send OTP (mocked for now)
      final bool smsSent = await _otpService.sendOtp(
        phoneNumber: phoneNumber,
        otp: _generatedOtp!,
      );
      
      if (smsSent) {
        print('🔐 CONTROLLER: OTP sent to $phoneNumber');
        print('📱 Your OTP is: $_generatedOtp (This log will be removed in production)');
        return true;
      } else {
        await _clearOtpData();
        return false;
      }
    } catch (e) {
      print('❌ Error sending OTP: $e');
      await _clearOtpData();
      return false;
    }
  }

  // Verify OTP and complete login flow
  Future<Map<String, dynamic>> verifyOtpAndLogin(String enteredOtp) async {
    try {
      // Check if OTP data exists
      if (_generatedOtp == null || _currentPhoneNumber == null || _otpGeneratedTime == null) {
        await _loadOtpDataFromStorage();
        if (_generatedOtp == null || _currentPhoneNumber == null || _otpGeneratedTime == null) {
          return {
            'success': false,
            'message': 'Session expired. Please restart the process.',
          };
        }
      }

      // Check if OTP is expired
      if (isOtpExpired()) {
        await _clearOtpData();
        return {
          'success': false,
          'message': 'OTP has expired. Please request a new one.',
        };
      }

      // Validate OTP format
      if (!isValidOtp(enteredOtp)) {
        return {
          'success': false,
          'message': 'Invalid OTP format. Please enter 6 digits.',
        };
      }

      // Verify OTP
      if (_generatedOtp != enteredOtp) {
        return {
          'success': false,
          'message': 'Invalid OTP. Please check and try again.',
        };
      }

      // OTP is valid, now complete login flow by calling auth repository
      final result = await _authRepository.login(phoneNumber: _currentPhoneNumber!);

      return result.fold(
        // Error case
        (error) => {
          'success': false,
          'message': error.message,
        },
        // Success case
        (authResponse) async {
          // Store user data in SharedPreferences
          await _storeUserData(authResponse);
          
          // Clear OTP data after successful authentication
          await _clearOtpData();
          
          return {
            'success': true,
            'message': 'Login successful',
            'userId': authResponse.userId,
            'isWorker': authResponse.isWorker,
          };
        },
      );
    } catch (e) {
      return {
        'success': false,
        'message': 'Verification failed: ${e.toString()}',
      };
    }
  }

  // Resend OTP
  Future<bool> resendOtp() async {
    if (_currentPhoneNumber == null) {
      await _loadOtpDataFromStorage();
      if (_currentPhoneNumber == null) {
        return false;
      }
    }
    
    return await sendOtp(_currentPhoneNumber!);
  }

  // Check if OTP is expired
  bool isOtpExpired() {
    if (_otpGeneratedTime == null) return true;
    
    final now = DateTime.now();
    final expiryTime = _otpGeneratedTime!.add(Duration(minutes: _otpExpiryMinutes));
    return now.isAfter(expiryTime);
  }

  // Get remaining OTP time
  Duration? getRemainingOtpTime() {
    if (_otpGeneratedTime == null) return null;
    
    final now = DateTime.now();
    final expiryTime = _otpGeneratedTime!.add(Duration(minutes: _otpExpiryMinutes));
    
    if (now.isAfter(expiryTime)) {
      return Duration.zero;
    }
    
    return expiryTime.difference(now);
  }

  // Format remaining time as string
  String formatRemainingTime(Duration remainingTime) {
    final int minutes = remainingTime.inMinutes;
    final int seconds = remainingTime.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Format phone number for display
  String formatPhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 10) {
      return '${phoneNumber.substring(0, 5)} ${phoneNumber.substring(5)}';
    }
    return phoneNumber;
  }

  // Format phone number from int
  String formatPhoneNumberFromInt(int phoneNumber) {
    final String phoneStr = phoneNumber.toString();
    if (phoneStr.length == 10) {
      return '${phoneStr.substring(0, 5)} ${phoneStr.substring(5)}';
    }
    return phoneStr;
  }

  // Logout user: clear all authentication data
  Future<void> logoutUser() async {
    await _authRepository.logout();
    await _clearOtpData(); // Also clear any lingering OTP data
  }

  // Check if resending is allowed (after 1 minute)
  bool canResendOtp() {
    if (_otpGeneratedTime == null) return true;
    
    final now = DateTime.now();
    final resendTime = _otpGeneratedTime!.add(Duration(minutes: _otpResendMinutes));
    return now.isAfter(resendTime);
  }

  // Get remaining time until resend is allowed
  Duration? getRemainingResendTime() {
    if (_otpGeneratedTime == null) return null;
    
    final now = DateTime.now();
    final resendTime = _otpGeneratedTime!.add(Duration(minutes: _otpResendMinutes));
    
    if (now.isAfter(resendTime)) {
      return Duration.zero;
    }
    
    return resendTime.difference(now);
  }

  // Show snackbar
  void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFE53E3E) : const Color(0xFF38A169),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.all(16),
        elevation: 8,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  // Navigation methods
  void navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
    );
  }

  void navigateToOtpVerification(BuildContext context, int phoneNumber, String message) {
    Navigator.pushNamed(
      context,
      AppRoutes.otpVerification,
      arguments: {
        'phoneNumber': phoneNumber,
        'message': message,
      },
    );
  }

  void navigateBackToSignIn(BuildContext context) {
    Navigator.pop(context);
  }

  // New method to handle skip navigation based on location status
  Future<void> handleSkipNavigation(BuildContext context) async {
    final bool isAddressSaved = await CheckSharedPreference.isAddressSaved();
    if (isAddressSaved) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.locationSelection,
        (route) => false,
      );
    }
  }

  // Private helper methods for OTP data management
  Future<void> _storeOtpData() async {
    if (_generatedOtp != null && _currentPhoneNumber != null && _otpGeneratedTime != null) {
      await CheckSharedPreference.storeOtpData(
        otp: _generatedOtp!,
        phoneNumber: _currentPhoneNumber!,
        timestamp: _otpGeneratedTime!.millisecondsSinceEpoch,
      );
    }
  }

  Future<void> _loadOtpDataFromStorage() async {
    final data = await CheckSharedPreference.loadOtpData();
    _generatedOtp = data['stored_otp'] as String?;
    _currentPhoneNumber = data['otp_phone_number'] as int?;
    final timestamp = data['otp_timestamp'] as int?;
    if (timestamp != null) {
      _otpGeneratedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    }
  }

  Future<void> _clearOtpData() async {
    _generatedOtp = null;
    _currentPhoneNumber = null;
    _otpGeneratedTime = null;
    
    await CheckSharedPreference.clearOtpData();
  }

  Future<void> _storeUserData(dynamic authResponse) async {
    await CheckSharedPreference.storeUserData(
      userId: authResponse.userId,
      phoneNumber: _currentPhoneNumber!,
      isWorker: authResponse.isWorker,
    );
  }

  // Clean up resources
  void dispose() {
    // Clear any timers or resources if needed
  }

  // Getters for current state
  int? get currentPhoneNumber => _currentPhoneNumber;
  bool get hasActiveOtp => _generatedOtp != null && !isOtpExpired();
}