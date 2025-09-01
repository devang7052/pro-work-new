import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/features/home/controller/home_controller.dart';
import '../../../../utils/responsive_helper.dart';

class WelcomeWidget extends StatelessWidget {
  final HomeState state;

  const WelcomeWidget({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    String welcomeText = 'Welcome';
    
    if (state.isSignedIn && 
        state.userPersonalData != null && 
        state.userPersonalData!.name != null && 
        state.userPersonalData!.name!.isNotEmpty) {
      welcomeText += ', ${state.userPersonalData!.name}!';
    } else {
      welcomeText += '!';
    }
    
    return Text(
      'Welcome back!',
      style: GoogleFonts.inter(
        fontSize: ResponsiveHelper.getResponsiveFontSize(
          context, 
          phoneSize: 24, 
          mediumTabletSize: 26,
          largeTabletSize: 28
        ),
        fontWeight: FontWeight.w600,
        color: Colors.black,
      ),
    );
  }
}