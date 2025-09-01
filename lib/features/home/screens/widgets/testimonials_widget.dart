import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class TestimonialsWidget extends StatelessWidget {
  const TestimonialsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          'What our customers are saying',
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 5, mediumTabletSpacing: 6, largeTabletSpacing: 8)),
        
        // Subtitle
        Text(
          'Hear how ProWork is helping homes across India!',
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 13, mediumTabletSize: 14, largeTabletSize: 15),
            fontWeight: FontWeight.w400,
            color: const Color(0xFF5F5F5F),
          ),
        ),
        
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
        
        // Testimonials
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTestimonialCard(
                context,
                name: 'Ankita Sharma',
                rating: 4,
                review: 'Booked an electrician in minutes. He was on time and very professional!',
                backgroundColor: const Color(0xFF4A9B8E),
                profileImage: 'assets/images/beautician.png', // Using existing asset as placeholder
                textColor: Colors.white,
                starColor: const Color(0xFFF7DE1A),
              ),
              
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
              
              _buildTestimonialCard(
                context,
                name: 'Raj Chavda',
                rating: 3,
                review: 'My elderly parents needed AC repair. ProWork sent someone skilled & quick.',
                backgroundColor: const Color(0xFFF7DE1A),
                profileImage: 'assets/images/electrician.png', // Using existing asset as placeholder
                textColor: const Color(0xFF4A9B8E),
                starColor: const Color(0xFF4A9B8E),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTestimonialCard(
    BuildContext context, {
    required String name,
    required int rating,
    required String review,
    required Color backgroundColor,
    required String profileImage,
    required Color textColor,
    required Color starColor,
  }) {
    return Container(
      padding: ResponsiveHelper.isTablet(context)
          ? const EdgeInsets.only(left: 8, right: 2, top: 4, bottom: 0)
          : const EdgeInsets.only(left: 5, right: 1, top: 3, bottom: 0),
      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 78, mediumTabletHeight: 96, largeTabletHeight: 120),
      width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 197, mediumTabletWidth: 218, largeTabletWidth: 240),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with name, stars and profile image in one row
          Row(
            children: [
              // Name
              Text(
                name,
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
              
              // Star rating
              Row(
                children: List.generate(rating, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: starColor,
                    size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                  );
                }),
              ),
              
              // SizedBox(width: 10.w),
              Spacer(),
              
              // Profile image
              Container(
                width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),

                margin: ResponsiveHelper.isTablet(context)
                    ? const EdgeInsets.only(right: 16)
                    : const EdgeInsets.only(right: 12),
                child: ClipOval(
                  child: Image.asset(
                    profileImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.white.withOpacity(0.3),
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 7, mediumTabletSpacing: 8, largeTabletSpacing: 10)),
          
          // Review text
          Text(
            '$review',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
              fontWeight: FontWeight.w400,
              color: textColor,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
} 