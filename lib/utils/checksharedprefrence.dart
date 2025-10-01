import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/location_model/location_model.dart';

class CheckSharedPreference {
  static Future<bool?> getInitialScreen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isSignedIn = prefs.getBool('isSignedIn');
    return isSignedIn;
  }

  // Set sign-in status
  static Future<void> setIsSignedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', value);
  }

  // Get sign-in status
  static Future<bool?> getIsSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isSignedIn');
  }

  // Store OTP data
  static Future<void> storeOtpData({
    required String otp,
    required int phoneNumber,
    required int timestamp,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('stored_otp', otp);
    await prefs.setInt('otp_phone_number', phoneNumber);
    await prefs.setInt('otp_timestamp', timestamp);
  }

  // Load OTP data
  static Future<Map<String, dynamic>> loadOtpData() async {
    final prefs = await SharedPreferences.getInstance();
    final storedOtp = prefs.getString('stored_otp');
    final otpPhoneNumber = prefs.getInt('otp_phone_number');
    final otpTimestamp = prefs.getInt('otp_timestamp');
    return {
      'stored_otp': storedOtp,
      'otp_phone_number': otpPhoneNumber,
      'otp_timestamp': otpTimestamp,
    };
  }

  // Clear OTP data
  static Future<void> clearOtpData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('stored_otp');
    await prefs.remove('otp_phone_number');
    await prefs.remove('otp_timestamp');
  }

  // Store user data
  static Future<void> storeUserData({
    required String userId,
    required int phoneNumber,
    required bool isWorker,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', userId);
    await prefs.setBool('is_worker', isWorker);
    await prefs.setInt('user_phone_number', phoneNumber);
    await prefs.setBool('isSignedIn', true);
  }

  // Get user ID
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id');
  }

  // Get is_worker status
  static Future<bool?> getIsWorker() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_worker');
  }

  // Store user address details
  static Future<bool> storeUserAddress({
    required String address,
    required String pincode,
    String? landmark,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_address', address);
      await prefs.setString('user_pincode', pincode);
      if (landmark != null && landmark.isNotEmpty) {
        await prefs.setString('user_landmark', landmark);
      }
      await prefs.setBool('address_saved', true);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get stored user address
  static Future<Map<String, String?>> getUserAddress() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return {
        'address': prefs.getString('user_address'),
        'pincode': prefs.getString('user_pincode'),
        'landmark': prefs.getString('user_landmark'),
      };
    } catch (e) {
      return {'address': null, 'pincode': null, 'landmark': null};
    }
  }

  // Check if address is saved
  static Future<bool> isAddressSaved() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool('address_saved') ?? false;
    } catch (e) {
      return false;
    }
  }

  // Clear stored address
  static Future<bool> clearUserAddress() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_address');
      await prefs.remove('user_pincode');
      await prefs.remove('user_landmark');
      await prefs.remove('address_saved');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Clear authentication data
  static Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();

    // Clear authentication tokens and user identifiers
    await prefs.remove('authToken');
    await prefs.remove('user_id');
    await prefs.remove('is_worker');
    await prefs.remove('user_phone_number');

    // Clear sign-in status - CRITICAL for logout to work properly
    await prefs.remove('isSignedIn');

    // Clear user address data
    await prefs.remove('user_address');
    await prefs.remove('user_pincode');
    await prefs.remove('user_landmark');
    await prefs.remove('address_saved');

    // Clear user location data
    await prefs.remove('user_location');

    // Clear profile data cache
    await prefs.remove('profile_name');
    await prefs.remove('profile_email');
    await prefs.remove('profile_is_personal');
    await prefs.remove('profile_user_object_id');
    await prefs.remove('profile_id');
    await prefs.remove('profile_data_loaded');

    // Clear any OTP data (though this should already be cleared)
    await prefs.remove('stored_otp');
    await prefs.remove('otp_phone_number');
    await prefs.remove('otp_timestamp');

    print(
      '✅ CheckSharedPreference: All user data cleared from SharedPreferences',
    );
  }

  // Save user location
  static Future<bool> saveUserLocation(LocationModel location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationJson = json.encode(location.toJson());
      return await prefs.setString('user_location', locationJson);
    } catch (e) {
      return false;
    }
  }

  // Get saved user location
  static Future<LocationModel?> getSavedUserLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationJson = prefs.getString('user_location');

      if (locationJson != null) {
        final locationMap = json.decode(locationJson) as Map<String, dynamic>;
        return LocationModel.fromJson(locationMap);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Clear saved user location
  static Future<bool> clearUserLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove('user_location');
    } catch (e) {
      return false;
    }
  }

  // Store profile data
  static Future<bool> storeProfileData({
    String? name,
    String? email,
    bool? isPersonal,
    String? userObjectId,
    String? profileId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Store individual fields - handle null values
      if (name != null) {
        await prefs.setString('profile_name', name);
      } else {
        await prefs.remove('profile_name');
      }

      if (email != null) {
        await prefs.setString('profile_email', email);
      } else {
        await prefs.remove('profile_email');
      }

      if (isPersonal != null) {
        await prefs.setBool('profile_is_personal', isPersonal);
      } else {
        await prefs.remove('profile_is_personal');
      }

      if (userObjectId != null) {
        await prefs.setString('profile_user_object_id', userObjectId);
      } else {
        await prefs.remove('profile_user_object_id');
      }

      if (profileId != null) {
        await prefs.setString('profile_id', profileId);
      } else {
        await prefs.remove('profile_id');
      }

      // Mark profile as loaded (even if data is null)
      await prefs.setBool('profile_data_loaded', true);

      return true;
    } catch (e) {
      print('Error storing profile data: $e');
      return false;
    }
  }

  // Get cached profile data
  static Future<Map<String, dynamic>> getCachedProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'name': prefs.getString('profile_name'),
        'email': prefs.getString('profile_email'),
        'isPersonal': prefs.getBool('profile_is_personal'),
        'userObjectId': prefs.getString('profile_user_object_id'),
        'profileId': prefs.getString('profile_id'),
        'isProfileDataLoaded': prefs.getBool('profile_data_loaded') ?? false,
      };
    } catch (e) {
      print('Error getting cached profile data: $e');
      return {
        'name': null,
        'email': null,
        'isPersonal': null,
        'userObjectId': null,
        'profileId': null,
        'isProfileDataLoaded': false,
      };
    }
  }

  // Check if profile data has been loaded once
  static Future<bool> isProfileDataLoaded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('profile_data_loaded') ?? false;
    } catch (e) {
      return false;
    }
  }

  // Clear profile data cache
  static Future<bool> clearProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('profile_name');
      await prefs.remove('profile_email');
      await prefs.remove('profile_is_personal');
      await prefs.remove('profile_user_object_id');
      await prefs.remove('profile_id');
      await prefs.remove('profile_data_loaded');
      return true;
    } catch (e) {
      print('Error clearing profile data: $e');
      return false;
    }
  }

  // Store worker data (shop name, worker ID, and shop category) for specific user
  static Future<bool> storeWorkerData({
    required String userId,
    required String shopName,
    required String workerId,
    String? shopCategory,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('worker_shop_name_$userId', shopName);
      await prefs.setString('worker_id_$userId', workerId);
      if (shopCategory != null) {
        await prefs.setString('worker_shop_category_$userId', shopCategory);
      }
      await prefs.setBool('worker_data_loaded_$userId', true);
      return true;
    } catch (e) {
      print('Error storing worker data: $e');
      return false;
    }
  }

  // Get stored worker data for specific user
  static Future<Map<String, String?>> getWorkerData(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'shopName': prefs.getString('worker_shop_name_$userId'),
        'workerId': prefs.getString('worker_id_$userId'),
        'shopCategory': prefs.getString('worker_shop_category_$userId'),
      };
    } catch (e) {
      print('Error getting worker data: $e');
      return {'shopName': null, 'workerId': null, 'shopCategory': null};
    }
  }

  // Check if worker data is stored for specific user
  static Future<bool> isWorkerDataLoaded(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('worker_data_loaded_$userId') ?? false;
    } catch (e) {
      return false;
    }
  }

  // Clear worker data for specific user
  static Future<bool> clearWorkerData(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('worker_shop_name_$userId');
      await prefs.remove('worker_id_$userId');
      await prefs.remove('worker_shop_category_$userId');
      await prefs.remove('worker_data_loaded_$userId');
      return true;
    } catch (e) {
      print('Error clearing worker data: $e');
      return false;
    }
  }

  // Set current app mode (worker/user) for temporary switching
  static Future<void> setCurrentMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_mode', mode);
  }

  // Get current app mode (worker/user) - defaults to 'user'
  static Future<String> getCurrentMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_mode') ?? 'user';
  }

  // Clear current mode (resets to user mode)
  static Future<void> clearCurrentMode() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_mode');
  }
}
