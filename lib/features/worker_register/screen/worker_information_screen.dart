import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/routes/app_routes.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/checksharedprefrence.dart';
import 'package:google_fonts/google_fonts.dart';

class WorkerInformationScreen extends StatelessWidget {
  const WorkerInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WorkerInformationView();
  }
}

class WorkerInformationView extends StatelessWidget {
  const WorkerInformationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow,
      appBar: AppBar(
        backgroundColor: Colors.yellow,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              padding:
                  ResponsiveHelper.isTablet(context)
                      ? EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h)
                      : EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Color(0xFF008000),
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getResponsiveBorderRadius(
                    context,
                    phoneRadius: 8,
                    mediumTabletRadius: 10,
                    largeTabletRadius: 12,
                  ),
                ),
              ),
              child: Text(
                'Pro',
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 14,
                    mediumTabletSize: 15,
                    largeTabletSize: 16,
                  ),
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFFD700),
                ),
              ),
            ),
            SizedBox(
              width: ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 4,
                mediumTabletSpacing: 5,
                largeTabletSpacing: 6,
              ),
            ),
            Text(
              'Work',
              style: GoogleFonts.montserrat(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context,
                  phoneSize: 15,
                  mediumTabletSize: 16,
                  largeTabletSize: 18,
                ),
                fontWeight: FontWeight.bold,
                color: Color(0xFF008000),
              ),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: ResponsiveHelper.getResponsivePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 20,
                  mediumTabletSpacing: 22,
                  largeTabletSpacing: 24,
                ),
              ),
              Text(
                'Register with Pro Work and Start your business online',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 32,
                    mediumTabletSize: 34,
                    largeTabletSize: 36,
                  ),
                  fontWeight: FontWeight.w600,
                  color: Colors.teal[700],
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 8,
                  mediumTabletSpacing: 10,
                  largeTabletSpacing: 12,
                ),
              ),
              Text(
                'No commission for new shop, Reach more customers easily with our website serving hundreds of thousands of customers daily.',
                textAlign: TextAlign.justify,
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 15,
                    mediumTabletSize: 16,
                    largeTabletSize: 17,
                  ),
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF33816C),
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 18,
                  mediumTabletSpacing: 21,
                  largeTabletSpacing: 24,
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Check if user is already logged in
                  final userId = await CheckSharedPreference.getUserId();

                  if (userId != null && userId.isNotEmpty) {
                    // User is logged in, navigate directly to worker registration
                    print(
                      '🔍 WorkerInformationScreen: User already logged in, navigating to worker registration',
                    );
                    print('🔍 WorkerInformationScreen: UserId = $userId');
                    Navigator.pushNamed(context, AppRoutes.workerRegistration);
                  } else {
                    // User not logged in, navigate to signin with workerlogin=true
                    print(
                      '🔍 WorkerInformationScreen: User not logged in, navigating to signin with workerlogin=true',
                    );
                    print(
                      '🔍 WorkerInformationScreen: Route = ${AppRoutes.signIn}',
                    );
                    print(
                      '🔍 WorkerInformationScreen: Arguments = {\'workerlogin\': true}',
                    );
                    Navigator.pushNamed(
                      context,
                      AppRoutes.signIn,
                      arguments: {'workerlogin': true},
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal[600],
                  padding: ResponsiveHelper.getResponsiveButtonPadding(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getResponsiveBorderRadius(
                        context,
                        phoneRadius: 8,
                        mediumTabletRadius: 10,
                        largeTabletRadius: 12,
                      ),
                    ),
                  ),
                ),
                child: Text(
                  'Register Shop',
                  textAlign: TextAlign.left,
                  style: GoogleFonts.inter(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      phoneSize: 12,
                      mediumTabletSize: 11,
                      largeTabletSize: 12,
                    ),
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 40,
                  mediumTabletSpacing: 45,
                  largeTabletSpacing: 50,
                ),
              ),
              Text(
                'Why should you choose Pro Work?',
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 32,
                    mediumTabletSize: 34,
                    largeTabletSize: 36,
                  ),
                  fontWeight: FontWeight.w600,
                  color: Colors.teal[700],
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 8,
                  mediumTabletSpacing: 10,
                  largeTabletSpacing: 12,
                ),
              ),
              Text(
                'ProWork empowers local professionals to grow their presence, gain consistent work, build trust, and thrive in a digital-first world without needing complex tools.',
                textAlign: TextAlign.justify,
                style: GoogleFonts.inter(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(
                    context,
                    phoneSize: 15,
                    mediumTabletSize: 16,
                    largeTabletSize: 17,
                  ),
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF33816C),
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsiveSpacing(
                  context,
                  phoneSpacing: 34,
                  mediumTabletSpacing: 28,
                  largeTabletSpacing: 32,
                ),
              ),
              // Responsive grid for info cards
              _buildResponsiveInfoCards(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveInfoCards(BuildContext context) {
    if (ResponsiveHelper.isTablet(context)) {
      // For tablets, use a more spacious layout
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildInfoCard(
                context,
                'assets/icons/more.png',
                'More new customers',
              ),
              _buildInfoCard(
                context,
                'assets/icons/no_commision.png',
                'No commission charged',
              ),
            ],
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsiveSpacing(
              context,
              phoneSpacing: 14,
              mediumTabletSpacing: 18,
              largeTabletSpacing: 20,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildInfoCard(
                context,
                'assets/icons/work_flxiblity.png',
                'Work Flexibility',
              ),
            ],
          ),
        ],
      );
    } else {
      // For phones, use the original layout
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoCard(
            context,
            'assets/icons/more.png',
            'More new customers',
          ),
          _buildInfoCard(
            context,
            'assets/icons/no_commision.png',
            'No commission charged',
          ),
          _buildInfoCard(
            context,
            'assets/icons/work_flxiblity.png',
            'Work Flexibility',
          ),
        ],
      );
    }
  }

  Widget _buildInfoCard(BuildContext context, String assetPath, String text) {
    return Container(
      width: ResponsiveHelper.getResponsiveWidth(
        context,
        phoneWidth: 117,
        mediumTabletWidth: 117,
        largeTabletWidth: 120,
      ),
      height: ResponsiveHelper.getResponsiveHeight(
        context,
        phoneHeight: 132,
        mediumTabletHeight: 158,
        largeTabletHeight: 130,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(
            context,
            phoneRadius: 12,
            mediumTabletRadius: 14,
            largeTabletRadius: 16,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.all(
              ResponsiveHelper.getResponsiveSpacing(
                context,
                phoneSpacing: 8,
                mediumTabletSpacing: 10,
                largeTabletSpacing: 12,
              ),
            ),
            child: Image.asset(
              assetPath,
              width: ResponsiveHelper.getResponsiveImageSize(
                context,
                phoneSize: 50,
                mediumTabletSize: 55,
                largeTabletSize: 60,
              ),
              height: ResponsiveHelper.getResponsiveImageSize(
                context,
                phoneSize: 50,
                mediumTabletSize: 55,
                largeTabletSize: 60,
              ),
            ),
          ),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(
                context,
                phoneSize: 10,
                mediumTabletSize: 11,
                largeTabletSize: 12,
              ),
              fontWeight: FontWeight.w700,
              color: Colors.yellow[700],
            ),
          ),
        ],
      ),
    );
  }
}
