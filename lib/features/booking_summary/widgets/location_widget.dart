import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class LocationWidget extends StatelessWidget {
  final String userAddress;
  final bool isLoadingLocation;
  final VoidCallback onLocationTap;

  const LocationWidget({
    super.key,
    required this.userAddress,
    required this.isLoadingLocation,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.all(20.w)
          : EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Address',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF33816C),
            ),
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
          
          GestureDetector(
            onTap: isLoadingLocation ? null : onLocationTap,
            child: Container(
              width: double.infinity,
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.all(20.w)
                  : EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: const Color(0xFF33816C).withOpacity(0.05),
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                ),
                border: Border.all(
                  color: const Color(0xFF33816C).withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: const Color(0xFF33816C),
                    size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 28, mediumTabletSize: 30, largeTabletSize: 32),
                  ),
                  
                  SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Home',
                              style: GoogleFonts.inter(
                                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            
                            SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
                            
                            if (!isLoadingLocation)
                              Image.asset(
                                'assets/icons/downArrow.png',
                                width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                                height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                                color: const Color(0xFF33816C),
                              ),
                          ],
                        ),
                        
                        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 6, mediumTabletSpacing: 7, largeTabletSpacing: 8)),
                        
                        isLoadingLocation
                            ? Row(
                                children: [
                                  SizedBox(
                                    width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 14, mediumTabletSize: 16, largeTabletSize: 18),
                                    height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 14, mediumTabletSize: 16, largeTabletSize: 18),
                                    child: CircularProgressIndicator(
                                      strokeWidth: ResponsiveHelper.isTablet(context) ? 3 : 2,
                                      color: const Color(0xFF33816C),
                                    ),
                                  ),
                                  SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 10, mediumTabletSpacing: 11, largeTabletSpacing: 12)),
                                  Text(
                                    'Loading location...',
                                    style: GoogleFonts.inter(
                                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                userAddress,
                                style: GoogleFonts.inter(
                                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 