import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class ProfileLogoutButton extends StatelessWidget {
  final Future<void> Function() onLogout;
  final bool isLoading; // New parameter

  const ProfileLogoutButton({
    Key? key,
    required this.onLogout,
    required this.isLoading, // Required for the new parameter
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.symmetric(horizontal: 32.w)
          : EdgeInsets.symmetric(horizontal: 16.w),
      child: InkWell(
        onTap: isLoading ? null : onLogout, // Use external isLoading
        child: Container(
          width: double.infinity,
          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 58, mediumTabletHeight: 76, largeTabletHeight: 82),
          padding: ResponsiveHelper.isTablet(context)
              ? EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h)
              : EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: isLoading ? const Color(0xFF33816C).withOpacity(0.6) : const Color(0xFF33816C), // Use external isLoading
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 15, mediumTabletRadius: 16, largeTabletRadius: 18),
            ),
          ),
          child: Row(
            children: [
              if (isLoading) ...[ // Use external isLoading
                SizedBox(
                  width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                  height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: ResponsiveHelper.isTablet(context) ? 3 : 2,
                  ),
                ),
                SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
              ],
              Text(
                isLoading ? 'Logging out...' : 'Log out', // Use external isLoading
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 