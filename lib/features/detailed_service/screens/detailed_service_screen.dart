import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/detailed_service_controller.dart';
import '../controller/detailed_service_state.dart';
import '../controller/worker_review_controller.dart';
import '../controller/worker_review_state.dart';
import '../widgets/service_detail_card_widget.dart';
import '../widgets/review_card_widget.dart';
import '../widgets/review_submit_form_widget.dart';
import '../../../utils/checksharedprefrence.dart';
import '../../../repository/user_booking/user_booking_repository.dart';
import '../../../repository/user_booking/user_booking_repository_impl.dart';
import '../../booking_summary/screens/booking_summary_screen.dart';
import 'package:dio/dio.dart';

class DetailedServiceScreen extends StatefulWidget {
  final String workerId;
  final String categoryName;
  final String workerName;
  final String? description;
  final String? contactNumber;
  final String? email;
  final String? address;

  const DetailedServiceScreen({
    super.key,
    required this.workerId,
    required this.categoryName,
    required this.workerName,
    this.description,
    this.contactNumber,
    this.email,
    this.address,
  });

  @override
  State<DetailedServiceScreen> createState() => _DetailedServiceScreenState();
}

class _DetailedServiceScreenState extends State<DetailedServiceScreen> {
  late DetailedServiceController _controller;
  late WorkerReviewController _reviewController;
  late UserBookingRepository _userBookingRepository;
  int _selectedTabIndex = 1; // Default to "Book Service" tab
  int _selectedServiceIndex = 0; // Default to first service
  bool _isCheckingBookingStatus = false;

  @override
  void initState() {
    super.initState();
    _controller = DetailedServiceController(
      workerId: widget.workerId,
      categoryName: widget.categoryName,
      workerName: widget.workerName,
    );
    
    _reviewController = WorkerReviewController(
      workerId: widget.workerId,
    );
    
    // Initialize the user booking repository
    _userBookingRepository = UserBookingRepositoryImpl(dio: Dio());
    
    // Initialize the controllers
    _controller.initialize();
    _reviewController.initialize();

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
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: StreamBuilder<DetailedServiceState>(
        stream: _controller.stateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          
          // Reset selected service index if services list changes and current index is invalid
          if (state.services.isNotEmpty && _selectedServiceIndex >= state.services.length) {
            _selectedServiceIndex = 0;
          }
          
          return Column(
            children: [
              // Yellow Header
              _buildHeader(),
              
              // Tab Bar
              _buildTabBar(),
              
              // Main Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _controller.refreshServiceData,
                  color: const Color(0xFF33816C),
                  child: _buildContent(state),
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
          // Back button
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
          
          SizedBox(height: 20.h),
          
          // Worker Name
          Text(
            widget.workerName,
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

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        children: [
          _buildTabButton('Overview', 0),
          SizedBox(width: 8.w),
          _buildTabButton('Book Service', 1),
          SizedBox(width: 8.w),
          _buildTabButton('Reviews', 2),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFDD835) : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isSelected ? const Color(0xFFFDD835) : const Color(0xFF323232),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: isSelected ? const Color(0xFF33816C) : const Color(0xFF323232),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(DetailedServiceState state) {
    if (_selectedTabIndex == 0) {
      return _buildOverviewContent(state);
    } else if (_selectedTabIndex == 1) {
      return _buildBookServiceContent(state);
    } else {
      return _buildReviewsContent();
    }
  }

  /// Check if the current user has booked this worker
  Future<bool> _hasUserBookedWorker() async {
    try {
      final userId = await CheckSharedPreference.getUserId();
      if (userId == null) return false;
      
      final result = await _userBookingRepository.isUserBookedThisWorker(
        userId: userId,
        workerId: widget.workerId,
      );
      
      return result.fold(
        (error) => false,
        (hasBooked) => hasBooked,
      );
    } catch (e) {
      return false;
    }
  }

  /// Submit review method with booking validation
  Future<void> _submitReview(int rating, String review) async {
    // First check if user has booked this worker
    setState(() {
      _isCheckingBookingStatus = true;
    });
    
    final hasBooked = await _hasUserBookedWorker();
    
    setState(() {
      _isCheckingBookingStatus = false;
    });
    
    if (!hasBooked) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You need to book this worker\'s service first before you can leave a review.'),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Book Now',
              textColor: Colors.white,
              onPressed: () {
                setState(() {
                  _selectedTabIndex = 1; // Switch to "Book Service" tab
                });
              },
            ),
          ),
        );
      }
      return;
    }
    
