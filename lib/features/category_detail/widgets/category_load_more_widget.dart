import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class CategoryLoadMoreWidget extends StatelessWidget {
  final bool isLoading;
  final bool hasMore;
  final VoidCallback onLoadMore;
  final int currentCount;
  final int totalCount;

  const CategoryLoadMoreWidget({
    super.key,
    required this.isLoading,
    required this.hasMore,
    required this.onLoadMore,
    required this.currentCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingWidget(context);
    }

    if (!hasMore) {
      return const SizedBox.shrink();
    }

    return _buildLoadMoreButton(context);
  }

  Widget _buildLoadingWidget(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
      child: Column(
        children: [
          CircularProgressIndicator(
            color: const Color(0xFF33816C),
            strokeWidth: ResponsiveHelper.isTablet(context) ? 3 : 2,
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
          Text(
            'Loading more workers...',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
      child: Column(
        children: [
          // Progress info
          if (totalCount > 0)
            Padding(
              padding: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
              child: Text(
                'Showing $currentCount of $totalCount workers',
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          
          // Load more button
          ElevatedButton(
            onPressed: onLoadMore,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF33816C),
              elevation: 0,
              side: const BorderSide(
                color: Color(0xFF33816C),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 10, largeTabletRadius: 12),
                ),
              ),
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h)
                  : EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.refresh,
                  size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 16, mediumTabletSize: 18, largeTabletSize: 20),
                  color: const Color(0xFF33816C),
                ),
                SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
                Text(
                  'Load More Workers',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF33816C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 