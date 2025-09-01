import 'dart:async';
import 'package:flutter/material.dart';
import '../../../models/user_personal/user_personal_request_model.dart';
import '../../../models/user_personal/user_personal_response_model.dart';
import '../../../repository/user_personal/user_personal_repository.dart';
import '../../../utils/app_config.dart';
import '../../../utils/checksharedprefrence.dart';

class ProfileEditState {
  final String name;
  final String email;
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  ProfileEditState({
    required this.name,
    required this.email,
    required this.isLoading,
    this.errorMessage,
    required this.isSuccess,
  });

  factory ProfileEditState.initial({UserPersonalData? userData}) {
    return ProfileEditState(
      name: userData?.name ?? '',
      email: userData?.email ?? '',
      isLoading: false,
      isSuccess: false,
    );
  }

  ProfileEditState copyWith({
    String? name,
    String? email,
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return ProfileEditState(
      name: name ?? this.name,
      email: email ?? this.email,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class ProfileEditController {
  final StreamController<ProfileEditState> _stateController = StreamController<ProfileEditState>.broadcast();
  late ProfileEditState _currentState;
  late UserPersonalRepository _userPersonalRepository;
  
  Stream<ProfileEditState> get profileEditStateStream => _stateController.stream;
  ProfileEditState get currentState => _currentState;

  ProfileEditController({UserPersonalData? userData}) {
    _currentState = ProfileEditState.initial(userData: userData);
    _userPersonalRepository = AppConfig.createUserPersonalRepository();
    _stateController.add(_currentState);
  }

  void dispose() {
    _stateController.close();
  }

  void _updateState(ProfileEditState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  void updateName(String name) {
    _updateState(_currentState.copyWith(name: name));
  }

  void updateEmail(String email) {
    _updateState(_currentState.copyWith(email: email));
  }

  Future<void> saveChanges() async {
    _updateState(_currentState.copyWith(isLoading: true, errorMessage: null));
    
    try {
      final userId = await CheckSharedPreference.getUserId();
      if (userId == null || userId.isEmpty) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          errorMessage: 'User ID not found. Please login again.',
        ));
        return;
      }

      // Validate inputs
      if (_currentState.name.trim().isEmpty) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          errorMessage: 'Name is required',
        ));
        return;
      }

      if (_currentState.email.trim().isEmpty) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          errorMessage: 'Email is required',
        ));
        return;
      }

      // Basic email validation
      if (!_isValidEmail(_currentState.email)) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          errorMessage: 'Please enter a valid email address',
        ));
        return;
      }

      final request = UserPersonalRequestModel(userId: userId);

      final result = await _userPersonalRepository.updateUserPersonalDataByParams(
        userId: userId,
        name: _currentState.name.trim(),
        email: _currentState.email.trim(),
      );
      
      result.fold(
        (error) {
          _updateState(_currentState.copyWith(
            isLoading: false,
            errorMessage: error.message,
          ));
        },
        (response) async {
          // Update shared preferences with new data
          await _updateSharedPreferences(userId, _currentState.name.trim(), _currentState.email.trim());
          
          _updateState(_currentState.copyWith(
            isLoading: false,
            isSuccess: true,
          ));
        },
      );
    } catch (e) {
      _updateState(_currentState.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      ));
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Update shared preferences with new profile data
  Future<void> _updateSharedPreferences(String userId, String name, String email) async {
    try {
      // Get current cached data to preserve other fields
      final cachedData = await CheckSharedPreference.getCachedProfileData();
      
      // Update with new name and email
      await CheckSharedPreference.storeProfileData(
        name: name,
        email: email,
        isPersonal: cachedData['isPersonal'] as bool?,
        userObjectId: cachedData['userObjectId'] as String?,
        profileId: cachedData['profileId'] as String?,
      );
      
      print('Profile data updated in shared preferences');
    } catch (e) {
      print('Error updating shared preferences: $e');
      // Don't throw error as the API call was successful
    }
  }

  void clearError() {
    _updateState(_currentState.copyWith(errorMessage: null));
  }

  void resetSuccess() {
    _updateState(_currentState.copyWith(isSuccess: false));
  }
} 