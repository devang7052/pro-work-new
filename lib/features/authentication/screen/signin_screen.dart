// lib/features/authentication/screens/signin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/features/authentication/controller/signin_controller.dart';
import '../../../../bloc/authentication/auth_bloc.dart';
import '../../../../bloc/authentication/auth_event.dart';
import '../../../../bloc/authentication/auth_state.dart';
import '../../../../utils/routes/app_routes.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get arguments from route
    final Map<String, dynamic>? arguments = 
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final bool workerlogin = arguments?['workerlogin'] ?? false;
    
    // Debug print to check if workerlogin is received correctly
    print('🔍 SignInScreen: workerlogin = $workerlogin');
    print('🔍 SignInScreen: arguments = $arguments');
    
    return SignInView(workerlogin: workerlogin);
  }
}

class SignInView extends StatefulWidget {
  final bool workerlogin;
  
  const SignInView({super.key, this.workerlogin = false});

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final SignInController _controller = SignInController();
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final availableHeight = screenHeight - keyboardHeight;
    
    // Debug print to check workerlogin in SignInView
    print('🔍 SignInView: workerlogin = ${widget.workerlogin}');
    print('🔍 SignInView: Should show "Register as worker"? ${keyboardHeight == 0 && !widget.workerlogin}');
    
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OtpSent) {
            print('🔍 SignInScreen OtpSent: Navigating to OTP verification with workerlogin = ${widget.workerlogin}');
            Navigator.pushNamed(
              context,
              AppRoutes.otpVerification,
              arguments: {
                'phoneNumber': state.phoneNumber,
                'message': state.message,
                'workerlogin': widget.workerlogin,
              },
            );
          } else if (state is AuthError) {
            _controller.showSnackBar(context, state.message, isError: true);
          }
        },
        child: Column(
          children: [
            // Top Section - Image and Header
            Container(
              // duration: const Duration(milliseconds: 300),
              // curve: Curves.easeInOut,
              height: keyboardHeight > 0 
                  ? availableHeight * 0.45  // Reduce height when keyboard is open
                  : availableHeight * 0.45,  // Normal height when keyboard is closed
              width: double.infinity,
              child: Stack(
                children: [
                  // Background Image
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/home_painter.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  
            
                  
                  // ProWork Logo - Top Left
                  Positioned(
                    top: 30.h,
                    left: 10.w,
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: Color(0xFF008000),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'Pro',
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFD700),
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Work',
                          style: GoogleFonts.montserrat(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF008000),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Skip Button - Top Right
                  Positioned(
                    top: 30.h,
                    right: 10.w,
                    child: GestureDetector(
                      onTap: () async => await _controller.handleSkipNavigation(context),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          'Skip',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Bottom Section - Form
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(14.w, 15.h, 24.w, keyboardHeight > 0 ? keyboardHeight + 20.h : 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      'Enter Your Phone Number',
                      style: GoogleFonts.montserrat(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    
                    SizedBox(height: 8.h),
                    
                    // Subtitle
                    Text(
                      'You will receive OTP via SMS',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    
                    SizedBox(height: 5.h),
                    
             
                    
                    // Phone Input Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: _phoneFocusNode.hasFocus 
                            ? Colors.grey[400]! 
                            : Colors.grey[300]!,
                        width: 1.w,
                      ),
                    ),
                    child: TextField(
                      controller: _phoneController,
                      focusNode: _phoneFocusNode,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                   decoration: InputDecoration(
                      labelText: 'Phone Number',
                      labelStyle: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w100,
                      ),
                      floatingLabelStyle: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w500,
                      ),
                      floatingLabelBehavior: FloatingLabelBehavior.always, // This keeps label always at top
                      hintText: 'Enter Phone Number',
                      hintStyle: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w400,
                      ),
                      prefixText: '+91 ', // Changed from prefixIcon to prefixText
                      prefixStyle: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15.w,
                        vertical: 10.h,
                      ),
                    ),
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
),
                    
                    SizedBox(height: 32.h),
                    
                    // Send OTP Button
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        final bool isLoading = state is AuthLoading;
                        final bool isButtonEnabled = _phoneController.text.length == 10 && !isLoading;

                        return Container(
                          width: double.infinity,
                          height: 45.h,
                          decoration: BoxDecoration(
                            color: isButtonEnabled ? Colors.black87 : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: isButtonEnabled ? _sendOtp : null,
                              borderRadius: BorderRadius.circular(12.r),
                              child: Center(
                                child: isLoading
                                    ? SizedBox(
                                        width: 20.w,
                                        height: 20.h,
                                        child: const CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Send OTP',
                                        style: GoogleFonts.inter(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isButtonEnabled ? Colors.white : Colors.grey[600],
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    
                    SizedBox(height: 20.h),
                    
                    // Terms and Privacy Policy
                    Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          text: 'By signing in, you agree to our ',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                          children: [
                            TextSpan(
                              text: 'Terms & Conditions',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.blue[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: ' and ',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.blue[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    // Login or Signup with horizontal lines
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1.h,
                            color: Colors.grey[300],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            'Log in or Sign up', // The text to be centered between lines
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1.h,
                            color: Colors.grey[300],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Register as worker (conditional on keyboardHeight and workerlogin)  
            if (keyboardHeight == 0 && !widget.workerlogin) // Only show when keyboard is not open and not in worker login mode
              Padding(
                padding: EdgeInsets.only(bottom: 16.h), // Add bottom padding
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.workerInformation);
                    },
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: 'Looking for work? ',
                        style: GoogleFonts.openSans(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                        children: [
                          TextSpan(
                            text: 'Register as a worker',
                            style: GoogleFonts.montserrat(
                              fontSize: 14.sp,
                              color: Colors.black87,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _sendOtp() {
    final phoneNumber = int.tryParse(_phoneController.text);
    if (phoneNumber != null) {
      context.read<AuthBloc>().add(SignInEvent(phoneNumber: phoneNumber));
    }
  }
}