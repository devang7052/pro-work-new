import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/wallet/wallet_transaction_response_model.dart';
import '../../../../utils/responsive_helper.dart';

class TransactionCardWidget extends StatelessWidget {
  final WalletTransactionData transaction;

  const TransactionCardWidget({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    
    return Container(
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.only(left: 20.w, right: 20.w, top: 16.h, bottom: 16.h)
          : EdgeInsets.only(left: 16.w, right: 16.w, top: 12.h, bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
        border: Border.all(color: Colors.black),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description ?? (isCredit ? 'Credit balance added' : 'Debit transaction'),
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
                    fontWeight: FontWeight.w600,
                    color: isCredit ? const Color(0xFF33816C) : Colors.grey[600],
                  ),
                ),
                SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                Text(
                  _formatDate(transaction.transactionDate),
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 15, mediumTabletSize: 16, largeTabletSize: 17),
                    fontWeight: FontWeight.w500,
                    color: isCredit ? const Color(0xFF33816C) : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? '+' : '-'}₹ ${transaction.amount.toStringAsFixed(2)}',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
              fontWeight: FontWeight.w500,
              color: isCredit ? const Color(0xFF33816C) : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    final day = date.day;
    String dayWithSuffix;
    
    if (day >= 11 && day <= 13) {
      dayWithSuffix = '${day}th';
    } else {
      switch (day % 10) {
        case 1:
          dayWithSuffix = '${day}st';
          break;
        case 2:
          dayWithSuffix = '${day}nd';
          break;
        case 3:
          dayWithSuffix = '${day}rd';
          break;
        default:
          dayWithSuffix = '${day}th';
      }
    }
    
    return '$dayWithSuffix ${months[date.month - 1]} ${date.year}';
  }
} 