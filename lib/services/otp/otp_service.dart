// lib/services/otp/otp_service.dart

abstract class OtpService {
  /// Send OTP via SMS service
  /// This should contain only the actual API call to SMS service
  Future<bool> sendOtp({required int phoneNumber, required String otp});
}

class OtpServiceImpl implements OtpService {
  // Network delay simulation for mock
  final Duration _networkDelay;

  OtpServiceImpl({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<bool> sendOtp({required int phoneNumber, required String otp}) async {
    try {
      // Simulate network delay
      await Future.delayed(_networkDelay);
      
      // MOCK: In production, replace this with actual SMS service call
      // Examples: Twilio, AWS SNS, Firebase Auth, MSG91, TextLocal, etc.
      /*
      * Production implementation would look like:
      * 
      * final response = await smsService.sendSms(
      *   phoneNumber: '+91$phoneNumber',
      *   message: 'Your ProWork verification code is: $otp. Valid for 5 minutes.',
      * );
      * return response.success;
      */
      
      // For now, just return true to simulate successful SMS sending
      print('📱 SMS SERVICE: Sending OTP $otp to +91$phoneNumber');
      return true;
    } catch (e) {
      print('❌ Error in SMS service: $e');
      return false;
    }
  }
}

// Mock implementation for testing
class OtpServiceMock implements OtpService {
  final Duration _networkDelay;
  final bool _shouldSucceed;

  OtpServiceMock({
    Duration? networkDelay,
    bool shouldSucceed = true,
  }) : _networkDelay = networkDelay ?? const Duration(milliseconds: 800),
       _shouldSucceed = shouldSucceed;

  @override
  Future<bool> sendOtp({required int phoneNumber, required String otp}) async {
    await Future.delayed(_networkDelay);
    
    print('📱 MOCK SMS SERVICE: OTP $otp would be sent to +91$phoneNumber');
    return _shouldSucceed;
  }
}