import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/location_model/location_model.dart';
import '../../../services/location/location_service.dart';
import '../../../utils/routes/app_routes.dart';
import '../../../utils/checksharedprefrence.dart';
import '../../../repository/user_address/user_address_repository_mock.dart';
import '../controller/location_controller.dart';

class LocationSelectionScreen extends StatefulWidget {
  const LocationSelectionScreen({super.key});

  @override
  State<LocationSelectionScreen> createState() =>
      _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  late LocationController _locationController;
  bool _isConfirming = false;
  bool _showDeliveringTo = false;

  @override
  void initState() {
    super.initState();
    _locationController = LocationController();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    await _locationController.initializeLocation();
    setState(() {}); // Refresh UI after location is fetched

    // If location is found, automatically show "Delivering to" and save
    if (_locationController.isLocationFound) {
      _showDeliveringToAndSave();
    }
  }

  Future<void> _showDeliveringToAndSave() async {
    // Show "Delivering to" message
    setState(() {
      _showDeliveringTo = true;
    });

    // Wait for 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    // Automatically save location and navigate to home
    await _autoSaveLocation();
  }

  Future<void> _autoSaveLocation() async {
    if (_locationController.isLocationFound && !_isConfirming) {
      setState(() {
        _isConfirming = true;
      });

      try {
        // Get user ID from shared preferences
        String? userObjectID =
            await CheckSharedPreference.getUserId() ?? 'default_user_id';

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
              _isConfirming = false;
              _showDeliveringTo = false;
            });
          },
          // Right side - Success
          (stored) async {
            if (stored) {
              // Navigate to home screen directly
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Failed to store address locally'),
                  backgroundColor: Colors.orange,
                ),
              );
              setState(() {
                _isConfirming = false;
                _showDeliveringTo = false;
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
          _isConfirming = false;
          _showDeliveringTo = false;
        });
      }
    }
  }

  Future<void> _confirmLocation() async {
    if (_locationController.isLocationFound && !_isConfirming) {
      setState(() {
        _isConfirming = true;
      });

      try {
        // Get user ID from shared preferences (you might need to adjust this based on your auth implementation)
        String? userObjectID =
            await CheckSharedPreference.getUserId() ?? 'default_user_id';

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
          },
          // Right side - Success
          (stored) async {
            if (stored) {
              // Show success message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Address saved successfully!'),
                  backgroundColor: Colors.green,
                ),
              );

              // Navigate to home screen
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.home,
                (route) => false,
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Failed to store address locally'),
                  backgroundColor: Colors.orange,
                ),
              );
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
      } finally {
        setState(() {
          _isConfirming = false;
        });
      }
    }
  }

  Future<void> _retryLocation() async {
    setState(() {
      _showDeliveringTo = false; // Reset delivering state
    });

    await _locationController.retryLocation();
    setState(() {}); // Refresh UI

    // If location is found after retry, automatically show "Delivering to" and save
    if (_locationController.isLocationFound) {
      _showDeliveringToAndSave();
    }
  }

  Future<void> _markOnMap() async {
    // Navigate to map screen where user can mark their location
    await Navigator.pushNamed(
      context,
      AppRoutes.mapSelection,
      arguments: {
        'latitude': _locationController.currentLocation?.latitude ?? 0.0,
        'longitude': _locationController.currentLocation?.longitude ?? 0.0,
      },
    );

    // Check if location was updated after coming back from map
    setState(() {});
    if (_locationController.isLocationFound) {
      _showDeliveringToAndSave();
    }
  }

  String _getFullAddress() {
    List<String> addressParts = [];

    if (_locationController.pincode.isNotEmpty) {
      addressParts.add(_locationController.pincode);
    }
    if (_locationController.address.isNotEmpty) {
      addressParts.add(_locationController.address);
    }
    if (_locationController.landmark.isNotEmpty) {
      addressParts.add(_locationController.landmark);
    }

    return addressParts.join(', ');
  }

  Widget _getButtonSection() {
    // Error handling with two buttons (Retry and Locate on Map)
    if (_locationController.hasError && !_locationController.isLoading) {
      return Column(
        children: [
          // Retry Button
          Container(
            width: double.infinity,
            height: 56.h,
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _retryLocation,
                borderRadius: BorderRadius.circular(28.r),
                child: Center(
                  child: Text(
                    'Retry',
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 16.h),

          // Locate on Map Button
          Container(
            width: double.infinity,
            height: 56.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28.r),
              border: Border.all(color: Colors.green.shade700, width: 2),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _markOnMap,
                borderRadius: BorderRadius.circular(28.r),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.green.shade700,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Locate on Map',
                        style: GoogleFonts.poppins(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Mark on Map and Confirm Location Buttons (show when location is found)
    if (_locationController.isLocationFound && !_locationController.isLoading) {
      return Opacity(
        opacity:
            _showDeliveringTo
                ? 0.0
                : 1.0, // Make invisible when showing "Delivering to"
        child: IgnorePointer(
          ignoring:
              _showDeliveringTo, // Prevent interaction when showing "Delivering to"
          child:
              _isConfirming
                  ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                  )
                  : Column(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 56.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28.r),
                          border: Border.all(
                            color: Colors.green.shade700,
                            width: 2,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _markOnMap,
                            borderRadius: BorderRadius.circular(28.r),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.green.shade700,
                                    size: 20.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'Mark on Map',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Confirm Location Button
                      Container(
                        width: double.infinity,
                        height: 56.h,
                        decoration: BoxDecoration(
                          color: Colors.green.shade700,
                          borderRadius: BorderRadius.circular(28.r),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _confirmLocation,
                            borderRadius: BorderRadius.circular(28.r),
                            child: Center(
                              child:
                                  _isConfirming
                                      ? const CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      )
                                      : Text(
                                        'Confirm Location',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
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

    // Default empty container when neither condition is met
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 55.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Spacer to center content - keeping consistent positioning
              const Spacer(flex: 4),

              // Location Icon - Fixed position for both states
              Container(
                width: 110.w,
                height: 110.h,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/gifs/MapLogo.gif',
                    width: 110.w,
                    height: 110.h,
                    fit: BoxFit.cover,
                    gaplessPlayback: true, // Ensures smooth animation loop
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              // Main Text - Fixed height container to prevent position shifting
              SizedBox(
                height: 80.h, // Fixed height to maintain consistent positioning
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Main text (title)
                    if (_showDeliveringTo &&
                        _locationController.isLocationFound)
                      Text(
                        'Delivering to',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                        textAlign: TextAlign.center,
                      )
                    else
                      Text(
                        _locationController.locationText,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),

                    SizedBox(height: 8.h), // Consistent spacing
                    // Subtitle/Address text - Fixed height container
                    SizedBox(
                      height: 32.h, // Fixed height for 2 lines of text
                      child: Center(
                        child:
                            _locationController.isLocationFound
                                ? Text(
                                  _getFullAddress(),
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    color:
                                        _showDeliveringTo
                                            ? Colors.grey.shade700
                                            : Colors.black87,
                                    height: 1.4,
                                    fontWeight:
                                        _showDeliveringTo
                                            ? FontWeight.w500
                                            : FontWeight.normal,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                )
                                : Text(
                                  _locationController.locationSubtext,
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    color: Colors.grey[800],
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 40.h),

              // Spacer to push buttons to bottom - keeping consistent positioning
              const Spacer(flex: 2),

              // Fixed height button section to prevent layout shifts
              SizedBox(
                height:
                    128.h, // Fixed height for all button configurations (56+16+56)
                child: _getButtonSection(),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
