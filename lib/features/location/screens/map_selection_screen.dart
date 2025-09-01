import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../utils/routes/app_routes.dart';
import '../controller/location_controller.dart';
import '../../../utils/checksharedprefrence.dart';

class MapSelectionScreen extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final VoidCallback? onLocationConfirmed; // Add callback parameter

  const MapSelectionScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.onLocationConfirmed, // Add callback parameter
  });

  @override
  State<MapSelectionScreen> createState() => _MapSelectionScreenState();
}

class _MapSelectionScreenState extends State<MapSelectionScreen> {
  late GoogleMapController _mapController;
  late LocationController _locationController;
  LatLng? _selectedLocation;
  Set<Marker> _markers = {};
  bool _isLoading = false;
  bool _isConfirming = false;
  
  // Search related variables
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<PlacePrediction> _searchPredictions = [];
  Timer? _debounceTimer;
  bool _showSearchResults = false;
  bool _isSearching = false;
  
  // Google Maps API Key (same as in location_service.dart)
  static const String _googleMapsApiKey = 'AIzaSyB3a407Yf_sMmUSS8rsChzPLC0vBvhy92I';

  @override
  void initState() {
    super.initState();
    _locationController = LocationController();
    
    // Set initial location - prioritize passed coordinates, then current location
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _selectedLocation = LatLng(widget.initialLatitude!, widget.initialLongitude!);
      _addMarker(_selectedLocation!);
    } else {
      // Try to get current location if no initial coordinates provided
      _initializeCurrentLocation();
    }
  }

  Future<void> _initializeCurrentLocation() async {
    try {
      await _locationController.initializeLocation();
      if (_locationController.currentLocation != null) {
        final currentLatLng = LatLng(
          _locationController.currentLocation!.latitude,
          _locationController.currentLocation!.longitude,
        );
        setState(() {
          _selectedLocation = currentLatLng;
        });
        _addMarker(currentLatLng);
        
        // Move camera to current location once map is ready
        if (_mapController != null) {
          _mapController.animateCamera(
            CameraUpdate.newLatLngZoom(currentLatLng, 16.0),
          );
        }
      }
    } catch (e) {
      print('Error getting current location: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _addMarker(LatLng position) {
    setState(() {
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: position,
          draggable: true,
          onDragEnd: (LatLng newPosition) {
            _selectedLocation = newPosition;
            _addMarker(newPosition);
          },
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
      _selectedLocation = position;
    });
  }

  void _onMapTap(LatLng position) {
    _addMarker(position);
    // Hide search results when map is tapped
    setState(() {
      _showSearchResults = false;
      _searchPredictions.clear();
    });
    _searchFocusNode.unfocus();
  }

  // Search functionality
  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    
    if (value.isEmpty) {
      setState(() {
        _searchPredictions.clear();
        _showSearchResults = false;
      });
      return;
    }
    
    setState(() {
      _isSearching = true;
    });
    
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchPlaces(value);
    });
  }

  Future<void> _searchPlaces(String query) async {
    try {
      final String url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json'
          '?input=$query'
          '&key=$_googleMapsApiKey'
          '&components=country:in'; // Restrict to India
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          setState(() {
            _searchPredictions = (data['predictions'] as List)
                .map((prediction) => PlacePrediction.fromJson(prediction))
                .toList();
            _showSearchResults = true;
            _isSearching = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
      print('Error searching places: $e');
    }
  }

  Future<void> _selectSearchResult(PlacePrediction prediction) async {
    // Hide keyboard and search results
    _searchFocusNode.unfocus();
    setState(() {
      _showSearchResults = false;
      _searchController.text = prediction.description;
    });
    
    // Get place details
    try {
      final String url = 'https://maps.googleapis.com/maps/api/place/details/json'
          '?place_id=${prediction.placeId}'
          '&fields=geometry'
          '&key=$_googleMapsApiKey';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'OK') {
          final location = data['result']['geometry']['location'];
          final lat = location['lat'];
          final lng = location['lng'];
          
          final newLocation = LatLng(lat, lng);
          
          // Animate camera to new location
          _mapController.animateCamera(
            CameraUpdate.newLatLngZoom(newLocation, 16.0),
          );
          
          // Add marker
          _addMarker(newLocation);
        }
      }
    } catch (e) {
      print('Error getting place details: $e');
    }
  }

  Future<void> _confirmLocation() async {
    if (_selectedLocation != null && !_isConfirming) {
      setState(() {
        _isLoading = true;
        _isConfirming = true;
      });

      try {
        // Update location controller with selected coordinates
        await _locationController.updateManualLocation(
          _selectedLocation!.latitude,
          _selectedLocation!.longitude,
        );

        // Save location to API and shared preferences (same as location_selection_screen.dart)
        await _saveLocationAndNavigateToHome();

      } catch (e) {
        // Handle error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get address for selected location'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
          _isConfirming = false;
        });
      }
    }
  }

  Future<void> _saveLocationAndNavigateToHome() async {
    try {
      // Get user ID from shared preferences
      String? userObjectID = await CheckSharedPreference.getUserId() ?? 'default_user_id';

      // Prepare address data
      String address = _locationController.address;
      String landmark = _locationController.landmark;
      String pincodeStr = _locationController.pincode;
      
      final result = await _locationController.saveUserAddress(
        address: address,
        landmark: landmark,
        pincodeStr: pincodeStr,
        userObjectID: userObjectID,
      );

      result.fold(
        // Left side - Error
        (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save address: ${error.message}'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _isLoading = false;
            _isConfirming = false;
          });
        },
        // Right side - Success
        (stored) async {
          if (stored) {
            // Use callback if provided, otherwise navigate to home
            if (widget.onLocationConfirmed != null) {
              widget.onLocationConfirmed!();
            } else {
              // Default behavior - navigate to home screen
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              );
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to store address locally'),
                backgroundColor: Colors.orange,
              ),
            );
            setState(() {
              _isLoading = false;
              _isConfirming = false;
            });
          }
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
        _isConfirming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              
              // If we have a selected location, move camera to it
              if (_selectedLocation != null) {
                Future.delayed(const Duration(milliseconds: 100), () {
                  _mapController.animateCamera(
                    CameraUpdate.newLatLngZoom(_selectedLocation!, 16.0),
                  );
                });
              }
            },
            initialCameraPosition: CameraPosition(
              target: _selectedLocation ?? 
                     (widget.initialLatitude != null && widget.initialLongitude != null 
                      ? LatLng(widget.initialLatitude!, widget.initialLongitude!)
                      : const LatLng(25.5941, 85.1376)), // Default to Patna
              zoom: 16.0,
            ),
            onTap: _onMapTap,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: true,
          ),
          
          // Top search bar and back button
          SafeArea(
            child: Column(
              children: [
                // Header with back button and search
                Container(
                  margin: EdgeInsets.all(16.w),
                  child: Row(
                    children: [
                      // Back button
                      Container(
                        width: 48.w,
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.arrow_back,
                            color: Colors.black87,
                            size: 24.sp,
                          ),
                        ),
                      ),
                      
                      SizedBox(width: 12.w),
                      
                      // Search bar
                      Expanded(
                        child: Container(
                          height: 48.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Search for a location',
                              hintStyle: GoogleFonts.roboto(
                                fontSize: 16.sp,
                                color: Colors.grey[500],
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey[500],
                                size: 20.sp,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(
                                        Icons.clear,
                                        color: Colors.grey[500],
                                        size: 20.sp,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {
                                          _searchPredictions.clear();
                                          _showSearchResults = false;
                                        });
                                      },
                                    )
                                  : _isSearching
                                      ? Container(
                                          width: 20.w,
                                          height: 20.h,
                                          padding: EdgeInsets.all(12.w),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                              Colors.blue,
                                            ),
                                          ),
                                        )
                                      : null,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.h,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Search results dropdown
                if (_showSearchResults && _searchPredictions.isNotEmpty)
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 16.w),
                    constraints: BoxConstraints(maxHeight: 300.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _searchPredictions.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: Colors.grey[200],
                      ),
                      itemBuilder: (context, index) {
                        final prediction = _searchPredictions[index];
                        return ListTile(
                          leading: Icon(
                            Icons.location_on,
                            color: Colors.grey[600],
                            size: 20.sp,
                          ),
                          title: Text(
                            prediction.mainText,
                            style: GoogleFonts.roboto(
                              fontSize: 16.sp,
                              color: Colors.black87,
                            ),
                          ),
                          subtitle: prediction.secondaryText.isNotEmpty
                              ? Text(
                                  prediction.secondaryText,
                                  style: GoogleFonts.roboto(
                                    fontSize: 14.sp,
                                    color: Colors.grey[600],
                                  ),
                                )
                              : null,
                          onTap: () => _selectSearchResult(prediction),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          
          // My location button
          Positioned(
            top: 120.h,
            right: 16.w,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () async {
                try {
                  await _locationController.initializeLocation();
                  if (_locationController.currentLocation != null) {
                    final currentLatLng = LatLng(
                      _locationController.currentLocation!.latitude,
                      _locationController.currentLocation!.longitude,
                    );
                    _mapController.animateCamera(
                      CameraUpdate.newLatLngZoom(currentLatLng, 16.0),
                    );
                    _addMarker(currentLatLng);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to get current location'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Icon(
                Icons.my_location,
                color: Colors.blue,
                size: 20.sp,
              ),
            ),
          ),
          
          // Bottom confirm button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 
                  MediaQuery.of(context).padding.bottom + 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedLocation != null)
                    Container(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'Selected Location',
                              style: GoogleFonts.roboto(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      onPressed: _selectedLocation != null && !_isLoading && !_isConfirming 
                          ? _confirmLocation 
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: (_isLoading || _isConfirming)
                          ? SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Confirm Location',
                              style: GoogleFonts.roboto(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Model class for place predictions
class PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      placeId: json['place_id'],
      description: json['description'],
      mainText: json['structured_formatting']['main_text'],
      secondaryText: json['structured_formatting']['secondary_text'] ?? '',
    );
  }
}