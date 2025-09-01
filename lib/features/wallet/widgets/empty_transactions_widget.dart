import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'deposit_button_widget.dart';
import '../../../../utils/responsive_helper.dart';

class EmptyTransactionsWidget extends StatelessWidget {
  final VoidCallback? onDeposit;

  const EmptyTransactionsWidget({super.key, this.onDeposit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.all(40.w)
          : EdgeInsets.all(32.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 64, mediumTabletSize: 72, largeTabletSize: 80),
            color: Colors.grey[400],
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
          Text(
            'No transactions yet',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
          Text(
            'Your transaction history will appear here',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 32, mediumTabletSpacing: 36, largeTabletSpacing: 40)),
          WithdrawButtonWidget(onPressed: onDeposit),
        ],
      ),
    );
  }
} 