    // Get actual user ID from shared preferences
    final userId = await CheckSharedPreference.getUserId();
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please sign in to submit a review.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    final success = await _reviewController.submitReview(
      userId: userId,
      starRating: rating,
      textReview: review,
    );
    
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: const Color(0xFF33816C),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit review. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildReviewsLoadingState() {
    return Center(
      child: Column(
        children: [
          SizedBox(height: 40.h),
          const CircularProgressIndicator(
            color: Color(0xFF33816C),
          ),
          SizedBox(height: 16.h),
          Text(
            'Loading reviews...',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildReviewsErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 64.sp,
              color: Colors.red.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load reviews',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              errorMessage,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _reviewController.refreshReviews,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF33816C),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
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
      ),
    );
  }

  Widget _buildNoReviewsState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: Column(
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 64.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'No reviews yet',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Be the first to review ${widget.workerName}',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsList(WorkerReviewState reviewState) {
    return Column(
      children: [
        // Reviews List
        ...reviewState.reviews.map((review) => ReviewCardWidget(review: review)),
        
        // Load More Button
        if (reviewState.canLoadMore) ...[
          SizedBox(height: 16.h),
          Center(
            child: ElevatedButton(
              onPressed: reviewState.isLoading ? null : _reviewController.loadMoreReviews,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF33816C),
                side: const BorderSide(color: Color(0xFF33816C)),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
              ),
              child: reviewState.isLoading
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        color: Color(0xFF33816C),
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Load More Reviews',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
          ),
        ],
        
        // End of reviews indicator
        if (!reviewState.hasMorePages && reviewState.reviews.isNotEmpty) ...[
          SizedBox(height: 16.h),
          Text(
            'You\'ve reached the end of reviews',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildOverviewContent(DetailedServiceState state) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // About Section
          Text(
            'About ${widget.workerName}',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          
          // Description
          Text(
            widget.description ?? 'Professional ${widget.categoryName} services with years of experience. Quality service guaranteed.',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          
          SizedBox(height: 24.h),
          
          // Contact Details Section
          Text(
            'Contact Details',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          
          // // Contact Information Cards
          // if (widget.contactNumber != null) ...[
          //   _buildContactCard(
          //     icon: Icons.phone,
          //     title: 'Phone',
          //     value: widget.contactNumber!,
          //     onTap: () {
          //       // TODO: Implement phone call functionality
          //     },
          //   ),
          //   SizedBox(height: 8.h),
          // ],
          
          // if (widget.email != null) ...[
          //   _buildContactCard(
          //     icon: Icons.email,
          //     title: 'Email',
          //     value: widget.email!,
          //     onTap: () {
          //       // TODO: Implement email functionality
          //     },
          //   ),
          //   SizedBox(height: 8.h),
          // ],
          
          if (widget.address != null) ...[
            _buildContactCard(
              icon: Icons.location_on,
              title: 'Address',
              value: widget.address!,
              onTap: () {
                // TODO: Implement map navigation functionality
              },
            ),
            SizedBox(height: 16.h),
          ],
          
          // Service Statistics (if available)
          
          SizedBox(height: 80.h), // Extra space for better scrolling
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFF33816C).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF33816C),
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey.shade400,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }




  Widget _buildBookServiceContent(DetailedServiceState state) {
    if (state.isLoading) {
      return _buildLoadingState();
    }

    if (state.hasError) {
      return _buildErrorState(state.errorMessage!);
    }

    if (!state.hasData) {
      return _buildNoDataState();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // All Services Header
          Text(
            'All Services',
            style: GoogleFonts.inter(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF33816C),
            ),
          ),
          
          SizedBox(height: 16.h),
          
          // Service Categories Container
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFF33816C),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: _buildServiceCategories(state),
            ),
          ),
          
          SizedBox(height: 20.h),
          
          // Services List
          if (state.services.isNotEmpty) ...[
            ServiceDetailCardWidget(
              serviceItem: state.services[_selectedServiceIndex],
              onBookNow: () {
                final selectedService = state.services[_selectedServiceIndex];
                _showBookingDialog(selectedService.serviceInfo.serviceName, selectedService.formattedTotalPrice);
              },
              onSubServiceSelected: (subServiceIndex) {
                _controller.updateSelectedSubService(_selectedServiceIndex, subServiceIndex);
              },
              onDetailSelected: (detailIndex) {
                _controller.updateSelectedDetail(_selectedServiceIndex, detailIndex);
              },
            ),
          ],
          
          SizedBox(height: 80.h), // Extra space for better scrolling
        ],
      ),
    );
  }

