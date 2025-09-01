import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/previous_bookings_controller.dart';
import '../../../models/user_booking/user_booking_response_model.dart';

class PreviousBookingsScreen extends StatefulWidget {
  const PreviousBookingsScreen({super.key});

  @override
  State<PreviousBookingsScreen> createState() => _PreviousBookingsScreenState();
}

class _PreviousBookingsScreenState extends State<PreviousBookingsScreen> {
  late PreviousBookingsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PreviousBookingsController();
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
      body: StreamBuilder<PreviousBookingsState>(
        stream: _controller.previousBookingsStateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          return Column(
            children: [
              // Yellow header
              _buildHeader(),
              // Content
              Expanded(
                child: _buildContent(state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Color(0xFFF7DE1A),
        borderRadius: BorderRadius.circular(15.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Row(
                children: [
                  Transform.rotate(
                    angle: 3.1416/2, // 180 degrees in radians (π)
                    child: Image.asset(
                      'assets/icons/downArrow.png',
                      width: 24.w,
                      height: 24.w,
                      color: const Color(0xFF33816C),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Back',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      color: const Color(0xFF33816C),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22.h),
            // Title
            Text(
              'Previous Bookings',
              style: GoogleFonts.inter(
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF33816C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(PreviousBookingsState state) {
    // Show cached data immediately if available
    if (state.isDataCached && state.bookings.isNotEmpty) {
      return RefreshIndicator(
        onRefresh: _controller.refreshBookings,
        color: const Color(0xFF33816C),
        child: ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: state.bookings.length + (state.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.bookings.length) {
              return _buildLoadMoreWidget(state);
            }
            final booking = state.bookings[index];
            return _buildBookingCard(booking);
          },
        ),
      );
    }

    if (state.isLoading && state.bookings.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF33816C),
        ),
      );
    }

    if (state.errorMessage != null && state.bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.w,
              color: Colors.red.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Error',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF323232),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              state.errorMessage!,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _controller.refreshBookings,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF33816C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Try Again',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (state.bookings.isEmpty && !state.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64.w,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'No Bookings Found',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF323232),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'You haven\'t made any bookings yet.',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _controller.refreshBookings,
      color: const Color(0xFF33816C),
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: state.bookings.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.bookings.length) {
            // Load more button or loading indicator
            return _buildLoadMoreWidget(state);
          }
          final booking = state.bookings[index];
          return _buildBookingCard(booking);
        },
      ),
    );
  }

  Widget _buildLoadMoreWidget(PreviousBookingsState state) {
    if (state.isLoadingMore) {
      return Container(
        padding: EdgeInsets.all(16.w),
        child: const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF33816C),
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(top: 8.h, bottom: 16.h),
      child: ElevatedButton(
        onPressed: _controller.loadMoreBookings,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF33816C),
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, 48.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Text(
          'Load More Bookings',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBookingCard(UserBookingData booking) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF33816C),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service name and refresh icon
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.bookingService,
                    style: GoogleFonts.inter(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _controller.refreshBookings(),
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: Icon(
                      Icons.refresh,
                      size: 18.w,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            
            // Vendor name
            Text(
              booking.shopName,
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
            
            // Date and time
            Text(
              booking.formattedDateTime,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4.h),
          
            // Amount
            Text(
              'Rs ${booking.totalAmount}/-',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12.h),
            
            // Status and action
            Row(
              children: [
                Text(
                  booking.bookingStatus,
                  style: GoogleFonts.inter(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: _getStatusColor(booking.bookingStatus),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFFF7DE1A);
      case 'pending':
        return const Color(0xFFF7DE1A);
      case 'cancelled':
      case 'no show':
        return const Color(0xFFFF0000);
      default:
        return Colors.grey;
    }
  }



  Color _getActionColor(UserBookingData booking) {
    switch (booking.paymentStatus.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.green;
      case 'no show':
        return Colors.white.withOpacity(0.8);
      default:
        return Colors.green;
    }
  }
} 