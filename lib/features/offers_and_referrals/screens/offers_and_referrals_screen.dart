import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/offers_and_referrals_controller.dart';
import '../widgets/offer_card_widget.dart';

class OffersAndReferralsScreen extends StatefulWidget {
  const OffersAndReferralsScreen({super.key});

  @override
  State<OffersAndReferralsScreen> createState() => _OffersAndReferralsScreenState();
}

class _OffersAndReferralsScreenState extends State<OffersAndReferralsScreen> {
  late OffersAndReferralsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = OffersAndReferralsController();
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
      body: StreamBuilder<OffersAndReferralsState>(
        stream: _controller.stateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          return Column(
            children: [
              // Yellow header section
              _buildHeader(),
              // Main content
              SizedBox(height: 16.h),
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
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Offers and Referrals',
                  style: GoogleFonts.inter(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF33816C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(OffersAndReferralsState state) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Earned section
          // Active Offers section
          _buildActiveOffers(state),
        ],
      ),
    );
  }


  Widget _buildActiveOffers(OffersAndReferralsState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Text(
          'Active offers',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF33816C),
          ),
        ),
        SizedBox(height: 16.h),
        // Offers list
        if (state.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (state.offers.isEmpty)
          _buildNoOffersMessage()
        else
          ...state.offers.map((offer) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: OfferCardWidget(offer: offer),
          )),
      ],
    );
  }

  Widget _buildNoOffersMessage() {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.local_offer_outlined,
            size: 48.sp,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16.h),
          Text(
            'No active offers available',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
} 