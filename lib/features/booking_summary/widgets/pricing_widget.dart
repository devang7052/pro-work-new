import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class PricingWidget extends StatelessWidget {
  final String formattedServiceCharge;
  final String formattedAdditionalCharges;
  final String formattedTotalPrice;

  const PricingWidget({
    super.key,
    required this.formattedServiceCharge,
    required this.formattedAdditionalCharges,
    required this.formattedTotalPrice,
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
          // SizedBox(height: 16.h),
          
          // Service Charge Row
          _buildPriceRow(
            context,
            label: 'Service Charge',
            amount: formattedServiceCharge,
            isSubtotal: true,
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
          
          // Additional Charges Row
          _buildPriceRow(
            context,
            label: 'Additional Charges',
            amount: formattedAdditionalCharges,
            isSubtotal: true,
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
          
          // Divider
          Container(
            height: 1,
            width: double.infinity,
            color: Colors.grey.shade300,
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
          
          // Total Row
          _buildPriceRow(
            context,
            label: 'Total Amount',
            amount: formattedTotalPrice,
            isTotal: true,
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
          
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    BuildContext context, {
    required String label,
    required String amount,
    bool isSubtotal = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isTotal 
                ? ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22)
                : ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            color: const Color(0xFF33816C),
          ),
        ),
        
        Text(
          amount,
          style: GoogleFonts.inter(
            fontSize: isTotal 
                ? ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22)
                : ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            color: const Color(0xFF33816C) 
          ),
        ),
      ],
    );
  }
} 