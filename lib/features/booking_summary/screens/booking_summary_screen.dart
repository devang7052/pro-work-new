import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/booking_summary_controller.dart';
import '../controller/booking_summary_state.dart';
import '../widgets/service_info_widget.dart';
import '../widgets/location_widget.dart';
import '../widgets/datetime_widget.dart';
import '../widgets/pricing_widget.dart';

class BookingSummaryScreen extends StatefulWidget {
  final String workerId;
  final String workerName;
  final String categoryName;
  final String serviceName;
  final double serviceCharge;
  final double additionalCharges;

  const BookingSummaryScreen({
    super.key,
    required this.workerId,
    required this.workerName,
    required this.categoryName,
    required this.serviceName,
    required this.serviceCharge,
    required this.additionalCharges,
  });

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  late BookingSummaryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BookingSummaryController(
      workerId: widget.workerId,
      workerName: widget.workerName,
      categoryName: widget.categoryName,
      serviceName: widget.serviceName,
      serviceCharge: widget.serviceCharge,
      additionalCharges: widget.additionalCharges,
    );
    
    // Initialize the controller
    _controller.initialize();

    // Set system UI overlay style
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: StreamBuilder<BookingSummaryState>(
        stream: _controller.stateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          
          return Column(
            children: [
              // Header
              _buildHeader(),
              
              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      // Service Info Widget
                      ServiceInfoWidget(
                        workerName: state.workerName,
                        categoryName: state.categoryName,
                        serviceName: state.serviceName,
                      ),
                      
                      SizedBox(height: 8.h),
                      
                      // Location Widget
                      DateTimeWidget(
                        formattedSelectedDate: state.formattedSelectedDate,
                        formattedSelectedTime: state.formattedSelectedTime,
                        onDateTap: () => _controller.selectDate(context),
                        onTimeTap: () => _controller.selectTime(context),
                      ),
                      
                      SizedBox(height: 8.h),
                      LocationWidget(
                        userAddress: state.userAddress,
                        isLoadingLocation: state.isLoadingLocation,
                        onLocationTap: () => _controller.onLocationTap(context),
                      ),
                      
                      
                      // Date Time Widget
                      SizedBox(height: 8.h),
                      Divider(
                        thickness: 1,
                        color: Colors.grey.shade300,
                      ),
                      
                      // Pricing Widget
                      PricingWidget(
                        formattedServiceCharge: state.formattedServiceCharge,
                        formattedAdditionalCharges: state.formattedAdditionalCharges,
                        formattedTotalPrice: state.formattedTotalPrice,
                      ),
                      
                      SizedBox(height: 15.h),
                      
                      // Payment Section (moved from bottom navigation)
                      _buildPaymentSection(state),
                      
                      SizedBox(height: 20.h), // Extra space at bottom
                    ],
                  ),
                ),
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
      padding: EdgeInsets.fromLTRB(16.w, 50.h, 16.w, 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFDD835),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button and title
          Row(
            children: [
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
                    SizedBox(width: 5.w),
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
            ],
          ),
          
          SizedBox(height: 24.h),
          
          // Title
          Text(
            'Booking Summary',
            style: GoogleFonts.inter(
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF33816C),
            ),
          ),
          
        ],
      ),
    );
  }

  Widget _buildPaymentSection(BookingSummaryState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          // Proceed to Payment 3
          SizedBox(
            width: double.infinity,
            height: 56.h,
            child: ElevatedButton(
              onPressed: state.isProcessingPayment 
                  ? null 
                  : () => _controller.proceedToPayment(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: state.isReadyToBook && !state.isProcessingPayment
                    ? const Color(0xFF33816C)
                    : Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: state.isProcessingPayment
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          'Processing...',
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Proceed to Payment',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          
        ],
      ),
    );
  }
} 