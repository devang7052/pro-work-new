import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/category_helper.dart';

class CategoryInfoWidget extends StatelessWidget {
  final CategoryInfo categoryInfo;
  final String workerName;

  const CategoryInfoWidget({
    super.key,
    required this.categoryInfo,
    required this.workerName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF33816C).withOpacity(0.1),
            const Color(0xFF33816C).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFF33816C).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with category icon and name
            Row(
              children: [
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF33816C),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: _buildCategoryImage(),
                  ),
                ),
                
                SizedBox(width: 12.w),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        categoryInfo.displayName,
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF33816C),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'by $workerName',
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 16.h),
            
            // Category Description
            Text(
              'About ${categoryInfo.displayName} Services',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            
            SizedBox(height: 8.h),
            
            Text(
              _getCategoryDescription(),
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryImage() {
    // Try to get the first available image from the first service's first sub-service's first detail
    String? imageUrl;
    
    if (categoryInfo.services.isNotEmpty &&
        categoryInfo.services.first.subServices.isNotEmpty &&
        categoryInfo.services.first.subServices.first.details.isNotEmpty) {
      imageUrl = categoryInfo.services.first.subServices.first.details.first.detailsImage1;
    }
    
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            _getCategoryIcon(categoryInfo.name),
            color: Colors.white,
            size: 24.sp,
          );
        },
      );
    } else {
      return Icon(
        _getCategoryIcon(categoryInfo.name),
        color: Colors.white,
        size: 24.sp,
      );
    }
  }

  String _getCategoryDescription() {
    // Try to get description from the first available detail
    if (categoryInfo.services.isNotEmpty &&
        categoryInfo.services.first.subServices.isNotEmpty &&
        categoryInfo.services.first.subServices.first.details.isNotEmpty) {
      return categoryInfo.services.first.subServices.first.details.first.detailsDescription;
    }
    
    // Fallback description based on category
    return _getFallbackDescription(categoryInfo.name);
  }

  String _getFallbackDescription(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'beautician':
        return 'Professional beauty and grooming services including haircuts, facials, makeup, and more.';
      case 'electrician':
        return 'Expert electrical services for home and commercial installations, repairs, and maintenance.';
      case 'plumber':
        return 'Reliable plumbing services including repairs, installations, and maintenance for all your water and drainage needs.';
      case 'priest':
        return 'Traditional religious services and ceremonies performed with devotion and cultural authenticity.';
      case 'househelp':
        return 'Professional housekeeping and domestic services to keep your home clean and organized.';
      case 'carpenter':
        return 'Skilled woodwork and carpentry services for furniture, repairs, and custom installations.';
      case 'tutor':
        return 'Qualified educational services for students of all ages and subjects.';
      case 'painter':
        return 'Professional painting services for homes, offices, and commercial spaces.';
      default:
        return 'Professional services with years of experience and quality guaranteed.';
    }
  }

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'beautician':
        return Icons.face_retouching_natural;
      case 'electrician':
        return Icons.electrical_services;
      case 'plumber':
        return Icons.plumbing;
      case 'priest':
        return Icons.temple_hindu;
      case 'househelp':
        return Icons.cleaning_services;
      case 'carpenter':
        return Icons.carpenter;
      case 'tutor':
        return Icons.school;
      case 'painter':
        return Icons.format_paint;
      default:
        return Icons.work;
    }
  }
} 