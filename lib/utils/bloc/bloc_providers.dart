import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proworkandroidapp/bloc/authentication/auth_bloc.dart';
// Import other BLoCs as you create them

class AppBlocProviders {
  static List<BlocProvider> get providers => [
    BlocProvider<AuthBloc>(
      create: (context) => AuthBloc(),
      lazy: true, // Create only when needed
    ),
    
    // Add more BLoCs here
  ];
  
  static Widget wrap({required Widget child}) {
    return MultiBlocProvider(
      providers: providers,
      child: child,
    );
  }
}