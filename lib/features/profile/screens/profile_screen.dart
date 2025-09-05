// lib/features/profile/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/profile_controller.dart';
import '../widget/component/profile_header.dart';
import '../widget/component/profile_option_tile.dart';
import '../widget/component/profile_logout_button.dart';
import '../../../utils/checksharedprefrence.dart';
import '../../../utils/responsive_helper.dart';
import '../../worker_register/screen/worker_registration_screen.dart';
import '../../worker_register/screen/worker_service_screen.dart';
import '../../worker_register/screen/worker_information_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileController _controller;
  bool? _isWorker;

  @override
  void initState() {
    super.initState();
    _controller = ProfileController();
    _loadIsWorker();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<ProfileState>(
        stream: _controller.profileStateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;

          // Show full screen loading for initial data load
          if (state.isLoadingUserData) {
            return _buildFullScreenLoading();
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Yellow header with back button and profile image
                ProfileHeader(state: state, controller: _controller),
                // Add spacing after the header
                SizedBox(
                  height: ResponsiveHelper.getResponsiveSpacing(
                    context,
                    phoneSpacing: 40,
                    mediumTabletSpacing: 96,
                    largeTabletSpacing: 94,
                  ),
                ),
                // Profile options
                _buildProfileOptions(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _loadIsWorker() async {
    final value = await CheckSharedPreference.getIsWorker();
    if (mounted) {
      setState(() {
        _isWorker = value ?? false;
      });
    }
  }

  Widget _buildFullScreenLoading() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Color(0xFF33816C),
              strokeWidth: ResponsiveHelper.isTablet(context) ? 4.w : 3.w,
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 20,
                mediumTabletSpacing: 22,
                largeTabletSpacing: 24,
              ),
            ),
            Text(
              'Loading Profile...',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context,
                  phoneSize: 16,
                  mediumTabletSize: 17,
                  largeTabletSize: 18,
                ),
                fontWeight: FontWeight.w500,
                color: Color(0xFF33816C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOptions(BuildContext context, ProfileState state) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: ResponsiveHelper.getResponsiveSpacing(
          context,
          phoneSpacing: 16,
          mediumTabletSpacing: 14,
          largeTabletSpacing: 20,
        ),
      ),
      child: Column(
        children: [
          if ((_isWorker ?? false) == false) ...[
            // Previous Bookings
            ProfileOptionTile(
              icon: Icons.calendar_today_outlined,
              title: 'Previous Bookings',
              onTap: () => _controller.navigateToPreviousBookings(context),
            ),

            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 15,
                mediumTabletSpacing: 16,
                largeTabletSpacing: 18,
              ),
            ),
            // Offers and referrals
            ProfileOptionTile(
              icon: Icons.local_offer_outlined,
              title: 'Offers and refferals',
              onTap: () => _controller.navigateToOffersAndReferrals(context),
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 16,
                mediumTabletSpacing: 18,
                largeTabletSpacing: 20,
              ),
            ),
            // Worker Registration
            ProfileOptionTile(
              icon: Icons.person_add_alt_1_outlined,
              title: 'Register as Worker',
              onTap: () => _navigateToWorkerRegistration(context),
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 16,
                mediumTabletSpacing: 18,
                largeTabletSpacing: 20,
              ),
            ),
          ] else ...[
            // Edit services (worker only)
            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 15,
                mediumTabletSpacing: 16,
                largeTabletSpacing: 18,
              ),
            ),
            // Edit registration details (worker only)
            ProfileOptionTile(
              icon: Icons.edit_outlined,
              title: 'Edit registration details',
              onTap: () => _navigateToEditRegistration(),
            ),
            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 16,
                mediumTabletSpacing: 18,
                largeTabletSpacing: 20,
              ),
            ),
          ],
          // Log out button
          ProfileLogoutButton(
            onLogout: () => _controller.handleLogout(context),
            isLoading:
                state.isLoading, // Pass the loading state from controller
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToEditServices() async {
    final userId = await CheckSharedPreference.getUserId() ?? '';
    final workerData = await CheckSharedPreference.getWorkerData(userId);
    final workerId = workerData['workerId'] ?? '';
    final shopName = workerData['shopName'] ?? '';

    final registrationData = {
      'isEditMode': true,
      'workerId': workerId,
      'userId': userId,
      'shopName': shopName,
      'userObjectId': userId,
    };

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                WorkerServiceScreen(registrationData: registrationData),
      ),
    );
  }

  Future<void> _navigateToEditRegistration() async {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WorkerRegistrationScreen(isEditMode: true),
      ),
    );
  }

  void _navigateToWorkerRegistration(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WorkerInformationScreen()),
    );
  }
}
