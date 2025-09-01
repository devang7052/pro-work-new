import 'package:geolocator/geolocator.dart';
import 'package:dartz/dartz.dart';
import '../../../models/authentication/error_model.dart';
import '../../../models/location_model/location_model.dart';
import '../../../services/location/location_service.dart';
import '../../../repository/user_address/user_address_repository_mock.dart';
import '../../../utils/checksharedprefrence.dart';

class LocationController {
  // Private states
  bool _isLoading = true;
  bool _isLocationFound = false;
  String _locationText = 'Finding your location...';
  String _locationSubtext = 'Please wait a moment while we locate you.';
  LocationModel? _currentLocation;
  String? _errorMessage;
  Map<String, String> _addressDetails = {};

  UserAddressRepositoryMock? _userAddressRepository;

  // Constructor
  LocationController();

  // Getters
  bool get isLoading => _isLoading;
  bool get isLocationFound => _isLocationFound;
  String get locationText => _locationText;
  String get locationSubtext => _locationSubtext;
  LocationModel? get currentLocation => _currentLocation;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  String get address => _addressDetails['address'] ?? '';
  String get landmark => _addressDetails['landmark'] ?? '';
  String get pincode => _addressDetails['pincode'] ?? '';

  /// Initialize location fetching
  Future<void> initializeLocation() async {
    try {
      _setLoading(true);
      _clearError();
      _setLocationTexts('Finding your location...', 'Please wait a moment while we locate you.');

      // Get current location using service
      Position? position = await LocationService.getCurrentLocation();
      
      if (position == null) {
        _setError('Failed to get current location. Please check your location settings.');
        return;
      }

      // Create location model
      _currentLocation = LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        address: await _getAddressFromCoordinates(position.latitude, position.longitude),
        isManualSelection: false,
        lastUpdated: DateTime.now(),
      );

      // Update UI to show found location
      _setLocationFound(true);
      _setLocationTexts('Pocket !', _formatLocationAddress(_currentLocation!));
      
    } catch (e) {
      _setError('Error getting location: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Get address from coordinates
  Future<String> _getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      // Call location service to get address details
      _addressDetails = await LocationService.getAddressFromCoordinates(latitude, longitude);
      
      // Format the address for display
      String formattedAddress = '';
      if (_addressDetails['pincode']?.isNotEmpty == true) {
        formattedAddress += '${_addressDetails['pincode']!}, ';
      }
      if (_addressDetails['address']?.isNotEmpty == true) {
        formattedAddress += '${_addressDetails['address']!}, ';
      }
      if (_addressDetails['landmark']?.isNotEmpty == true) {
        formattedAddress += _addressDetails['landmark']!;
      }
      
      // Remove trailing comma and space if any
      if (formattedAddress.endsWith(', ')) {
        formattedAddress = formattedAddress.substring(0, formattedAddress.length - 2);
      }
      
      return formattedAddress.isNotEmpty ? formattedAddress : '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
    } catch (e) {
      return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
    }
  }

  /// Format location address for display
  String _formatLocationAddress(LocationModel location) {
    if (location.address != null && location.address!.isNotEmpty) {
      return location.address!;
    }
    
    // Fallback to coordinates
    return '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
  }

  /// Retry location fetching
  Future<void> retryLocation() async {
    await initializeLocation();
  }

  /// Confirm location selection
  Future<bool> confirmLocation() async {
    if (_currentLocation != null) {
      try {
        // Save location using service
        bool saved = await LocationService.saveLocation(_currentLocation!);
        return saved;
      } catch (e) {
        _setError('Failed to save location: ${e.toString()}');
        return false;
      }
    }
    return false;
  }

  /// Save user address to backend and shared preferences
  Future<Either<ErrorResponseModel, bool>> saveUserAddress({ 
    required String address, 
    required String landmark, 
    required String pincodeStr,
    required String userObjectID, 
  }) async {
    _userAddressRepository = UserAddressRepositoryMock();
    
    // Convert pincode to int, fallback to 0 if invalid
    int pincode = 0;
    try {
      pincode = int.parse(pincodeStr);
    } catch (e) {
      return Left(const ErrorResponseModel( 
        success: false, 
        message: 'Invalid pincode format', 
        error: ErrorDetails(code: 'INVALID_PINCODE', details: 'Pincode is not a valid number'), 
      ));
    }

    final result = await _userAddressRepository!.createUserAddressByParams(
      address: address,
      landmark: landmark,
      pinCode: pincode,
      userObjectID: userObjectID,
      isAddress: true,
    );

    return await result.fold(
      (error) async => Left(error),
      (success) async {
        bool stored = await CheckSharedPreference.storeUserAddress(
          address: address,
          pincode: pincodeStr,
          landmark: landmark,
        );
        return Right(stored);
      },
    );
  }

  /// Update location with manual selection
  Future<void> updateManualLocation(double latitude, double longitude) async {
    try {
      _setLoading(true);
      _clearError();

      // Get address from coordinates
      String address = await _getAddressFromCoordinates(latitude, longitude);
      
      _currentLocation = LocationModel(
        latitude: latitude,
        longitude: longitude,
        address: address,
        isManualSelection: true,
        lastUpdated: DateTime.now(),
      );
      
      _setLocationFound(true);
      _setLocationTexts('Selected Location', _formatLocationAddress(_currentLocation!));
    } catch (e) {
      _setError('Failed to get address for selected location: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setLocationFound(bool found) {
    _isLocationFound = found;
  }

  void _setLocationTexts(String text, String subtext) {
    _locationText = text;
    _locationSubtext = subtext;
  }

  void _setError(String error) {
    _errorMessage = error;
    _isLocationFound = false;
    _setLocationTexts('Location Error', error);
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Reset controller state
  void reset() {
    _isLoading = true;
    _isLocationFound = false;
    _locationText = 'Finding your location...';
    _locationSubtext = 'Please wait a moment while we locate you.';
    _currentLocation = null;
    _errorMessage = null;
    _addressDetails = {};
    _userAddressRepository = null;
  }
} 