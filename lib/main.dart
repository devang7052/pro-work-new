import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:proworkandroidapp/utils/bloc/bloc_providers.dart';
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
      // Updated design size optimized for 8-9 inch tablets while maintaining phone compatibility
      // Using 450x900 as base design size for better 8-9 inch tablet support
      // This provides better scaling for the 600-900px width range of 8-9 inch tablets
      designSize: const Size(450, 900),
      minTextAdapt: true, // Automatically adapt text size
      splitScreenMode: true, // Support for split screen
      // Add responsive breakpoints for better tablet support
      builder: (context, child) {
        return AppBlocProviders.wrap(
          child: MaterialApp(
            title: 'Pro Work',
            theme: ThemeData(
              primarySwatch: Colors.green,
              useMaterial3: true,
              // Add responsive text theme
              textTheme: Theme.of(context).textTheme.apply(
                bodyColor: Colors.black,
                displayColor: Colors.black,
              ),
            ),
            onGenerateRoute: RouteGenerator.generateRoute,
            initialRoute: AppRoutes.splash,
            debugShowCheckedModeBanner: false,
          ),
        );
      },
    );
  }
}
