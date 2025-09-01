import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/wallet_state.dart';
import '../../../../utils/responsive_helper.dart';

class LoadMoreWidget extends StatelessWidget {
  final WalletState state;
  final VoidCallback onLoadMore;

  const LoadMoreWidget({
    super.key,
    required this.state,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingMoreTransactions) {
      return Container(
        padding: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.all(20.w)
            : EdgeInsets.all(16.w),
        child: Center(
          child: CircularProgressIndicator(
            color: const Color(0xFF33816C),
            strokeWidth: ResponsiveHelper.isTablet(context) ? 3 : 2,
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(
        top: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12),
        bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20),
      ),
      child: ElevatedButton(
        onPressed: onLoadMore,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF33816C),
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 48, mediumTabletHeight: 52, largeTabletHeight: 56)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
            ),
          ),
        ),
        child: Text(
          'Load More Transactions',
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
} 