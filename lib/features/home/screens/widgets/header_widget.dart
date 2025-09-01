import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:proworkandroidapp/features/home/controller/home_controller.dart';
import 'package:proworkandroidapp/models/user_personal/user_personal_response_model.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class HeaderWidget extends StatelessWidget {
  final HomeState state;
  final HomeController controller;

  const HeaderWidget({
    super.key,
    required this.state,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Location Section with Home and address
        Expanded(
          child: GestureDetector(
            onTap: () => controller.onLocationTap(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // First row: Map icon, Home text, and down arrow
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Colors.green,
                      size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 25, mediumTabletSize: 28, largeTabletSize: 30),
                    ),
                  
                    Text(
                      'Home',
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context, 
                          phoneSize: 20, 
                          mediumTabletSize: 22,
                          largeTabletSize: 24
                        ),
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    // const SizedBox(width: 4),
                    Image.asset(
                      'assets/icons/downArrow.png',
                      width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                      height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                    ),
                  ],
                ),
                // Second row: Address text
                Padding(
                  padding: EdgeInsets.only(left: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 5, mediumTabletSpacing: 6, largeTabletSpacing: 7)),
                  child: Text(
                    state.userAddress ?? 'Location not available',
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context, 
                        phoneSize: 14, 
                        mediumTabletSize: 15,
                        largeTabletSize: 16
                      ),
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF5F5F5F),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
        
        // Wallet Icon (no background, size 22)
        GestureDetector(
          onTap: () => controller.navigateToWallet(context),
          child: Padding(
            padding: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
            child: SizedBox(
              width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 45, mediumTabletSize: 50, largeTabletSize: 55),
              height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 45, mediumTabletSize: 50, largeTabletSize: 55),
              child: Image.asset(
                'assets/icons/wallet.png',
              ),
            ),
          ),
        ),
        
        SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
        
        // Profile/Sign In Section
        if (state.isSignedIn)
          GestureDetector(
            onTap: () => controller.onProfileTap(context),
            child: Container(
              width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 50, mediumTabletSize: 55, largeTabletSize: 60),
              height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 50, mediumTabletSize: 55, largeTabletSize: 60),
              decoration: BoxDecoration(
                color: Color(0xFFF7DE1A),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _getProfileInitial(state.userPersonalData?.name),
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context, 
                      phoneSize: 24, 
                      mediumTabletSize: 26,
                      largeTabletSize: 28
                    ),
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF33816C),
                  ),
                ),
              ),
            ),
          )
        else
          GestureDetector(
            onTap: () => controller.handleSignIn(context),
            child: Container(
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h)
                  : EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Color(0xFF33816C),
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 6, mediumTabletRadius: 7, largeTabletRadius: 8),
                ),
              ),
              child: Text(
                'Sign In',
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context, 
                    phoneSize: 16, 
                    mediumTabletSize: 26,
                    largeTabletSize: 28
                  ),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _getProfileInitial(String? name) {
    if (name == null || name.isEmpty) return 'P';
    return name[0].toUpperCase();
  }
}