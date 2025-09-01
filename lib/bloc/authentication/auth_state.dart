// lib/bloc/authentication/auth_state.dart
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class OtpSent extends AuthState {
  final int phoneNumber;
  final String message;

  const OtpSent({
    required this.phoneNumber,
    required this.message,
  });

  @override
  List<Object?> get props => [phoneNumber, message];
}

class AuthenticationSuccess extends AuthState {
  final String userId;
  final bool isWorker;

  const AuthenticationSuccess({
    required this.userId,
    required this.isWorker,
  });

  @override
  List<Object?> get props => [userId, isWorker];
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}