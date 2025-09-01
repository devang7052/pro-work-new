// lib/bloc/authentication/auth_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/authentication/controller/signin_controller.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInController _signInController;

  AuthBloc({SignInController? signInController})
      : _signInController = signInController ?? SignInController(),
        super(const AuthInitial()) {
    on<SignInEvent>(_onSignIn);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResendOtpEvent>(_onResendOtp);
    on<ClearAuthEvent>(_onClearAuth);
    on<LogOutEvent>(_onLogOut);
  }

  // Public getter to expose the SignInController
  SignInController get signInController => _signInController;

  Future<void> _onSignIn(
    SignInEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      // Validate phone number using controller
      if (!_signInController.isValidPhoneNumber(event.phoneNumber.toString())) {
        emit(const AuthError(message: 'Please enter a valid phone number'));
        return;
      }

      // Send OTP using controller
      final bool otpSent = await _signInController.sendOtp(event.phoneNumber);

      if (otpSent) {
        emit(OtpSent(
          phoneNumber: event.phoneNumber,
          message: 'OTP sent successfully to ${event.phoneNumber}',
        ));
      } else {
        emit(const AuthError(message: 'Failed to send OTP. Please try again.'));
      }
    } catch (e) {
      emit(AuthError(message: 'Error sending OTP: ${e.toString()}'));
    }
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      // Verify OTP and complete login using controller
      final result = await _signInController.verifyOtpAndLogin(event.otp);

      if (result['success'] == true) {
        emit(AuthenticationSuccess(
          userId: result['userId'],
          isWorker: result['isWorker'] ?? false,
        ));
      } else {
        emit(AuthError(message: result['message']));
      }
    } catch (e) {
      emit(AuthError(message: 'Verification failed: ${e.toString()}'));
    }
  }

  Future<void> _onResendOtp(
    ResendOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final bool otpSent = await _signInController.resendOtp();
      
      if (otpSent) {
        final phoneNumber = _signInController.currentPhoneNumber;
        if (phoneNumber != null) {
          emit(OtpSent(
            phoneNumber: phoneNumber,
            message: 'OTP resent successfully to $phoneNumber',
          ));
        } else {
          emit(const AuthError(message: 'Session expired. Please restart the process.'));
        }
      } else {
        emit(const AuthError(message: 'Failed to resend OTP. Please try again.'));
      }
    } catch (e) {
      emit(AuthError(message: 'Error resending OTP: ${e.toString()}'));
    }
  }

  Future<void> _onClearAuth(
    ClearAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    // Clear all authentication data
    _signInController.dispose();
    emit(const AuthInitial());
  }

  Future<void> _onLogOut(
    LogOutEvent event,
    Emitter<AuthState> emit,
  ) async {
    // Clear authentication data and navigate to sign-in
    await _signInController.logoutUser();
    emit(const AuthInitial());
  }

  // Helper methods for UI
  Duration? getRemainingOtpTime() {
    return _signInController.getRemainingOtpTime();
  }

  bool isOtpExpired() {
    return _signInController.isOtpExpired();
  }

  @override
  Future<void> close() {
    _signInController.dispose();
    return super.close();
  }
}