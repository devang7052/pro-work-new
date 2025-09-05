import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/detailed_service_state.dart';

class ServiceDetailCardWidget extends StatelessWidget {
  final DetailedServiceItem serviceItem;
  final VoidCallback? onBookNow;
  final Function(int)? onSubServiceSelected;
  final Function(int)? onDetailSelected;

  const ServiceDetailCardWidget({
    super.key,
    required this.serviceItem,
    this.onBookNow,
    this.onSubServiceSelected,
    this.onDetailSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.only(left: 8.w, right: 8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // // Service Name
          // Text(
          //   serviceItem.displayName,
          //   style: GoogleFonts.inter(
          //     fontSize: 24.sp,
          //     fontWeight: FontWeight.w600,
          //     color: const Color(0xFFF7DE1A),
          //   ),
          // ),

          // SizedBox(height: 12.h),

          // Sub Services Tabs (if multiple sub services)
          if (serviceItem.subServices.length > 1) ...[
            _buildSubServiceTabs(),
            SizedBox(height: 12.h),
          ],

          // Details Selection (if current sub service has multiple details)
          if (serviceItem.availableDetails.length > 1) ...[
            _buildDetailsSelection(),
            SizedBox(height: 12.h),
          ],

          // Current Detail Content
          if (serviceItem.currentDetail != null) ...[
            _buildCurrentDetailContent(),
          ] else ...[
            _buildFallbackContent(),
          ],
        ],
      ),
    );
  }

  Widget _buildSubServiceTabs() {
    return Container(
      height: 35.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: serviceItem.subServices.length,
        itemBuilder: (context, index) {
          final subService = serviceItem.subServices[index];
          final isSelected = index == serviceItem.selectedSubServiceIndex;

          return GestureDetector(
            onTap: () => onSubServiceSelected?.call(index),
            child: Container(
              margin: EdgeInsets.only(right: 8.w),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color:
                    isSelected ? const Color(0xFF33816C) : Colors.transparent,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: const Color(0xFF33816C), width: 1),
              ),
              child: Text(
                subService.service,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF33816C),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailsSelection() {
    return Container(
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children:
            serviceItem.availableDetails.asMap().entries.map((entry) {
              final index = entry.key;
              final detail = entry.value;
              final isSelected = index == serviceItem.selectedDetailIndex;

              return GestureDetector(
                onTap: () => onDetailSelected?.call(index),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? const Color(0xFFF7DE1A)
                            : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color:
                          isSelected
                              ? const Color(0xFFF7DE1A)
                              : Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    detail.detailsName,
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color:
                          isSelected
                              ? const Color(0xFF33816C)
                              : Colors.grey.shade600,
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildCurrentDetailContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Content
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Detail Name
              Text(
                serviceItem.currentDetail!.detailsName,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF33816C),
                ),
              ),

              SizedBox(height: 8.h),

              // Service Description
              Text(
                serviceItem.description,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF323232),
                  height: 1.4,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 12.h),

              // Book Now Button
              SizedBox(
                height: 36.h,
                width: 111.w,
                child: ElevatedButton(
                  onPressed: onBookNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF33816C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    elevation: 0,
                  ),
                  child: Text(
                    'Book Now',
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: 16.w),

        // Right Image and Price
        Column(
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Colors.grey.shade100,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: _buildServiceImage(),
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(
                  Icons.currency_rupee,
                  size: 14.sp,
                  color: const Color(0xFF33816C),
                ),
                Text(
                  '${serviceItem.totalPrice.toStringAsFixed(0)}',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF33816C),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFallbackContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Content
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Service Description
              Text(
                'No details available for this service.',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF323232),
                  height: 1.4,
                ),
              ),

              SizedBox(height: 12.h),

              // Book Now Button (disabled)
              SizedBox(
                height: 36.h,
                width: 111.w,
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    elevation: 0,
                  ),
                  child: Text(
                    'Not Available',
                    style: GoogleFonts.inter(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: 16.w),

        // Right Image
        Column(
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Colors.grey.shade100,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: _buildServiceImage(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServiceImage() {
    // Try to use the service image from category info
    // For now, return a placeholder with service icon
    return Container(
      color: const Color(0xFF33816C).withOpacity(0.1),
      child: Center(
        child: Icon(
          _getServiceIcon(),
          size: 40.sp,
          color: const Color(0xFF33816C),
        ),
      ),
    );
  }

  IconData _getServiceIcon() {
    // Use the current detail name if available, otherwise use service name
    final serviceName =
        (serviceItem.currentDetail?.detailsName ?? serviceItem.displayName)
            .toLowerCase();

    if (serviceName.contains('facial') || serviceName.contains('face')) {
      return Icons.face_retouching_natural;
    } else if (serviceName.contains('hair') || serviceName.contains('cut')) {
      return Icons.content_cut;
    } else if (serviceName.contains('makeup') ||
        serviceName.contains('beauty')) {
      return Icons.brush;
    } else if (serviceName.contains('manicure') ||
        serviceName.contains('nail')) {
      return Icons.pan_tool;
    } else if (serviceName.contains('massage') ||
        serviceName.contains('therapy')) {
      return Icons.spa;
    } else if (serviceName.contains('wax') ||
        serviceName.contains('threading')) {
      return Icons.face;
    } else if (serviceName.contains('pedicure') ||
        serviceName.contains('foot')) {
      return Icons.accessibility_new;
    } else if (serviceName.contains('ac') || serviceName.contains('air')) {
      return Icons.ac_unit;
    } else if (serviceName.contains('fan')) {
      return Icons.air;
    } else if (serviceName.contains('electric') ||
        serviceName.contains('wiring')) {
      return Icons.electrical_services;
    } else if (serviceName.contains('plumb') || serviceName.contains('pipe')) {
      return Icons.plumbing;
    } else if (serviceName.contains('paint')) {
      return Icons.format_paint;
    } else if (serviceName.contains('carpenter') ||
        serviceName.contains('wood')) {
      return Icons.carpenter;
    } else if (serviceName.contains('clean')) {
      return Icons.cleaning_services;
    } else if (serviceName.contains('cook')) {
      return Icons.restaurant;
    } else if (serviceName.contains('tutor') || serviceName.contains('class')) {
      return Icons.school;
    } else if (serviceName.contains('pooja') ||
        serviceName.contains('priest')) {
      return Icons.temple_hindu;
    } else {
      return Icons.star;
    }
  }
}
