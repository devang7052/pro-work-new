import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/features/home/controller/home_controller.dart';
import '../../../../utils/responsive_helper.dart';

class SearchHomeWidget extends StatelessWidget {
  final HomeController controller;

  const SearchHomeWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.navigateToSearchScreen(context),
      child: Container(
        width: double.infinity,
        padding: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h)
            : EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: Color(0xFFE5E5E5),
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/icons/searchIcon.png',
              width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
              height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
            ),
            SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
            Text(
              'Search for services...',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context, 
                  phoneSize: 14, 
                  mediumTabletSize: 15,
                  largeTabletSize: 16
                ),
                fontWeight: FontWeight.w400,
                color: const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}