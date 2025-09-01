import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controller/profile_controller.dart';
import '../../../../utils/responsive_helper.dart';

class ProfileHeader extends StatelessWidget {
  final ProfileState state;
  final ProfileController controller;

  const ProfileHeader({
    Key? key,
    required this.state,
    required this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Yellow background container - only half height, with rounded bottom corners
        Container(
          width: double.infinity,
          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 145, mediumTabletHeight: 162, largeTabletHeight: 180),
          decoration: BoxDecoration(
            color: const Color(0xFFF7DE1A),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(
                ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 15, mediumTabletRadius: 17, largeTabletRadius: 20),
              ),
              bottomRight: Radius.circular(
                ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 15, mediumTabletRadius: 17, largeTabletRadius: 20),
              ),
            ),
          ),
          padding: ResponsiveHelper.isTablet(context)
              ? EdgeInsets.all(24.w)
              : EdgeInsets.all(16.w),
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back button with custom down arrow icon
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 10, mediumTabletSpacing: 13, largeTabletSpacing: 16)),
                    child: Row(
                      children: [
                        Transform.rotate(
                          angle: 3.1416/2, // 180 degrees in radians (π)
                          child: Image.asset(
                            'assets/icons/downArrow.png',
                            width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                            height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                            color: Color(0xFF33816C),
                          ),
                        ),
                        Text(
                          'Back',
                          style: GoogleFonts.inter(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                            color: Color(0xFF33816C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // White space below yellow portion
        Container(
          width: double.infinity,
          height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 80, mediumTabletHeight: 90, largeTabletHeight: 100),
          margin: EdgeInsets.only(top: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 150, mediumTabletHeight: 170, largeTabletHeight: 190)),
          color: Colors.white,
        ),
        // Profile content with image on left, text on right
        Positioned(
          top: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 100, mediumTabletHeight: 115, largeTabletHeight: 130),
          left: ResponsiveHelper.isTablet(context) ? 32.w : 23.w,
          right: ResponsiveHelper.isTablet(context) ? 24.w : 16.w,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile picture with initial
              Container(
                width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 160, mediumTabletSize: 170, largeTabletSize: 180),
                height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 160, mediumTabletSize: 170, largeTabletSize: 180),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Color(0xFFF7DE1A),
                    width: ResponsiveHelper.isTablet(context) ? 6.w : 5.w,
                  ),
                  color: Colors.white,
                ),
                child: Center(
                  child: Text(
                    state.userData != null ? _getInitial(state.userData!.name) : 'P',
                    style: GoogleFonts.inter(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 48, mediumTabletSize: 52, largeTabletSize: 56),
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
              SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 20, largeTabletSpacing: 24)),
              // Show user data and appropriate button based on name/email availability
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 60, mediumTabletHeight: 70, largeTabletHeight: 80)),
                  child: _buildProfileContent(state, controller, context),
                ),
              ),
            ],
          ),
        ),
        // Space for the header elements
        SizedBox(height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 100, mediumTabletHeight: 115, largeTabletHeight: 130)),
      ],
    );
  }

  Widget _buildProfileContent(ProfileState state, ProfileController controller, BuildContext context) {
    // Check if name and email are present and not empty
    bool hasNameAndEmail = state.userData != null && 
                          state.userData!.name.trim().isNotEmpty && 
                          state.userData!.email.trim().isNotEmpty;

    if (hasNameAndEmail) {
      // Show user data with Edit Profile button
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // User name
          Text(
            state.userData!.name,
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
              fontWeight: FontWeight.w600,
              color: Color(0xFF323232),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
          // User email
          Text(
            state.userData!.email,
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12, mediumTabletSize: 13, largeTabletSize: 14),
              fontWeight: FontWeight.w400,
              color: Color(0xFF323232),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 10, mediumTabletSpacing: 11, largeTabletSpacing: 12)),
          // Edit Profile Button
          ElevatedButton(
            onPressed: () => controller.navigateToEditProfile(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF33816C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 9, largeTabletRadius: 10),
                ),
              ),
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h)
                  : EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
            ),
            child: Text(
              'Edit profile',
              style: TextStyle(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    } else {
      // Show Add Profile button if name or email is empty/null
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Complete Your Profile',
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 18, largeTabletSize: 20),
              fontWeight: FontWeight.w600,
              color: Color(0xFF323232),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4, mediumTabletSpacing: 5, largeTabletSpacing: 6)),
          // Add Profile Button
          ElevatedButton(
            onPressed: () => controller.navigateToAddProfile(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF33816C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 9, largeTabletRadius: 10),
                ),
              ),
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h)
                  : EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
            ),
            child: Text(
              'Add Profile',
              style: TextStyle(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    }
  }

  String _getInitial(String name) {
    if (name.isEmpty) return 'P';
    return name[0].toUpperCase();
  }
} 






