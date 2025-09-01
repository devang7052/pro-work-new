import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart';
import '../../../models/worker_search/worker_search_response_model.dart';
import '../../../utils/responsive_helper.dart';

class WorkerCardWidget extends StatelessWidget {
  final WorkerModel worker;
  final VoidCallback onTap;

  const WorkerCardWidget({
    super.key,
    required this.worker,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 16, mediumTabletRadius: 18, largeTabletRadius: 20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.grey[100]!,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 16, mediumTabletRadius: 18, largeTabletRadius: 20),
          ),
          child: Padding(
            padding: ResponsiveHelper.isTablet(context)
                ? EdgeInsets.all(20.w)
                : EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Worker Avatar
                    Container(
                      width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 56, mediumTabletSize: 60, largeTabletSize: 64),
                      height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 56, mediumTabletSize: 60, largeTabletSize: 64),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                        ),
                        border: Border.all(
                          color: Colors.green[100]!,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        _getCategoryIcon(worker.shopCategory),
                        color: Colors.green[600],
                        size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 28, mediumTabletSize: 30, largeTabletSize: 32),
                      ),
                    ),
                    SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
                    
                    // Worker Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            worker.shopName,
                            style: GoogleFonts.inter(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                          Text(
                            worker.fullName,
                            style: GoogleFonts.inter(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                          Row(
                            children: [
                              Icon(
                                Icons.work_outline,
                                size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                                color: Colors.grey[500],
                              ),
                              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
                              Text(
                                worker.shopCategory,
                                style: GoogleFonts.inter(
                                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
                                  color: Colors.grey[500],
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12, mediumTabletSpacing: 14, largeTabletSpacing: 16)),
                
                // Description
                if (worker.shopDescription.isNotEmpty) ...[
                  Text(
                    worker.shopDescription,
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 13, mediumTabletSize: 14, largeTabletSize: 15),
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
                ],
                
                // Contact Info
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                      color: Colors.grey[500],
                    ),
                    SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 6, mediumTabletSpacing: 7, largeTabletSpacing: 8)),
                    Text(
                      worker.shopPhoneNumber,
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 13, mediumTabletSize: 14, largeTabletSize: 15),
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: ResponsiveHelper.isTablet(context)
                          ? EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h)
                          : EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 6, mediumTabletRadius: 7, largeTabletRadius: 8),
                        ),
                        border: Border.all(
                          color: Colors.green[200]!,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Available',
                        style: GoogleFonts.inter(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 11, mediumTabletSize: 12, largeTabletSize: 13),
                          color: Colors.green[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'beautician':
        return Icons.face_retouching_natural;
      case 'plumber':
        return Icons.plumbing;
      case 'electrician':
        return Icons.electrical_services;
      case 'carpenter':
        return Icons.carpenter;
      case 'painter':
        return Icons.format_paint;
      case 'tutor':
        return Icons.school;
      case 'househelp':
        return Icons.cleaning_services;
      case 'priest':
        return Icons.temple_hindu;
      default:
        return Icons.work;
    }
  }
} 