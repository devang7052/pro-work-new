# Routes and Bloc Providers Template

This document outlines the generalized approach to managing routes and integrating Bloc Providers in your Flutter application.

## 1. `app_routes.dart`

This file defines all the named routes as static constants. It acts as a central registry for all navigation paths in your application.

```dart
// proworkandroidapp/lib/utils/routes/app_routes.dart
class AppRoutes {
  // Home routes
  static const String home = '/home';
  
  // Authentication routes
  static const String signIn = '/signin';
  static const String signUp = '/signup';
  static const String profile = '/profile';
  
  // Feature routes
  static const String search = '/search';
  static const String menu = '/menu';
  
  // Other routes
  static const String splash = '/splash';
  static const String initial = '/';
}
```

## 2. `route_generator.dart`

This file is responsible for generating `MaterialPageRoute` instances based on the named routes defined in `AppRoutes`. It uses a `switch` statement to map route names to their corresponding screen widgets.

```dart
// proworkandroidapp/lib/utils/routes/route_generator.dart
import 'package:flutter/material.dart';
// Import all your screen widgets here
import '../../features/home/screens/home_screen.dart';
import '../../splash_screen.dart';
import 'app_routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      
      case AppRoutes.signIn:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Sign In Screen - Coming Soon'),
            ),
          ),
        );
      // Add more cases for other routes
      
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route Not Found'),
            ),
          ),
        );
    }
  }
}
```

## 3. `bloc_providers.dart`

This file (or a similar structure) wraps your `MaterialApp` with all the necessary `BlocProvider` widgets. This makes your BLoCs available throughout your application's widget tree.

```dart
// proworkandroidapp/lib/utils/bloc/bloc_providers.dart (Example Structure)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// Import your BLoCs here
// import '../../features/auth/bloc/auth_bloc.dart';
// import '../../features/home/bloc/home_bloc.dart';

class AppBlocProviders {
  static Widget wrap({
    required Widget child,
  }) {
    return MultiBlocProvider(
      providers: [
        // Example BlocProvider
        // BlocProvider<AuthBloc>(
        //   create: (context) => AuthBloc(),
        // ),
        // BlocProvider<HomeBloc>(
        //   create: (context) => HomeBloc(),
        // ),
        // Add all your BlocProviders here
      ],
      child: child,
    );
  }
}
```

## 4. `main.dart`

This is the entry point of your application. It initializes `ScreenUtil`, sets up the `MaterialApp` with `onGenerateRoute` and `initialRoute`, and wraps the `MaterialApp` with `AppBlocProviders`.

```dart
// proworkandroidapp/lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:proworkandroidapp/utils/bloc/bloc_providers.dart'; // Make sure this path is correct
import 'package:proworkandroidapp/utils/routes/route_generator.dart';
import 'package:proworkandroidapp/utils/routes/app_routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), 
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return AppBlocProviders.wrap(
          child: MaterialApp(
            title: 'ProWork App',
            theme: ThemeData(
              primarySwatch: Colors.green,
              useMaterial3: true,
            ),
            onGenerateRoute: RouteGenerator.generateRoute,
            initialRoute: AppRoutes.splash, // Set your initial route here
            debugShowCheckedModeBanner: false,
          ),
        );
      },
    );
  }
}
```

## 5. Navigation

To navigate to a named route, use `Navigator.pushNamed` or `Navigator.pushReplacementNamed`:

```dart
// To push a new route onto the stack
Navigator.pushNamed(context, AppRoutes.home);

// To replace the current route with a new one (useful for splash screens or login flows)
Navigator.pushReplacementNamed(context, AppRoutes.home);
```

This template provides a clear and organized way to manage your application's navigation and state management with Flutter BLoC. 