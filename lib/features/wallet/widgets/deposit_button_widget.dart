import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../utils/responsive_helper.dart';

class DepositButtonWidget extends StatelessWidget {
  final VoidCallback? onPressed;

  const DepositButtonWidget({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed ?? () {
          // TODO: Implement deposit functionality
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Deposit functionality coming soon!'),
              backgroundColor: Color(0xFF33816C),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF33816C),
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 56, mediumTabletHeight: 60, largeTabletHeight: 64)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
            ),
          ),
          elevation: 2,
        ),
        child: Text(
          'Deposit',
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class WithdrawButtonWidget extends StatelessWidget {
  final VoidCallback? onPressed;

  const WithdrawButtonWidget({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed ?? () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Withdraw functionality coming soon!'),
              backgroundColor: Color(0xFF33816C),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF33816C),
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 56, mediumTabletHeight: 60, largeTabletHeight: 64)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
            ),
          ),
          elevation: 2,
        ),
        child: Text(
          'Withdraw',
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}