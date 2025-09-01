import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/features/home/controller/home_controller.dart';
import 'package:proworkandroidapp/models/offers/offers_response_model.dart';
import '../../../../utils/responsive_helper.dart';

class OffersWidget extends StatelessWidget {
  final HomeState state;
  final HomeController controller;

  const OffersWidget({
    super.key,
    required this.state,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingOffers) {
      return SizedBox(
        height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 104, mediumTabletHeight: 112, largeTabletHeight: 120),
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.green,
          ),
        ),
      );
    }

    if (state.offers.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 104, mediumTabletHeight: 130, largeTabletHeight: 160),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.offers.length,
        itemBuilder: (context, index) {
          final offer = state.offers[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index == state.offers.length - 1 ? 0 : ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 12),
            ),
            child: _OfferCard(
              offer: offer,
              index: index,
              onTap: () => _onOfferTap(context, offer),
            ),
          );
        },
      ),
    );
  }

  void _onOfferTap(BuildContext context, OfferData offer) {
    // Copy coupon code to clipboard
    Clipboard.setData(ClipboardData(text: offer.couponCode));
    
    // Show snackbar confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Coupon code "${offer.couponCode}" copied to clipboard!'),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final OfferData offer;
  final int index;
  final VoidCallback onTap;

  const _OfferCard({
    required this.offer,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Alternate colors for different cards
    final isGreen = index % 2 == 0;
    final backgroundColor = isGreen ? const Color(0xFF33816C) : const Color(0xFFF7DE1A);
    final textColor = isGreen ? Color(0xFFFFFFFF) : Color(0xFF33816C);

    // Use local images based on index
    final localImages = [
      'assets/images/offer1.png',
      null, // No image for the second card
      'assets/images/offer2.png',
    ];
    final imageAsset = localImages[index % localImages.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 230, mediumTabletWidth: 255, largeTabletWidth: 280),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(ResponsiveHelper.isTablet(context) ? 16.w : 12.w),
          child: Row(
            children: [
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                                         Text(
                       offer.heading,
                       style: GoogleFonts.inter(
                         fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
                         fontWeight: FontWeight.w700,
                         color: textColor,
                       ),
                       maxLines: 1,
                       overflow: TextOverflow.ellipsis,
                     ),
                     
                     SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                     
                     Text(
                       offer.subheading,
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
                        fontWeight: FontWeight.w400,
                        color: textColor.withOpacity(0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                  ],
                ),
              ),
              
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 6, mediumTabletSpacing: 7, largeTabletSpacing: 8)),
              
              // Image
              if (imageAsset != null)
                Container(
                  width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 80, mediumTabletWidth: 85, largeTabletWidth: 90),
                  height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 90, mediumTabletHeight: 95, largeTabletHeight: 100),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 9, largeTabletRadius: 10),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 9, largeTabletRadius: 10),
                    ),
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: textColor.withOpacity(0.1),
                          child: Icon(
                            Icons.image_not_supported,
                            color: textColor.withOpacity(0.5),
                            size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
} 