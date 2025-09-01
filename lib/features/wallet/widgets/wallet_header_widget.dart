import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/wallet_state.dart';
import '../../../../utils/responsive_helper.dart';

class WalletHeaderWidget extends StatelessWidget {
  final WalletState state;

  const WalletHeaderWidget({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 220, mediumTabletHeight: 255, largeTabletHeight: 281),
      decoration: BoxDecoration(
        color: const Color(0xFFF7DE1A),
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 15, mediumTabletRadius: 17, largeTabletRadius: 20),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: ResponsiveHelper.isTablet(context)
              ? EdgeInsets.only(left: 24.w, right: 24.w, top: 16.h)
              : EdgeInsets.only(left: 16.w, right: 16.w, top: 12.h),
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
                        width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                        height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                        color: const Color(0xFF33816C),
                      ),
                    ),
                    SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 6, largeTabletSpacing: 8)),
                    Text(
                      'Back',
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                        color: const Color(0xFF33816C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 17, largeTabletSpacing: 20)),
              
              // Center content
              Center(
                child: Column(
                  children: [
                    // Wallet Icon in green container
                    Center(
                      child: Image.asset(
                        'assets/icons/wallet_wbg.png',
                        width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 58, mediumTabletSize: 64, largeTabletSize: 70),
                        height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 40, mediumTabletSize: 45, largeTabletSize: 50),
                        // color: Colors.white,
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
                    
                    // Pro work wallet text
                    Text(
                      'Pro work wallet',
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF33816C),
                      ),
                    ),
                    SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 32, mediumTabletSpacing: 36, largeTabletSpacing: 40)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 