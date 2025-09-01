// lib/features/profile/controller/profile_controller.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../bloc/authentication/auth_bloc.dart';
import '../../../bloc/authentication/auth_event.dart';
import '../../../models/user_personal/user_personal_response_model.dart';
import '../../../models/user_personal/user_personal_request_model.dart';
import '../../../repository/user_personal/user_personal_repository.dart';
import '../../../utils/checksharedprefrence.dart';
import '../../../utils/app_config.dart';
import '../../../utils/routes/app_routes.dart';
import '../../profile_edit/screens/profile_edit_screen.dart';
import '../../previous_bookings/screens/previous_bookings_screen.dart';
import '../../offers_and_referrals/screens/offers_and_referrals_screen.dart';

class ProfileState {
  final UserPersonalData? userData;
  final bool isLoading;
  final bool isLoadingUserData;

  ProfileState({
    this.userData,
    required this.isLoading,
    required this.isLoadingUserData,
  });

  factory ProfileState.initial() {
    return ProfileState(
      userData: null,
      isLoading: false,
      isLoadingUserData: true,
    );
  }

  ProfileState copyWith({
    UserPersonalData? userData,
    bool? isLoading,
    bool? isLoadingUserData,
  }) {
    return ProfileState(
      userData: userData,
      isLoading: isLoading ?? this.isLoading,
      isLoadingUserData: isLoadingUserData ?? this.isLoadingUserData,
    );
  }
}

class ProfileController {
  final StreamController<ProfileState> _stateController = StreamController<ProfileState>.broadcast();
  late ProfileState _currentState;
  late UserPersonalRepository _userPersonalRepository;
  
  Stream<ProfileState> get profileStateStream => _stateController.stream;
  ProfileState get currentState => _currentState;

  ProfileController() {
    _currentState = ProfileState.initial();
    _userPersonalRepository = AppConfig.createUserPersonalRepository();
    _stateController.add(_currentState);
    _initializeProfileData();
  }

  void dispose() {
    _stateController.close();
  }

