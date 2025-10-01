import 'package:flutter/material.dart';
import 'package:proworkandroidapp/features/authentication/screen/signin_screen.dart';
import 'package:proworkandroidapp/features/home/screens/home_screen.dart';
import 'package:proworkandroidapp/features/worker_home/screens/worker_home_screen.dart';
import 'package:proworkandroidapp/utils/checksharedprefrence.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 2));
    bool? isSignedIn = await CheckSharedPreference.getInitialScreen();
    bool? isWorker = await CheckSharedPreference.getIsWorker();
    String currentMode = await CheckSharedPreference.getCurrentMode();

    if (!mounted) return;

    if (isSignedIn == true) {
      if (isWorker == true) {
        // Check current mode for workers
        if (currentMode == 'worker') {
          // Worker mode - go to worker home
          String? userId = await CheckSharedPreference.getUserId();
          if (userId != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => WorkerHomeScreen(userId: userId),
              ),
            );
          } else {
            // If user ID is not found, redirect to sign in
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SignInScreen()),
            );
          }
        } else {
          // User mode - go to regular home
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        // Regular user - always go to home screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignInScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.9, end: 1.0),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          builder:
              (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
          child: const Image(
            image: AssetImage('assets/images/logo_bg.png'),
            width: 280,
            height: 280,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
