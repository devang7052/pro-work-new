import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../models/popular_service/popular_service_response_model.dart';
import '../../../../utils/responsive_helper.dart';

class QuickBookingsWidget extends StatelessWidget {
  final PopularServiceResponseModel? popularServices;
  final Function(ServiceData) onBookNow;

  const QuickBookingsWidget({
    super.key,
    required this.popularServices,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    if (popularServices == null || !popularServices!.hasData) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Bookings',
          style: TextStyle(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 6, mediumTabletSpacing: 7, largeTabletSpacing: 8)),
        Text(
          'Featured professionals near you',
          style: TextStyle(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
        SizedBox(
          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 240, mediumTabletHeight: 290, largeTabletHeight: 320),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: popularServices!.data!.length,
            itemBuilder: (context, index) {
              final service = popularServices!.data![index];
              final isGreen = index % 2 == 0;
              final bgColor = isGreen ? const Color(0xFF33816C) : const Color(0xFFF7DE1A);
              final textColor = isGreen ? Colors.white : const Color(0xFF33816C);
              final fadedTextColor = isGreen ? Colors.white.withOpacity(0.9) : const Color(0xFF33816C).withOpacity(0.9);
              final fadedTextColor2 = isGreen ? Colors.white.withOpacity(0.8) : const Color(0xFF33816C).withOpacity(0.8);
              final starColor = isGreen ? const Color(0xFFF7DE1A) :  Colors.white;
              return Padding(
                padding: EdgeInsets.only(right: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
                child: Container(
                  width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 200, mediumTabletWidth: 225, largeTabletWidth: 250),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Professional Photo
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(
                            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                          ),
                          topRight: Radius.circular(
                            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                          ),
                        ),
                        child: SizedBox(
                          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 80, mediumTabletHeight: 90, largeTabletHeight: 100),
                          width: double.infinity,
                          child: _buildProfileImage(context, service.shopPhoto),
                        ),
                      ),
                      Padding(
                        padding: ResponsiveHelper.isTablet(context) 
                            ? EdgeInsets.all(10.w)
                            : EdgeInsets.all(10.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                            Text(
                              service.fullName,
                              style: GoogleFonts.inter(
                                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            
                            Text(
                              service.shopCategory,
                              style: GoogleFonts.inter(
                                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                                fontWeight: FontWeight.w700,
                                color: fadedTextColor,
                              ),
                            ),
                            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                            Row(
                              children: [
                               
                                Text(
                                  '${service.starRating}',
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                                    color: textColor,
                                  ),
                                ),
                              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                                 Icon(
                                  Icons.star,
                                  color: starColor,
                                  size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                                ),
                              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                                Text(
                                  ' (${service.numberOfReviews})',
                                  style: TextStyle(
                                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
                                    color: fadedTextColor2,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 24, mediumTabletSpacing: 21, largeTabletSpacing: 18)),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => onBookNow(service),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Color(0xFF33816C),
                                  padding: ResponsiveHelper.isTablet(context) 
                                      ? EdgeInsets.symmetric(vertical: 8.h)
                                      : EdgeInsets.symmetric(vertical: 8.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 9, largeTabletRadius: 10),
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Book Now',
                                  style: GoogleFonts.inter(
                                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 15, mediumTabletSize: 15, largeTabletSize: 15),
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xFF33816C),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildProfileImage(BuildContext context, String imageUrl) {
    // Check if the image URL is a network URL
    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage(context);
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
              color: Colors.white,
            ),
          );
        },
      );
    } 
    // Check if it's an asset path
    else if (imageUrl.contains('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage(context);
        },
      );
    } 
    // Fallback for any other case
    else {
      return _buildFallbackImage(context);
    }
  }
  
  Widget _buildFallbackImage(BuildContext context) {
    return Container(
      color: Colors.grey[300],
      child: Icon(
        Icons.person,
        size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 40, mediumTabletSize: 45, largeTabletSize: 50),
        color: Colors.grey[600],
      ),
    );
  }
} 