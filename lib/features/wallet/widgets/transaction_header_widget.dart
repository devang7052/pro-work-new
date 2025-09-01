import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class TransactionHeaderWidget extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onFilterChanged;

  const TransactionHeaderWidget({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: ResponsiveHelper.getResponsivePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Transaction History',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
              fontWeight: FontWeight.w400,
              color: Color(0xFF323232),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
          
          // Filter Buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterButton(context, 'All Transactions'),
                SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
                _buildFilterButton(context, 'Additions'),
                SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
                _buildFilterButton(context, 'Deductions'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context, String title) {
    final isSelected = selectedFilter == title;
    return GestureDetector(
      onTap: () {
        onFilterChanged(title);
      },
      child: Container(
        padding: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h)
            : EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF323232) : Colors.transparent,
          border: Border.all(
            color: const Color(0xFF323232),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 6, mediumTabletRadius: 7, largeTabletRadius: 8),
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
            fontWeight: FontWeight.w400,
            color: isSelected ? Colors.white : const Color(0xFF323232),
          ),
        ),
      ),
    );
  }
} 