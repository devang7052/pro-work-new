import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../models/location_model/location_model.dart';
import '../../utils/checksharedprefrence.dart';

class LocationService {
  static const String _locationKey = 'user_location';
  
  // Configuration for geocoding services
  static const bool _useGoogleMaps = true; // Using Google Maps API (more accurate)
  static const String _googleMapsApiKey = 'AIzaSyB3a407Yf_sMmUSS8rsChzPLC0vBvhy92I'; // Your existing API key

  // Get current location with permission handling
  static Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      // Check and request permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      return position;
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  // Save location to local storage
  static Future<bool> saveLocation(LocationModel location) async {
    try {
      return await CheckSharedPreference.saveUserLocation(location);
    } catch (e) {
      print('Error saving location: $e');
      return false;
    }
  }

  // Get saved location from local storage
  static Future<LocationModel?> getSavedLocation() async {
    try {
      return await CheckSharedPreference.getSavedUserLocation();
    } catch (e) {
      print('Error getting saved location: $e');
      return null;
    }
  }

  // Clear saved location
  static Future<bool> clearLocation() async {
    try {
      return await CheckSharedPreference.clearUserLocation();
    } catch (e) {
      print('Error clearing location: $e');
      return false;
    }
  }

  // Check if user has granted location permissions
  static Future<bool> hasLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      return permission == LocationPermission.always || 
             permission == LocationPermission.whileInUse;
    } catch (e) {
      print('Error checking location permission: $e');
      return false;
    }
  }

  // Calculate distance between two points in meters
  static double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  // Format coordinates for display
  static String formatCoordinates(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }

  // Get address details from coordinates (reverse geocoding)
  static Future<Map<String, String>> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      if (_useGoogleMaps) {
        return await _getAddressFromGoogleMaps(latitude, longitude);
      } else {
        return await _getAddressFromOpenStreetMap(latitude, longitude);
      }
    } catch (e) {
      print('Error getting address from coordinates: $e');
      return {
        'address': 'Unknown Address',
        'landmark': '',
        'pincode': '',
      };
    }
  }

  // OpenStreetMap Nominatim (Free, no API key required)
  static Future<Map<String, String>> _getAddressFromOpenStreetMap(double latitude, double longitude) async {
    try {
      final String url = 'https://nominatim.openstreetmap.org/reverse?'
          'format=json&'
          'lat=$latitude&'
          'lon=$longitude&'
          'zoom=18&'
          'addressdetails=1';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'ProWorkApp/1.0', // Required by Nominatim
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] ?? {};
        
        // Extract address components
        String fullAddress = '';
        String landmark = '';
        String pincode = '';

        // Build full address
        List<String> addressParts = [];
        
        if (address['house_number'] != null) addressParts.add(address['house_number']);
        if (address['road'] != null) addressParts.add(address['road']);
        if (address['suburb'] != null) addressParts.add(address['suburb']);
        if (address['city'] != null) addressParts.add(address['city']);
        if (address['state'] != null) addressParts.add(address['state']);
        
        fullAddress = addressParts.join(', ');
        
        // Extract landmark (country or state)
        landmark = address['country'] ?? address['state'] ?? '';
        
        // Extract pincode
        pincode = address['postcode'] ?? '';

        return {
          'address': fullAddress.isNotEmpty ? fullAddress : data['display_name'] ?? 'Unknown Address',
          'landmark': landmark,
          'pincode': pincode,
        };
      } else {
        throw Exception('Failed to fetch address: ${response.statusCode}');
      }
    } catch (e) {
      print('OpenStreetMap geocoding error: $e');
      rethrow;
    }
  }

  // Google Maps Geocoding API (Requires API key, more accurate)
  static Future<Map<String, String>> _getAddressFromGoogleMaps(double latitude, double longitude) async {
    try {
      if (_googleMapsApiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
        throw Exception('Google Maps API key not configured');
      }

      final String url = 'https://maps.googleapis.com/maps/api/geocode/json?'
          'latlng=$latitude,$longitude&'
          'key=$_googleMapsApiKey';

      final response = await http.get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final components = result['address_components'] ?? [];
          
          String address = '';
          String landmark = '';
          String pincode = '';
          
          // Extract address components
          List<String> addressParts = [];
          
          for (var component in components) {
            List<String> types = List<String>.from(component['types']);
            
            if (types.contains('postal_code')) {
              pincode = component['long_name'];
            } else if (types.contains('locality') || types.contains('administrative_area_level_2')) {
              addressParts.add(component['long_name']);
            } else if (types.contains('administrative_area_level_1')) {
              addressParts.add(component['long_name']);
            } else if (types.contains('country')) {
              landmark = component['long_name'];
            } else if (types.contains('route') || types.contains('street_number')) {
              addressParts.insert(0, component['long_name']); // Add at beginning
            }
          }
          
          address = addressParts.join(', ');
          
          return {
            'address': address.isNotEmpty ? address : result['formatted_address'] ?? 'Unknown Address',
            'landmark': landmark,
            'pincode': pincode,
          };
        } else {
          throw Exception('No results found');
        }
      } else {
        throw Exception('Failed to fetch address: ${response.statusCode}');
      }
    } catch (e) {
      print('Google Maps geocoding error: $e');
      rethrow;
    }
  }
} 