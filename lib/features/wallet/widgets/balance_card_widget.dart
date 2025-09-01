import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/wallet_state.dart';
import '../../../../utils/responsive_helper.dart';

class BalanceCardWidget extends StatelessWidget {
  final WalletState state;

  const BalanceCardWidget({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.all(20.w)
          : EdgeInsets.all(15.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Current Balance :',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF33816C),
            ),
          ),
          if (state.isLoadingBalance)
            SizedBox(
              width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
              height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
              child: CircularProgressIndicator(
                color: const Color(0xFF33816C),
                strokeWidth: ResponsiveHelper.isTablet(context) ? 3 : 2,
              ),
            )
          else
            Text(
              ' Rs ${state.currentBalance.toStringAsFixed(0)}',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF33816C),
              ),
            ),
        ],
      ),
    );
  }
} 