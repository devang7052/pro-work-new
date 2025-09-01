import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../utils/responsive_helper.dart';

class SearchHeaderWidget extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final FocusNode? focusNode;

  const SearchHeaderWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: ResponsiveHelper.getResponsivePadding(context),
      child: Container(
        width: double.infinity,
        padding: ResponsiveHelper.isTablet(context)
            ? EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h)
            : EdgeInsets.symmetric(horizontal: 18.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: Color(0xFFE5E5E5),
          borderRadius: BorderRadius.circular(
            ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 12, mediumTabletRadius: 14, largeTabletRadius: 16),
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/icons/searchIcon.png',
              width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
              height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
            ),
            SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 15, mediumTabletSpacing: 17, largeTabletSpacing: 20)),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                decoration: InputDecoration(
                  hintText: "Quick help? Try 'Electrician..'",
                  hintStyle: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                    fontWeight: FontWeight.w400,
                    color: Color(0xFFADADAD),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          onPressed: onClear,
                          icon: Icon(
                            Icons.clear,
                            color: Color(0xFFADADAD),
                            size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                          ),
                        )
                      : null,
                ),
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                ),
                textInputAction: TextInputAction.search,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 