// lib/features/home/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controller/home_controller.dart';
import 'widgets/header_widget.dart';
import 'widgets/welcome_widget.dart';
import 'widgets/search_home_widget.dart';
import 'widgets/offers_widget.dart';
import 'widgets/categories_widget.dart';
import 'widgets/testimonials_widget.dart';
import 'widgets/footer_widget.dart';
import 'widgets/quick_bookings_widget.dart';
import '../../../models/popular_service/popular_service_response_model.dart';
import '../../../utils/responsive_helper.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late HomeController _homeController;

  @override
  void initState() {
    super.initState();
    _homeController = HomeController();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _homeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<HomeState>(
        stream: _homeController.homeStateStream,
        initialData: _homeController.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          
          // Show loading screen while initial data is being loaded
          if (state.isInitialLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.green,
              ),
            );
          }

          // Show location unavailable screen if service is not available
          if (!state.isLocationAvailable) {
            return _buildLocationUnavailableScreen(state);
          }
          
          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: ResponsiveHelper.getResponsivePadding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Widget
                        HeaderWidget(
                          state: state,
                          controller: _homeController,
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
                        
                        // Welcome Widget
                        WelcomeWidget(
                          state: state,
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 16, largeTabletSpacing: 18)),
                        
                        // Search Widget
                        SearchHomeWidget(
                          controller: _homeController,
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 22, mediumTabletSpacing: 24, largeTabletSpacing: 26)),
                        
                        // Offers Widget
                        OffersWidget(
                          state: state,
                          controller: _homeController,
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 25, mediumTabletSpacing: 27, largeTabletSpacing: 30)),
                        
                        // Categories Widget
                        CategoriesWidget(
                          homeController: _homeController,
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 35, mediumTabletSpacing: 37, largeTabletSpacing: 40)),
                        
                        // Quick Bookings Widget
                        QuickBookingsWidget(
                          popularServices: PopularServiceResponseModel(
                            status: 'success',
                            data: state.popularServices,
                            message: 'success',
                          ),
                          onBookNow: (serviceData) => _homeController.handleBookNowWithContext(context, serviceData),
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 25, mediumTabletSpacing: 27, largeTabletSpacing: 30)),
                        
                        // Testimonials Widget
                        const TestimonialsWidget(),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
                      ],
                    ),
                  ),
                  
                  // Footer Widget - Full width
                  const FooterWidget(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLocationUnavailableScreen(HomeState state) {
    return SafeArea(
      child: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Icon(
              Icons.location_off,
              size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 100, mediumTabletSize: 110, largeTabletSize: 120),
              color: const Color(0xFF33816C), // Using green color
            ),
            
            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 32, mediumTabletSpacing: 36, largeTabletSpacing: 40)),
            
            // Title
            Text(
              'Service Not Available',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
            
            // Message
            Text(
              'We are currently not available in your location${state.userPincode != null ? ' (${state.userPincode})' : ''}.',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
            
            Text(
              'We are expanding our services and will be available in your area soon!',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade500,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 32, mediumTabletSpacing: 36, largeTabletSpacing: 40)),
            
            // Change Location Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _homeController.onLocationTap(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF33816C),
                  foregroundColor: Colors.white,
                  padding: ResponsiveHelper.getResponsiveButtonPadding(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                    ),
                  ),
                  elevation: 0,
                ),
                icon: Icon(
                  Icons.location_on,
                  size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                ),
                label: Text(
                  'Change Location',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            
            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
            
            // Contact Support Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO: Implement contact support functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Contact support feature coming soon!'),
                      backgroundColor: const Color(0xFF33816C),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF33816C),
                  side: BorderSide(color: const Color(0xFF33816C)),
                  padding: ResponsiveHelper.getResponsiveButtonPadding(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                    ),
                  ),
                ),
                icon: Icon(
                  Icons.support_agent,
                  size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                ),
                label: Text(
                  'Contact Support',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}