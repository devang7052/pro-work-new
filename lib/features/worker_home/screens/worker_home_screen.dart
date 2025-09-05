import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/worker_booking/worker_booking_response_model.dart';
import '../../../repository/worker/worker_repository_mock.dart';
import '../../../repository/user_booking/user_booking_repository_mock.dart';
import '../controller/worker_home_controller.dart';
import '../controller/worker_home_state.dart';
import '../../../utils/routes/app_routes.dart';
import '../../wallet/screens/wallet_screen.dart';
import '../../worker_register/screen/worker_service_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../../utils/responsive_helper.dart';

class WorkerHomeScreen extends StatefulWidget {
  final String userId;

  const WorkerHomeScreen({super.key, required this.userId});

  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  late final WorkerHomeController _controller;

  @override
  void initState() {
    super.initState();

    // Initialize controller with mock repositories and userId
    // TODO: Replace with dependency injection in production
    _controller = WorkerHomeController(
      userId: widget.userId,
      workerRepository: WorkerRepositoryMock(),
      userBookingRepository: UserBookingRepositoryMock(),
    );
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
      body: SafeArea(
        child: StreamBuilder<WorkerHomeState>(
          stream: _controller.stateStream,
          builder: (context, snapshot) {
            // Show loading if no data or if worker data is still loading
            if (!snapshot.hasData || snapshot.data!.isLoading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading worker data...'),
                  ],
                ),
              );
            }

            final state = snapshot.data!;

            return Column(
              children: [
                // Main content area with RefreshIndicator
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _controller.refreshAll(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: ResponsiveHelper.getResponsiveSpacing(
                                context,
                                phoneSpacing: 30,
                              ),
                            ),
                            _buildHeader(state),
                            SizedBox(
                              height: ResponsiveHelper.getResponsiveSpacing(
                                context,
                                phoneSpacing: 16,
                              ),
                            ),
                            _buildOverviewTitle(state),
                            SizedBox(
                              height: ResponsiveHelper.getResponsiveSpacing(
                                context,
                                phoneSpacing: 12,
                              ),
                            ),
                            _buildRecentBookingsSection(state),
                            SizedBox(
                              height: ResponsiveHelper.getResponsiveSpacing(
                                context,
                                phoneSpacing: 16,
                              ),
                            ),
                            _buildActionsSection(),
                            SizedBox(
                              height: ResponsiveHelper.getResponsiveSpacing(
                                context,
                                phoneSpacing: 20,
                              ),
                            ), // Add some bottom padding
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Footer at the bottom with margin
                _buildFooterInfo(),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Header: Greeting + quick badges (New Job, +, profile)
  Widget _buildHeader(WorkerHomeState state) {
    final shopName = state.shopName ?? 'Worker';
    final initial = shopName.isNotEmpty ? shopName[0].toUpperCase() : 'W';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $shopName',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 24,
                  ),
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1B1B1B),
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 4,
                ),
              ),
              Text(
                'Ready for your next job?',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 12,
                  ),
                  color: Color(0xFF5F5F5F),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            // New Job pill
            SizedBox(
              width: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 8,
              ),
            ),
            // Wallet icon
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) =>
                            WalletScreen(userId: widget.userId, isWorker: true),
                  ),
                );
              },
              child: SizedBox(
                width: ResponsiveHelper.getResponsiveWidth(
                  context,
                  phoneWidth: 54,
                ),
                height: ResponsiveHelper.getResponsiveHeight(
                  context,
                  phoneHeight: 53,
                ),
                child: Image.asset('assets/icons/wallet.png'),
              ),
            ),
            SizedBox(
              width: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 8,
              ),
            ),
            // Profile initial circle
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
              child: Container(
                width: ResponsiveHelper.getResponsiveWidth(
                  context,
                  phoneWidth: 54,
                  mediumTabletWidth: 64,
                  largeTabletWidth: 74,
                ),
                height: ResponsiveHelper.getResponsiveHeight(
                  context,
                  phoneHeight: 54,
                  mediumTabletHeight: 64,
                  largeTabletHeight: 74,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7DF52),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF33816C),
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      phoneSize: 24,
                      mediumTabletSize: 26,
                      largeTabletSize: 28,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Title: Upcoming Services - X Jobs
  Widget _buildOverviewTitle(WorkerHomeState state) {
    final jobs = state.recentBookings.length;
    return Text(
      "Upcoming Services - $jobs Jobs",
      style: TextStyle(
        fontSize: ResponsiveHelper.getResponsiveFontSize(
          context,
          phoneSize: 14,
        ),
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  /// Recent bookings section
  Widget _buildRecentBookingsSection(WorkerHomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: ResponsiveHelper.getResponsiveSpacing(
            context,
            phoneSpacing: 8,
          ),
        ),

        if (state.isLoadingBookings) ...[
          _buildBookingsLoading(),
        ] else if (state.bookingsError != null) ...[
          _buildBookingsError(state.bookingsError!),
        ] else if (state.recentBookings.isEmpty) ...[
          _buildNoBookings(),
        ] else ...[
          _buildBookingsList(state.recentBookings),
          if (state.hasMoreBookings) ...[
            SizedBox(height: 8.h),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => _navigateToAllBookings(),
                child: Text(
                  "+ ${state.hasMoreBookings ? '2+' : '1'} more",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  /// Loading state for bookings
  Widget _buildBookingsLoading() {
    return Container(
      padding: ResponsiveHelper.getResponsivePadding(context),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 20),
            height: ResponsiveHelper.getResponsiveHeight(
              context,
              phoneHeight: 20,
            ),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(
            width: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 12,
            ),
          ),
          Text(
            'Loading bookings...',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 16,
              ),
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Error state for bookings
  Widget _buildBookingsError(String error) {
    return Container(
      padding: ResponsiveHelper.getResponsivePadding(context),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12),
        ),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[600],
            size: ResponsiveHelper.getResponsiveImageSize(
              context,
              phoneSize: 32,
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 12,
            ),
          ),
          Text(
            'Failed to load bookings',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 16,
              ),
              fontWeight: FontWeight.w600,
              color: Colors.red[800],
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 4,
            ),
          ),
          Text(
            error,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 14,
              ),
              color: Colors.red[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 16,
            ),
          ),
          ElevatedButton(
            onPressed: () => _controller.refreshBookings(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// Empty state for bookings
  Widget _buildNoBookings() {
    return Container(
      padding: ResponsiveHelper.getResponsivePadding(context),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: ResponsiveHelper.getResponsiveImageSize(
              context,
              phoneSize: 48,
            ),
            color: Colors.grey[400],
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 16,
            ),
          ),
          Text(
            'No Upcoming Bookings',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 18,
              ),
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 8,
            ),
          ),
          Text(
            'Your upcoming bookings will appear here',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 14,
              ),
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// List of bookings
  Widget _buildBookingsList(List<WorkerBookingData> bookings) {
    return Column(
      children:
          bookings.asMap().entries.map((entry) {
            final index = entry.key;
            final booking = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    index < bookings.length - 1
                        ? ResponsiveHelper.getResponsiveSpacing(
                          context,
                          phoneSpacing: 12,
                        )
                        : 0,
              ),
              child: _buildBookingCard(booking, isFirst: index == 0),
            );
          }).toList(),
    );
  }

  /// Individual booking card styled like the design
  Widget _buildBookingCard(WorkerBookingData booking, {bool isFirst = false}) {
    final cardGreen = const Color(0xFF2E7D69); // deep teal-green
    final title = isFirst ? 'Next Service' : 'Upcoming';
    final timeRange = _formatTimeRange(booking.bookingDateTime);
    final address = booking.userAddress;
    final phone = booking.userPhone;

    return Container(
      width: double.infinity, // Make it cover full screen width
      padding: ResponsiveHelper.getResponsivePadding(context),
      decoration: BoxDecoration(
        color: cardGreen,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 14,
              ),
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 6,
            ),
          ),
          Text(
            timeRange,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 12,
              ),
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.95),
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 2,
            ),
          ),
          Text(
            address,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 12,
              ),
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 2,
            ),
          ),
          Text(
            phone,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 12,
              ),
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  /// Action buttons row like My Schedule
  Widget _buildActionsSection() {
    return Row(
      children: [
        Expanded(
          child: _outlinedActionButton(
            icon: Icons.event_note,
            label: 'My Schedule',
            onTap: () => _navigateToAllBookings(),
          ),
        ),
        SizedBox(
          width: ResponsiveHelper.getResponsiveSpacing(
            context,
            phoneSpacing: 12,
          ),
        ),
        Expanded(
          child: _outlinedActionButton(
            icon: Icons.edit,
            label: 'Edit services',
            onTap: () => _navigateToEditServices(),
          ),
        ),
      ],
    );
  }

  Widget _outlinedActionButton({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(
        ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12),
      ),
      child: Container(
        padding: ResponsiveHelper.getResponsiveButtonPadding(context),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(
              context,
              phoneRadius: 12,
            ),
          ),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.teal[700],
              size: ResponsiveHelper.getResponsiveImageSize(
                context,
                phoneSize: 20,
              ),
            ),
            SizedBox(
              width: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 8,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context,
                  phoneSize: 14,
                ),
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Footer info banner
  Widget _buildFooterInfo() {
    return Container(
      width: double.infinity,
      padding: ResponsiveHelper.getResponsiveButtonPadding(context),
      decoration: BoxDecoration(
        color: const Color(
          0xFF33816C,
        ), // A shade of teal/green based on the image
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Simplifying Your Everyday!',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 25,
              ),
              fontWeight: FontWeight.w300,
              color: Colors.white,
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 10,
            ),
          ),
          Text(
            'www.prowork.com',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 16,
              ),
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 5,
            ),
          ),
          Text(
            '91+ 9987654589',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 16,
              ),
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 15,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: ResponsiveHelper.getResponsiveImageSize(
                  context,
                  phoneSize: 28,
                ),
              ), // Instagram placeholder
              SizedBox(
                width: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 15,
                ),
              ),
              Icon(
                Icons.face,
                color: Colors.white,
                size: ResponsiveHelper.getResponsiveImageSize(
                  context,
                  phoneSize: 28,
                ),
              ), // Twitter placeholder (using face as a generic social icon for now)
              SizedBox(
                width: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 15,
                ),
              ),
              Icon(
                Icons.facebook,
                color: Colors.white,
                size: ResponsiveHelper.getResponsiveImageSize(
                  context,
                  phoneSize: 28,
                ),
              ), // Facebook placeholder
            ],
          ),
        ],
      ),
    );
  }

  // Removed unused status color helper to match new UI design

  /// Navigate to all bookings page
  void _navigateToAllBookings() {
    final workerId = _controller.currentState.workerId;
    if (workerId != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.allBookings,
        arguments: {'userId': widget.userId, 'workerId': workerId},
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Worker data not loaded yet'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  /// Navigate to edit services page
  void _navigateToEditServices() {
    final state = _controller.currentState;
    final workerId = state.workerId;
    final workerData = state.workerData;
    final shopCategory = state.shopCategory;
    print('🔍 Debug: Worker Data: $workerData');
    print('🔍 Debug: Shop Category: $shopCategory');
    print('🔍 Debug: Worker Data Shop Category: ${workerData?.shopCategory}');

    if (workerId != null) {
      // Try to get category from state first, then from workerData, then force fetch if needed
      String? category = shopCategory ?? workerData?.shopCategory;

      if (category == null || category.isEmpty) {
        print('⚠️ No category available, fetching worker data first...');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Loading worker details...'),
            backgroundColor: Colors.orange,
          ),
        );
        // Refresh worker data and try again
        _controller.refreshWorkerData().then((_) {
          // Try navigation again after refresh
          final newState = _controller.currentState;
          final newCategory =
              newState.shopCategory ?? newState.workerData?.shopCategory;
          _navigateToEditServicesWithCategory(newCategory);
        });
        return;
      }

      _navigateToEditServicesWithCategory(category);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Worker data not loaded yet'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _navigateToEditServicesWithCategory(String? category) {
    final state = _controller.currentState;
    final workerId = state.workerId;
    final workerData = state.workerData;

    if (workerId != null) {
      // Prepare registration data for edit mode
      final registrationData = {
        'isEditMode': true,
        'workerId': workerId,
        'userId': widget.userId,
        'shopName': state.shopName ?? '',
        'userObjectId': widget.userId,
        'workerData': workerData,
        'category': category,
      };

      print('🔍 Debug: Final Category for navigation: $category');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) =>
                  WorkerServiceScreen(registrationData: registrationData),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Worker data not loaded yet'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  /// Format date-time range like 11:00 AM - 12:00 AM
  String _formatTimeRange(DateTime start) {
    final end = start.add(const Duration(hours: 1));
    String fmt(DateTime d) {
      final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
      final m = d.minute.toString().padLeft(2, '0');
      final am = d.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $am';
    }

    return '${fmt(start)} - ${fmt(end)}';
  }
}
