import 'package:flutter/material.dart';
import 'package:proworkandroidapp/features/authentication/screen/otp_verification_screen.dart';
import 'package:proworkandroidapp/features/authentication/screen/signin_screen.dart';
import 'package:proworkandroidapp/features/location/screens/location_selection_screen.dart';
import 'package:proworkandroidapp/features/location/screens/map_selection_screen.dart';
import 'package:proworkandroidapp/features/worker_register/screen/worker_information_screen.dart';
import 'package:proworkandroidapp/features/worker_register/screen/worker_registration_screen.dart';
import 'package:proworkandroidapp/features/worker_home/screens/worker_home_screen.dart';
import 'package:proworkandroidapp/features/worker_home/screens/all_bookings_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/all_categories_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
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
      case AppRoutes.allCategories:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AllCategoriesScreen(
            homeController: args?['homeController'],
          ),
        );
         
      case AppRoutes.signIn:
        print('🔍 RouteGenerator: signIn route called with arguments: ${settings.arguments}');
        return MaterialPageRoute(
          builder: (_) => const SignInScreen(),
          settings: settings, // Pass settings so arguments can be accessed
        );

      case AppRoutes.otpVerification:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(arguments: args),
        );

      case AppRoutes.locationSelection:
        return MaterialPageRoute(builder: (_) => const LocationSelectionScreen());
      
      case AppRoutes.mapSelection:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MapSelectionScreen(
            initialLatitude: args?['latitude'],
            initialLongitude: args?['longitude'],
          ),
        );
      
      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

      case AppRoutes.workerInformation:
        return MaterialPageRoute(
          builder: (_) => const WorkerInformationScreen(),
        );

      case AppRoutes.workerHome:
        final args = settings.arguments as Map<String, dynamic>?;
        final userId = args?['userId'] as String?;
        if (userId == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('User ID is required for Worker Home'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => WorkerHomeScreen(userId: userId),
        );

      case AppRoutes.workerRegistration:
        return MaterialPageRoute(
          builder: (_) => const WorkerRegistrationScreen(),
        );

      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Search Screen - Coming Soon'),
            ),
          ),
        );
      
      case AppRoutes.menu:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Menu Screen - Coming Soon'),
            ),
          ),
        );

      case AppRoutes.allBookings:
        final args = settings.arguments as Map<String, dynamic>?;
        final userId = args?['userId'] as String?;
        final workerId = args?['workerId'] as String?;
        if (userId == null || workerId == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('User ID and Worker ID are required for All Bookings'),
              ),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => AllBookingsScreen(
            userId: userId,
            workerId: workerId,
          ),
        );
      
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