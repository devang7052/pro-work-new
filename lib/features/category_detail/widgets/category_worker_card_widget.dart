import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart';
import '../../../models/worker_search/worker_search_response_model.dart';
import '../../../utils/responsive_helper.dart';
import '../../detailed_service/screens/detailed_service_screen.dart';

class CategoryWorkerCardWidget extends StatelessWidget {
  final WorkerModel worker;
  final VoidCallback? onTap;

  const CategoryWorkerCardWidget({
    super.key,
    required this.worker,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 16, largeTabletSpacing: 20)),
      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 140, mediumTabletHeight: 170, largeTabletHeight: 210),
      decoration: BoxDecoration(
        color: const Color(0xFF33816C),
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
        ),
        child: Row(
          children: [
            // Left Section - Green Background with Content
            Expanded(
              flex: 2,
              child: Padding(
                padding: ResponsiveHelper.isTablet(context)
                    ? EdgeInsets.all(20.w)
                    : EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Shop Name
                    Text(
                      worker.shopName,
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 6, mediumTabletSpacing: 7, largeTabletSpacing: 8)),

                    // Shop Description
                    Expanded(
                      child: Text(
                        worker.shopDescription,
                        style: GoogleFonts.inter(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    // View All Services Button
                    SizedBox(
                      width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 100, mediumTabletWidth: 110, largeTabletWidth: 120),
                      height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 28, mediumTabletHeight: 30, largeTabletHeight: 32),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailedServiceScreen(
                                workerId: worker.id,
                                categoryName: worker.shopCategory,
                                workerName: worker.shopName,
                                description: worker.shopDescription,
                                contactNumber: worker.shopPhoneNumber,
                                email: worker.shopEmail,
                                address: '${worker.shopAddress}, ${worker.areas}, ${worker.city}',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF33816C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 6, mediumTabletRadius: 7, largeTabletRadius: 8),
                            ),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'View all services',
                          style: GoogleFonts.inter(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Right Section - Image
            Expanded(
              flex: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(
                    ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                  ),
                  bottomRight: Radius.circular(
                    ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
                  ),
                ),
                child: worker.shopPhoto1 != null
                    ? Image.network(
                        worker.shopPhoto1!,
                        fit: BoxFit.cover,
                        height: double.infinity,
                        width: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderImage(context);
                        },
                      )
                    : _buildPlaceholderImage(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage(BuildContext context) {
    IconData serviceIcon;
    switch (worker.shopCategory.toLowerCase()) {
      case 'beautician':
        serviceIcon = Icons.face_retouching_natural;
        break;
      case 'plumber':
        serviceIcon = Icons.plumbing;
        break;
      case 'electrician':
        serviceIcon = Icons.electrical_services;
        break;
      case 'carpenter':
        serviceIcon = Icons.carpenter;
        break;
      case 'painter':
        serviceIcon = Icons.format_paint;
        break;
      case 'tutor':
        serviceIcon = Icons.school;
        break;
      case 'househelp':
        serviceIcon = Icons.cleaning_services;
        break;
      case 'priest':
        serviceIcon = Icons.temple_hindu;
        break;
      default:
        serviceIcon = Icons.work;
    }
    
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white.withOpacity(0.9),
      child: Icon(
        serviceIcon,
        color: const Color(0xFF33816C),
        size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 30, mediumTabletSize: 35, largeTabletSize: 40),
      ),
    );
  }
} 