import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class DateTimeWidget extends StatelessWidget {
  final String formattedSelectedDate;
  final String formattedSelectedTime;
  final VoidCallback onDateTap;
  final VoidCallback onTimeTap;

  const DateTimeWidget({
    super.key,
    required this.formattedSelectedDate,
    required this.formattedSelectedTime,
    required this.onDateTap,
    required this.onTimeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.all(12.w)
          : EdgeInsets.all(8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Date & Time',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF33816C),
            ),
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
          
          // Date and Time Row
          Row(
            children: [
              // Date Selection
              Expanded(
                child: _buildSelectionCard(
                  context,
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: formattedSelectedDate,
                  onTap: onDateTap,
                  isSelected: formattedSelectedDate != 'Select Date',
                ),
              ),
              
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
              
              // Time Selection
              Expanded(
                child: _buildSelectionCard(
                  context,
                  icon: Icons.access_time_outlined,
                  label: 'Time',
                  value: formattedSelectedTime,
                  onTap: onTimeTap,
                  isSelected: formattedSelectedTime != 'Select Time',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.all(16.w)
            : EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFF33816C).withOpacity(0.05)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 10, largeTabletRadius: 12),
          ),
          border: Border.all(
            color: isSelected 
                ? const Color(0xFF33816C) 
                : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                  color: isSelected 
                      ? const Color(0xFF33816C)
                      : Colors.grey.shade600,
                ),
                
                SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
                
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                    fontWeight: FontWeight.w500,
                    color: isSelected 
                        ? const Color(0xFF33816C)
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
            
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                fontWeight: FontWeight.w600,
                color: isSelected 
                    ? const Color(0xFF33816C)
                    : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 