import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/profile_edit_controller.dart';
import '../../../models/user_personal/user_personal_response_model.dart';
import '../../../utils/responsive_helper.dart';

class ProfileEditScreen extends StatefulWidget {
  final UserPersonalData? userData;

  const ProfileEditScreen({
    super.key,
    this.userData,
  });

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late ProfileEditController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ProfileEditController(userData: widget.userData);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: StreamBuilder<ProfileEditState>(
        stream: _controller.profileEditStateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  children: [
                    // Header with back button
                    _buildHeader(),
                    // Profile picture section
                    _buildProfilePicture(),
                    SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 30, mediumTabletSpacing: 35, largeTabletSpacing: 40)),
                    // Form fields
                    _buildForm(state),
                    SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h)
          : EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              children: [
                Transform.rotate(
                  angle: 3.1416/2, // 180 degrees in radians (π)
                  child: Image.asset(
                    'assets/icons/downArrow.png',
                    width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                    height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 24, mediumTabletSize: 26, largeTabletSize: 28),
                    color: const Color(0xFF33816C),
                  ),
                ),
                SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
                Text(
                  'Back',
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
                    color: const Color(0xFF33816C),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          
          // Title
          Padding(
            padding: EdgeInsets.only(top: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 30, mediumTabletSpacing: 35, largeTabletSpacing: 40)),
            
            child: Text(
              'Edit Profile',
              style: GoogleFonts.inter(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF323232),
                
              ),
            ),
          ),
          const Spacer(),
          // Empty space for balance
          SizedBox(width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 80, mediumTabletWidth: 90, largeTabletWidth: 100)),

        ],
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Center(
      child: Stack(
        children: [
          // Profile picture container
          Container(
            width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 120, mediumTabletSize: 130, largeTabletSize: 140),
            height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 120, mediumTabletSize: 130, largeTabletSize: 140),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF7DE1A),
                width: ResponsiveHelper.isTablet(context) ? 5.w : 4.w,
              ),
              color: Colors.white,
            ),
            child: Center(
              child: Text(
                _getInitial(_controller.currentState.name),
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 36, mediumTabletSize: 39, largeTabletSize: 42),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF33816C),
                ),
              ),
            ),
          ),
          // Camera icon overlay
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 36, mediumTabletSize: 39, largeTabletSize: 42),
              height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 36, mediumTabletSize: 39, largeTabletSize: 42),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF33816C),
                border: Border.all(
                  color: Colors.white,
                  width: ResponsiveHelper.isTablet(context) ? 3.w : 2.w,
                ),
              ),
              child: Icon(
                Icons.camera_alt,
                size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 18, mediumTabletSize: 20, largeTabletSize: 22),
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(ProfileEditState state) {
    return Padding(
      padding: ResponsiveHelper.isTablet(context)
          ? EdgeInsets.symmetric(horizontal: 40.w)
          : EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          // Name field
          _buildTextField(
            label: 'Name',
            value: state.name,
            onChanged: _controller.updateName,
            icon: Icons.person_outline,
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20, mediumTabletSpacing: 22, largeTabletSpacing: 24)),
          
          // Email field
          _buildTextField(
            label: 'Email',
            value: state.email,
            onChanged: _controller.updateEmail,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 40, mediumTabletSpacing: 45, largeTabletSpacing: 50)),
          
          // Error message
          if (state.errorMessage != null)
            Container(
              width: double.infinity,
              padding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h)
                  : EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              margin: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16, mediumTabletSpacing: 18, largeTabletSpacing: 20)),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 10, largeTabletRadius: 12),
                ),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                state.errorMessage!,
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14, mediumTabletSize: 15, largeTabletSize: 16),
                  color: Colors.red.shade700,
                ),
              ),
            ),
          
          // Save Changes button
          SizedBox(
            width: ResponsiveHelper.getResponsiveWidth(context, phoneWidth: 117, mediumTabletWidth: 128, largeTabletWidth: 140),
            height: ResponsiveHelper.getResponsiveHeight(context, phoneHeight: 37, mediumTabletHeight: 40, largeTabletHeight: 44),
            child: ElevatedButton(
              onPressed: state.isLoading ? null : _controller.saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF33816C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8, mediumTabletRadius: 9, largeTabletRadius: 10),
                  ),
                ),
                elevation: 0,
              ),
              child: state.isLoading
                  ? SizedBox(
                      width: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                      height: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
                      child: CircularProgressIndicator(
                        strokeWidth: ResponsiveHelper.isTablet(context) ? 3.w : 2.w,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Save Changes',
                      style: GoogleFonts.inter(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 10, mediumTabletSize: 11, largeTabletSize: 12),
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required Function(String)? onChanged,
    required IconData icon,
    bool isReadOnly = false,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18, mediumTabletSize: 19, largeTabletSize: 20),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF323232),
          ),
        ),
        SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8, mediumTabletSpacing: 10, largeTabletSpacing: 12)),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 15, mediumTabletRadius: 16, largeTabletRadius: 18),
            ),
            border: Border.all(
              color: const Color(0xFF33816C),
              width: 1.w,
            ),
          ),
          child: TextFormField(
            initialValue: value,
            onChanged: onChanged,
            readOnly: isReadOnly,
            keyboardType: keyboardType,
            style: GoogleFonts.inter(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16, mediumTabletSize: 17, largeTabletSize: 18),
              color: isReadOnly ? Colors.grey.shade600 : const Color(0xFF323232),
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: const Color(0xFF33816C),
                size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 20, mediumTabletSize: 22, largeTabletSize: 24),
              ),
              border: InputBorder.none,
              contentPadding: ResponsiveHelper.isTablet(context)
                  ? EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h)
                  : EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            ),
          ),
        ),
      ],
    );
  }

  String _getInitial(String name) {
    if (name.isEmpty) return 'P';
    return name[0].toUpperCase();
  }
} 