  List<Widget> _buildServiceCategories(DetailedServiceState state) {
    // Extract unique service names for chips
    final serviceNames = state.services.map((s) => s.serviceInfo.serviceName).take(8).toList();
    
    return serviceNames.asMap().entries.map((entry) {
      final index = entry.key;
      final serviceName = entry.value;
      final isSelected = _selectedServiceIndex == index;
      
      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedServiceIndex = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
          child: Text(
            serviceName,
            style: GoogleFonts.inter(
              fontSize: 15.sp,
              fontWeight: FontWeight.w400,
              color: isSelected ? const Color(0xFFF7DE1A) : Colors.white,
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildReviewsContent() {
    return StreamBuilder<WorkerReviewState>(
      stream: _reviewController.stateStream,
      initialData: _reviewController.currentState,
      builder: (context, snapshot) {
        final reviewState = snapshot.data!;
        
        return RefreshIndicator(
          onRefresh: _reviewController.refreshReviews,
          color: const Color(0xFF33816C),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Review Form with booking check indicator
                Stack(
                  children: [
                    ReviewSubmitFormWidget(
                      onSubmit: _submitReview,
                      isSubmitting: reviewState.isSubmitting || _isCheckingBookingStatus,
                    ),
                    if (_isCheckingBookingStatus)
                      Positioned.fill(
                        child: Container(
                          color: Colors.white.withOpacity(0.8),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Color(0xFF33816C),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Checking booking status...',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                
                SizedBox(height: 24.h),
                
                // Reviews Header with Stats
                Row(
                  children: [
                    Text(
                      'Customer Reviews',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    if (reviewState.stats != null) ...[
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF33816C).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              color: const Color(0xFFFDD835),
                              size: 16.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              reviewState.averageRatingText,
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF33816C),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              '(${reviewState.totalReviewsCount})',
                              style: GoogleFonts.inter(
                                fontSize: 12.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                
                SizedBox(height: 16.h),
                
                // Reviews Content
                if (reviewState.isLoading && reviewState.reviews.isEmpty)
                  _buildReviewsLoadingState()
                else if (reviewState.hasError && reviewState.reviews.isEmpty)
                  _buildReviewsErrorState(reviewState.errorMessage!)
                else if (reviewState.isEmpty)
                  _buildNoReviewsState()
                else
                  _buildReviewsList(reviewState),
                  
                SizedBox(height: 80.h), // Extra space for better scrolling
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBookingDialog(String serviceName, String price) {
    // Get the selected service item to extract pricing information
    final selectedService = _controller.currentState.services[_selectedServiceIndex];
    
    // Get the current detail name for more specific service identification
    final currentDetailName = selectedService.currentDetail?.detailsName ?? serviceName;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingSummaryScreen(
          workerId: widget.workerId,
          workerName: widget.workerName,
          categoryName: widget.categoryName,
          serviceName: currentDetailName,
          serviceCharge: selectedService.basePrice,
          additionalCharges: selectedService.overtimeCharge,
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFF33816C),
          ),
          SizedBox(height: 16.h),
          Text(
            'Loading service details...',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.sp,
              color: Colors.red.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load services',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              errorMessage,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _controller.refreshServiceData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF33816C),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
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
      ),
    );
  }

  Widget _buildNoDataState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.work_off,
              size: 64.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'No services available',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'This worker hasn\'t set up their services yet.',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
} 