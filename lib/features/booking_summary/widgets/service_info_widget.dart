import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class ServiceInfoWidget extends StatelessWidget {
  final String workerName;
  final String categoryName;
  final String serviceName;

  const ServiceInfoWidget({
    super.key,
    required this.workerName,
    required this.categoryName,
    required this.serviceName,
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
            workerName,
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF33816C),
            ),
          ),
          
          
          // // Worker Name Row
          // _buildInfoRow(
          //   icon: Icons.person_outline,
          //   label: 'Worker',
          //   value: workerName,
          // ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
          
          // Category Row
          _buildInfoRow(
            context,
            icon: Icons.category_outlined,
            label: 'Category',
            value: categoryName,
          ),
          
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
          
          // Service Row
          _buildInfoRow(
            context,
            icon: Icons.build_outlined,
            label: 'Service',
            value: serviceName,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF33816C),
                ),
              ),
              
              SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
              
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 15, mediumTabletSize: 16, largeTabletSize: 17),
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF33816C),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
} 