import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class FooterWidget extends StatelessWidget {
  const FooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
          return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 17, largeTabletSpacing: 20)),
      decoration: BoxDecoration(
        color: const Color(0xFF33816C), // A shade of teal/green based on the image
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Simplifying Your Everyday!',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 25, mediumTabletSize: 27, largeTabletSize: 30),
              fontWeight: FontWeight.w300,
              color: Colors.white,
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 10, mediumTabletSpacing: 11, largeTabletSpacing: 12)),
          Text(
            'www.prowork.com',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 5, mediumTabletSpacing: 6, largeTabletSpacing: 8)),
          Text(
            '91+ 9987654589',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 17, largeTabletSpacing: 20)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.camera_alt, color: Colors.white, size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 28, mediumTabletSize: 30, largeTabletSize: 32)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 17, largeTabletSpacing: 20)),
              Icon(Icons.face, color: Colors.white, size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 28, mediumTabletSize: 30, largeTabletSize: 32)),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 17, largeTabletSpacing: 20)),
              Icon(Icons.facebook, color: Colors.white, size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 28, mediumTabletSize: 30, largeTabletSize: 32)),
            ],
          ),
        ],
      ),
    );
  }
} 