import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileOptionTile({
    Key? key,
    required this.icon,
    required this.title,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 58, mediumTabletHeight: 74, largeTabletHeight: 80),
        margin: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.symmetric(horizontal: 32.w)
            : EdgeInsets.symmetric(horizontal: 20.w),
        padding: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h)
            : EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFF33816C),
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 15, mediumTabletRadius: 16, largeTabletRadius: 18),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              icon,
              color: Colors.white,
              size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
            ),
          ],
        ),
      ),
    );
  }
} 