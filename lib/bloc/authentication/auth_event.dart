// lib/bloc/authentication/auth_event.dart
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class SignInEvent extends AuthEvent {
  final int phoneNumber;

  const SignInEvent({required this.phoneNumber});

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyOtpEvent extends AuthEvent {
  final String otp;

  const VerifyOtpEvent({required this.otp});

  @override
  List<Object?> get props => [otp];
}

class ResendOtpEvent extends AuthEvent {
  const ResendOtpEvent();
}

class ClearAuthEvent extends AuthEvent {
  const ClearAuthEvent();
}

class LogOutEvent extends AuthEvent {
  const LogOutEvent();
}