  void _updateState(ProfileState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  // Public method to refresh user data
  Future<void> refreshUserData() async {
    await _loadUserPersonalData(forceRefresh: true);
  }

  // Initialize profile data - check cache first
  Future<void> _initializeProfileData() async {
    try {
      // Check if profile data has been loaded before
      final isProfileLoaded = await CheckSharedPreference.isProfileDataLoaded();
      
      if (isProfileLoaded) {
        // Load from cache
        await _loadFromCache();
      } else {
        // Load from API for the first time
        await _loadUserPersonalData(forceRefresh: false);
      }
    } catch (e) {
      print('Error initializing profile data: $e');
      // Fallback to loading from API
      await _loadUserPersonalData(forceRefresh: false);
    }
  }

  // Load profile data from cache
  Future<void> _loadFromCache() async {
    try {
      final cachedData = await CheckSharedPreference.getCachedProfileData();
      final userData = _createUserDataFromCache(cachedData);
      
      _updateState(_currentState.copyWith(
        isLoadingUserData: false,
        userData: userData,
      ));
      
      print('Profile data loaded from cache');
    } catch (e) {
      print('Error loading from cache: $e');
      // Fallback to API load
      await _loadUserPersonalData(forceRefresh: false);
    }
  }

  // Create UserPersonalData from cached data
  UserPersonalData? _createUserDataFromCache(Map<String, dynamic> cachedData) {
    try {
      final name = cachedData['name'] as String?;
      final email = cachedData['email'] as String?;
      final isPersonal = cachedData['isPersonal'] as bool?;
      final userObjectId = cachedData['userObjectId'] as String?;
      final profileId = cachedData['profileId'] as String?;

      // If we have essential data or if profile was marked as loaded (even with null data)
      if (cachedData['isProfileDataLoaded'] == true) {
        return UserPersonalData(
          id: profileId ?? '',
          name: name ?? '',
          email: email ?? '',
          isPersonal: isPersonal ?? false,
          userObjectId: userObjectId ?? '',
        );
      }
      
      return null;
    } catch (e) {
      print('Error creating user data from cache: $e');
      return null;
    }
  }

  Future<void> _loadUserPersonalData({bool forceRefresh = false}) async {
    _updateState(_currentState.copyWith(isLoadingUserData: true));
    
    try {
      final userId = await CheckSharedPreference.getUserId();
      if (userId == null || userId.isEmpty) {
        print('No user ID found in shared preferences');
        
        // Even with no user ID, mark as loaded to prevent future API calls
        await _saveProfileDataToCache(null);
        
        _updateState(_currentState.copyWith(
          isLoadingUserData: false,
          userData: null,
        ));
        return;
      }

      final request = UserPersonalRequestModel(userId: userId);
      final result = await _userPersonalRepository.getUserPersonalData(request: request);
      
      result.fold(
        (error) {
          print('Error loading user personal data: ${error.message}');
          
          // Save null data to cache to mark as loaded
          _saveProfileDataToCache(null);
          
          _updateState(_currentState.copyWith(
            isLoadingUserData: false,
            userData: null,
          ));
        },
        (response) {
          print('User personal data loaded successfully');
          
          // Save data to cache
          _saveProfileDataToCache(response.data);
          
          _updateState(_currentState.copyWith(
            isLoadingUserData: false,
            userData: response.data,
          ));
        },
      );
    } catch (e) {
      print('Exception loading user personal data: $e');
      
      // Save null data to cache to mark as loaded
      await _saveProfileDataToCache(null);
      
      _updateState(_currentState.copyWith(
        isLoadingUserData: false,
        userData: null,
      ));
    }
  }

  // Save profile data to cache
  Future<void> _saveProfileDataToCache(UserPersonalData? userData) async {
    try {
      await CheckSharedPreference.storeProfileData(
        name: userData?.name,
        email: userData?.email,
        isPersonal: userData?.isPersonal,
        userObjectId: userData?.userObjectId,
        profileId: userData?.id,
      );
      print('Profile data saved to cache');
    } catch (e) {
      print('Error saving profile data to cache: $e');
    }
  }

  void navigateToEditProfile(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileEditScreen(userData: _currentState.userData),
      ),
    );
    // Refresh data when returning from edit screen (force refresh to get updated data)
    await refreshUserData();
  }

  void navigateToAddProfile(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileEditScreen(userData: null),
      ),
    );
    // Refresh data when returning from add screen
    await refreshUserData();
  }

  void navigateToPreviousBookings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PreviousBookingsScreen(),
      ),
    );
  }

  void navigateToOffersAndReferrals(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const OffersAndReferralsScreen(),
      ),
    );
  }

  void navigateToSettings(BuildContext context) {
    // TODO: Implement settings navigation
    print('Navigate to Settings');
    _showComingSoonScreen(context, 'Settings');
  }

  Future<void> handleLogout(BuildContext context) async {
    // Show confirmation dialog first
    final shouldLogout = await _showLogoutConfirmationDialog(context);
    
    if (!shouldLogout) return;
    
    // Show loading state during logout
    _updateState(_currentState.copyWith(isLoading: true));
    
    try {
      // Trigger logout event and wait for it to complete
      context.read<AuthBloc>().add(const LogOutEvent());
      
      // Small delay to ensure logout process completes
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Navigate to sign-in screen and clear all previous routes
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.signIn,
        (route) => false,
      );
    } catch (e) {
      // Handle any logout errors
      print('Error during logout: $e');
      // Still navigate to sign-in even if there's an error
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.signIn,
        (route) => false,
      );
    } finally {
      // Reset loading state
      _updateState(_currentState.copyWith(isLoading: false));
    }
  }

  Future<bool> _showLogoutConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF33816C), // Teal background
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h), // Increased padding
          content: SizedBox(
            width: 280.w, // Example width, adjust as needed
            child: Text(
              'Are you sure you want to log out?',
              style: GoogleFonts.inter(
                fontSize: 18.sp, // Increased font size
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          actionsPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h), // Increased padding
          actions: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF7DE1A), // Yellow background
                      foregroundColor: const Color(0xFF33816C), // Darker yellow/orange text
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14.h), // Increased padding
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp, // Increased font size
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 15.w), // Increased spacing
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      side: const BorderSide(color: Color(0xFFF7DE1A), width: 1), // Light green border
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14.h), // Increased padding
                    ),
                    child: Text(
                      'Log Out',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp, // Increased font size
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFEEEEEE),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ) ?? false;
  }

  void _showComingSoonScreen(BuildContext context, String screenName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(screenName),
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.construction,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  screenName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Coming Soon...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
} 