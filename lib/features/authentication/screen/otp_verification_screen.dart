// lib/features/authentication/screens/otp_verification_screen.dart
import 'dart:async';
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
import '../../../../utils/checksharedprefrence.dart';

class OtpVerificationScreen extends StatelessWidget {
  final Map<String, dynamic> arguments;

  const OtpVerificationScreen({
    super.key,
    required this.arguments,
  });

  @override
  Widget build(BuildContext context) {
    return OtpVerificationView(arguments: arguments);
  }
}

class OtpVerificationView extends StatefulWidget {
  final Map<String, dynamic> arguments;

  const OtpVerificationView({
    super.key,
    required this.arguments,
  });

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  late final SignInController _signInController;
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  
  Timer? _timer;
  Duration _remainingTime = const Duration(minutes: 1);
  Duration _totalRemainingTime = const Duration(minutes: 5);
  bool _isExpired = false;
  bool _canResend = false;
  bool _isVerifying = false; // Flag to prevent double verification
  
  int get phoneNumber => widget.arguments['phoneNumber'] as int;
  String get message => widget.arguments['message'] as String;
  bool get workerlogin => widget.arguments['workerlogin'] as bool? ?? false;

  @override
  void initState() {
    super.initState();
    _signInController = context.read<AuthBloc>().signInController;
    
    // Debug print to check workerlogin parameter
    print('🔍 OtpVerificationScreen: workerlogin = $workerlogin');
    print('🔍 OtpVerificationScreen: arguments = ${widget.arguments}');
    
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      // Get actual remaining times from controller
      final Duration? actualTotalTime = _signInController.getRemainingOtpTime();
      final Duration? actualResendTime = _signInController.getRemainingResendTime();
      
      // Check if OTP is completely expired (5 minutes)
      if (actualTotalTime == null || actualTotalTime.inSeconds <= 0) {
        setState(() {
          _totalRemainingTime = Duration.zero;
          _remainingTime = Duration.zero;
          _isExpired = true;
          _canResend = true;
        });
        _timer?.cancel();
        
        _clearOtpFields();
        
        _signInController.showSnackBar(
          context,
          'OTP has expired. Please request a new one.',
          isError: true,
        );
      } else {
        // Update total remaining time
        setState(() {
          _totalRemainingTime = actualTotalTime;
          _isExpired = false;
        });
        
        // Check resend availability (1 minute)
        if (actualResendTime == null || actualResendTime.inSeconds <= 0) {
          setState(() {
            _remainingTime = Duration.zero;
            _canResend = true;
          });
        } else {
          setState(() {
            _remainingTime = actualResendTime;
            _canResend = false;
          });
        }
      }
    });
  }

  String _formatTime(Duration duration) {
    int minutes = duration.inMinutes;
    int seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light beige background
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthenticationSuccess) {
            _isVerifying = false;
            
            // IMPORTANT: Cancel timer immediately on success to prevent expired OTP message
            _timer?.cancel();
            
            // Check if this is worker login flow
            print('🔍 OtpVerificationScreen AuthSuccess: workerlogin = $workerlogin');
            if (workerlogin) {
              print('🔍 OtpVerificationScreen: Executing worker login flow');
              // Worker login flow - check for worker status
              CheckSharedPreference.getIsWorker().then((isWorker) {
                print('🔍 OtpVerificationScreen: Retrieved isWorker = $isWorker');
                if (isWorker == true) {
                  // User is a worker, navigate to worker home
                  print('🔍 OtpVerificationScreen: Navigating to worker home');
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.workerHome,
                    (route) => false,
                  );
                } else {
                  // User is not a worker, navigate to worker registration
                  print('🔍 OtpVerificationScreen: Navigating to worker registration');
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.workerRegistration,
                    (route) => false,
                  );
                }
              });
            } else {
              print('🔍 OtpVerificationScreen: Executing regular user login flow');
              // Regular user login flow - check if address is already saved, then navigate accordingly
              CheckSharedPreference.isAddressSaved().then((isSaved) {
                if (isSaved) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.home,
                    (route) => false,
                  );
                } else {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.locationSelection,
                    (route) => false,
                  );
                }
              });
            }
            
          } else if (state is AuthError) {
            _isVerifying = false;
            _signInController.showSnackBar(context, state.message, isError: true);
            _clearOtpFields();
          } else if (state is OtpSent) {
            _signInController.showSnackBar(context, 'OTP resent successfully!', isError: false);
          }
        },
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                
                // Back Button
                GestureDetector(
                  onTap: () {
                    // Navigate back to sign-in screen and clear navigation stack
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.signIn,
                      (route) => false,
                    );
                  },
                  child: Container(
                    width: 20.w,
                    height: 40.h,
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 24.sp,
                      color: Colors.black87,
                    ),
                  ),
                ),
                
                SizedBox(height: 40.h),
                
                // Title
                Text(
                  'Enter the 6-digit code',
                  style: GoogleFonts.poppins(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                // Subtitle
                RichText(
                  text: TextSpan(
                    text: '6 digit OTP has been sent to ',
                    style: GoogleFonts.roboto(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: '+91-${_signInController.formatPhoneNumberFromInt(phoneNumber)}',
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                // OTP validity info
                if (!_isExpired)
                  Text(
                    'OTP expires in ${_formatTime(_totalRemainingTime)}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                
                SizedBox(height: 30.h),
                
                // OTP Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    return Container(
                      width: 50.w,
                      height: 50.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: _focusNodes[index].hasFocus 
                              ? Colors.green 
                              : _otpControllers[index].text.isNotEmpty
                                  ? Colors.green.shade300
                                  : Colors.grey[300]!,
                          width: 1.5.w,
                        ),
                      ),
                      child: RawKeyboardListener(
                        focusNode: FocusNode(),
                        onKey: (RawKeyEvent event) {
                          if (event is RawKeyDownEvent && event.logicalKey == LogicalKeyboardKey.backspace) {
                            // Handle backspace key press
                            if (_otpControllers[index].text.isEmpty && index > 0) {
                              // If current field is empty and not the first field, move to previous field
                              _focusNodes[index - 1].requestFocus();
                              _otpControllers[index - 1].clear();
                            }
                          }
                        },
                        child: TextField(
                          controller: _otpControllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            counterText: '',
                          ),
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            // Move to next field if not the last one
                            if (index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else {
                              // If it's the last field, remove focus
                              _focusNodes[index].unfocus();
                            }
                          }
                          
                          // Auto-verify when all fields are filled (only if not expired and not already verifying)
                          if (_getOtpString().length == 6 && !_isExpired && !_isVerifying) {
                            // Small delay to ensure UI updates before verification
                            Future.delayed(const Duration(milliseconds: 300), () {
                              if (!_isVerifying && !_isExpired) {
                                _verifyOtp();
                              }
                            });
                          }
                          
                          setState(() {});
                        },
                        onTap: () {
                          // Position cursor at the end if field has text
                          if (_otpControllers[index].text.isNotEmpty) {
                            _otpControllers[index].selection = TextSelection.fromPosition(
                              TextPosition(offset: _otpControllers[index].text.length),
                            );
                          }
                        },
                        ),
                      ),
                    );
                  }),
                ),
                
                SizedBox(height: 20.h),
                
                // Didn't receive OTP section
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final bool isLoading = state is AuthLoading;
                    
                    return Row(
                      children: [
                        Text(
                          'Didn\'t receive the OTP?  ',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (!_canResend)
                          Text(
                            'Retry in ${_formatTime(_remainingTime)}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: (_canResend && !isLoading && !_isExpired) ? _resendOtp : null,
                            child: Text(
                              'Resend OTP',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: (_canResend && !isLoading && !_isExpired) 
                                    ? const Color(0xFF4CAF50) 
                                    : Colors.grey[400],
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                
                SizedBox(height: 25.h),
                
                // Continue Button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final bool isLoading = state is AuthLoading;
                    final bool isButtonEnabled = _getOtpString().length == 6 && !isLoading && !_isExpired && !_isVerifying;

                    return Container(
                      width: double.infinity,
                      height: 56.h,
                      decoration: BoxDecoration(
                        color:  const Color(0xFF33816C),
                        borderRadius: BorderRadius.circular(28.r),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: isButtonEnabled ? _verifyOtp : null,
                          borderRadius: BorderRadius.circular(28.r),
                          child: Center(
                            child: isLoading
                                ? SizedBox(
                                    width: 24.w,
                                    height: 24.h,
                                    child: const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Text(
                                    'Continue',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w600,
                                      color: isButtonEnabled ? Colors.white : Colors.grey[400],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getOtpString() {
    return _otpControllers.map((controller) => controller.text).join();
  }

  void _clearOtpFields() {
    _isVerifying = false; // Reset verification flag
    for (var controller in _otpControllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();
  }

  void _verifyOtp() {
    if (_isVerifying) return; // Prevent double verification
    
    final otp = _getOtpString();
    if (_signInController.isValidOtp(otp)) {
      _isVerifying = true;
      
      // Stop the timer immediately when starting verification to prevent race conditions
      _timer?.cancel();
      
      context.read<AuthBloc>().add(VerifyOtpEvent(otp: otp));
    }
  }

  void _resendOtp() {
    if (!_signInController.canResendOtp()) {
      _signInController.showSnackBar(
        context,
        'Please wait for 1 minute before requesting a new OTP.',
        isError: true,
      );
      return;
    }
    
    if (_signInController.isOtpExpired()) {
      _signInController.showSnackBar(
        context,
        'Previous OTP has expired. Requesting a new one.',
        isError: false,
      );
    }
    
    context.read<AuthBloc>().add(const ResendOtpEvent());
    _clearOtpFields();
    
    // Reset the timers for the new OTP
    setState(() {
      _remainingTime = const Duration(minutes: 1); // 1 minute until next resend
      _totalRemainingTime = const Duration(minutes: 5); // 5 minutes until expiry
      _isExpired = false;
      _canResend = false;
    });
    _startTimer();
  }
}