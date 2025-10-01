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
import '../../../utils/routes/app_routes.dart';
import '../../worker_register/screen/worker_registration_screen.dart';
import '../../worker_register/screen/worker_information_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileController _controller;
  bool? _isWorker;
  String _currentMode = 'user'; // Track current mode
  bool _hasWorkerData = false; // Track if user has worker registration data

  @override
  void initState() {
    super.initState();
    _controller = ProfileController();
    _loadUserStatus();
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

  Future<void> _loadUserStatus() async {
    final isWorkerValue = await CheckSharedPreference.getIsWorker();
    final currentMode = await CheckSharedPreference.getCurrentMode();

    // Check if worker data exists for this user
    bool hasWorkerData = false;
    if (isWorkerValue == true) {
      final userId = await CheckSharedPreference.getUserId();
      if (userId != null) {
        final workerData = await CheckSharedPreference.getWorkerData(userId);
        hasWorkerData =
            workerData['workerId'] != null &&
            workerData['workerId']!.isNotEmpty;
      }
    }

    if (mounted) {
      setState(() {
        _isWorker = isWorkerValue ?? false;
        _currentMode = currentMode;
        _hasWorkerData = hasWorkerData;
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
          // Show mode switch for workers only
          if ((_isWorker ?? false) == true) ...[
            _buildModeSwitch(),
            SizedBox(
              height: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 20,
                mediumTabletSpacing: 22,
                largeTabletSpacing: 24,
              ),
            ),
          ],

          if (_currentMode == 'user') ...[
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
            // Worker Registration - Only show if user is not already registered as worker
            if (!_hasWorkerData) ...[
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
            ],
            // Switch to Worker Mode option (only for users who are workers)
            if ((_isWorker ?? false) == true) ...[
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 16,
                  mediumTabletSpacing: 18,
                  largeTabletSpacing: 20,
                ),
              ),
              ProfileOptionTile(
                icon: Icons.work_outline,
                title: 'Switch to Worker Mode',
                onTap: () => _switchToWorkerMode(),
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
          ] else if (_currentMode == 'worker') ...[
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

  // Build mode switch widget
  Widget _buildModeSwitch() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.getResponsiveSpacing(
          context,
          phoneSpacing: 20,
          mediumTabletSpacing: 22,
          largeTabletSpacing: 24,
        ),
        vertical: ResponsiveHelper.getResponsiveSpacing(
          context,
          phoneSpacing: 16,
          mediumTabletSpacing: 18,
          largeTabletSpacing: 20,
        ),
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF33816C).withOpacity(0.1),
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(
            context,
            phoneRadius: 12,
            mediumTabletRadius: 14,
            largeTabletRadius: 16,
          ),
        ),
        border: Border.all(
          color: const Color(0xFF33816C).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _currentMode == 'worker' ? Icons.work : Icons.person,
            color: const Color(0xFF33816C),
            size: ResponsiveHelper.getResponsiveImageSize(
              context,
              phoneSize: 24,
              mediumTabletSize: 26,
              largeTabletSize: 28,
            ),
          ),
          SizedBox(
            width: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 12,
              mediumTabletSpacing: 14,
              largeTabletSpacing: 16,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentMode == 'worker' ? 'Worker Mode' : 'User Mode',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      phoneSize: 16,
                      mediumTabletSize: 17,
                      largeTabletSize: 18,
                    ),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF33816C),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  _currentMode == 'worker'
                      ? 'Switch to use app as customer'
                      : 'Switch to manage your worker profile',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      phoneSize: 12,
                      mediumTabletSize: 13,
                      largeTabletSize: 14,
                    ),
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _currentMode == 'worker',
            onChanged: (value) {
              if (value) {
                _switchToWorkerMode();
              } else {
                _switchToUserMode();
              }
            },
            activeColor: const Color(0xFF33816C),
            activeTrackColor: const Color(0xFF33816C).withOpacity(0.3),
            inactiveThumbColor: Colors.grey[400],
            inactiveTrackColor: Colors.grey[300],
          ),
        ],
      ),
    );
  }

  // Switch to worker mode
  Future<void> _switchToWorkerMode() async {
    await CheckSharedPreference.setCurrentMode('worker');
    if (mounted) {
      // Navigate to worker home screen
      final userId = await CheckSharedPreference.getUserId();
      if (userId != null) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.workerHome,
          (route) => false,
          arguments: {'userId': userId},
        );
      }
    }
  }

  // Switch to user mode
  Future<void> _switchToUserMode() async {
    await CheckSharedPreference.setCurrentMode('user');
    if (mounted) {
      // Navigate to user home screen
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    }
  }
}
