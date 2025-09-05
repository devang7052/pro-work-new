import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../location/screens/map_selection_screen.dart';
import '../../../utils/checksharedprefrence.dart';
import 'worker_service_screen.dart';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart';
import 'package:proworkandroidapp/repository/worker/worker_repository_mock.dart';
import 'package:proworkandroidapp/features/worker_home/screens/worker_home_screen.dart';

class WorkerRegistrationScreen extends StatelessWidget {
  final bool isEditMode;

  const WorkerRegistrationScreen({super.key, this.isEditMode = false});

  @override
  Widget build(BuildContext context) {
    return WorkerRegistrationView(isEditMode: isEditMode);
  }
}

class WorkerRegistrationView extends StatefulWidget {
  final bool isEditMode;

  const WorkerRegistrationView({super.key, required this.isEditMode});

  @override
  State<WorkerRegistrationView> createState() => _WorkerRegistrationViewState();
}

class _WorkerRegistrationViewState extends State<WorkerRegistrationView> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final _shopNameController = TextEditingController();
  final _shopDescriptionController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Selected category
  String? _selectedCategory;
  String? _workerId; // for edit mode

  // Image picker instance
  final ImagePicker _imagePicker = ImagePicker();

  // Categories list
  final List<String> _categories = [
    'Plumber',
    'Electrician',
    'Carpenter',
    'Painter',
    'Beautician',
    'House Cleaning',
    'Appliance Repair',
  ];

  // Image files
  File? _aadharFrontImage;
  File? _aadharBackImage;
  List<File> _shopPhotos = [];

  bool _isLoading = false; // for update button loading

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopDescriptionController.dispose();
    _shopAddressController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.yellow,
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        children: [
                          Transform.rotate(
                            angle: 3.1416 / 2, // 180 degrees in radians (π)
                            child: Image.asset(
                              'assets/icons/downArrow.png',
                              width: 24.w,
                              height: 24.w,
                              color: const Color(0xFF33816C),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Back',
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              color: const Color(0xFF33816C),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    // Title
                    Text(
                      widget.isEditMode
                          ? 'Edit Registration'
                          : 'Shop Registration ',
                      style: GoogleFonts.inter(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF33816C),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shop Name
                    Text(
                      'Shop Photos',
                      style: GoogleFonts.inter(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Shop Description
                    _buildTextField(
                      label: 'Shop Name',
                      controller: _shopNameController,
                      hintText: 'Enter your shop name',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your shop name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    _buildTextField(
                      label: 'Shop Description',
                      controller: _shopDescriptionController,
                      hintText: 'Describe your shop and services',
                      sublabel: 'Write upto 75 words about your shop',
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your shop description';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

                    // Shop Address with Google Maps button
                    _buildAddressField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your shop address';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

                    // Shop/Worker Category
                    _buildDropdownField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a category';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

                    // City and State Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'City',
                            controller: _areaController,
                            hintText: 'City',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter city';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: _buildTextField(
                            label: 'State',
                            controller: _cityController,
                            hintText: 'State',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter state';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 30.h),

                    // Owner Details Section
                    _buildSectionHeader('Owner Details'),
                    SizedBox(height: 16.h),

                    _buildTextField(
                      label: 'Full Name',
                      controller: _fullNameController,
                      hintText: 'Enter owner full name',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter owner full name';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

                    _buildTextField(
                      label: 'Email',
                      controller: _emailController,
                      hintText: 'Enter email address',
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter email address';
                        }
                        if (!RegExp(
                          r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                        ).hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

                    _buildTextField(
                      label: 'Phone Number',
                      controller: _phoneController,
                      hintText: 'Enter phone number',
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number';
                        }
                        if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                          return 'Please enter a valid 10-digit phone number';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 30.h),

                    // Owner's Aadhar Card Section
                    // _buildSectionHeader('Owner\'s Aadhar Card'),
                    // SizedBox(height: 16.h),
                    // _buildImageUpload(
                    //   label: 'Upload front side of Aadhar',
                    //   onTap: () => _pickAadharFrontImage(),
                    //   image: _aadharFrontImage,
                    // ),

                    // SizedBox(height: 20.h),

                    // _buildImageUpload(
                    //   label: 'Upload back side of Aadhar',
                    //   onTap: () => _pickAadharBackImage(),
                    //   image: _aadharBackImage,
                    // ),

                    // SizedBox(height: 20.h),

                    // // Shop photos Section
                    // _buildSectionHeader('Shop photos'),
                    // SizedBox(height: 16.h),
                    // _buildMultipleImageUpload(),

                    // SizedBox(height: 40.h),

                    // Next / Update Button
                    _buildPrimaryButton(),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      _loadExistingWorkerData();
    }
  }

  Future<void> _loadExistingWorkerData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final userId = await CheckSharedPreference.getUserId();
      if (userId == null || userId.isEmpty) return;
      final repo = WorkerRepositoryMock();
      final result = await repo.getWorkerByUserId(userId: userId);
      result.fold(
        (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load worker data: ${error.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (worker) {
          _workerId = worker.id;
          _shopNameController.text = worker.shopName;
          _shopDescriptionController.text = worker.shopDescription;
          _shopAddressController.text = worker.shopAddress;
          _areaController.text = _areaToString(worker.area);
          _cityController.text = _cityToString(worker.city);
          _fullNameController.text = worker.fullName;
          _emailController.text = worker.shopEmail;
          _phoneController.text = worker.shopPhoneNumber.replaceAll('+91 ', '');
          _selectedCategory = worker.shopCategory;
          setState(() {});
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? sublabel,
    Key? key,
    FormFieldValidator<String>? validator,
  }) {
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF323232),
          ),
        ),

        if (sublabel != null) ...[
          SizedBox(height: 4.h),
          Text(
            sublabel,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF323232),
            ),
          ),
        ],
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFF33816C), width: 1.w),
          ),
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.black87),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.grey[500],
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 12.h,
              ),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({FormFieldValidator<String>? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop/Worker Category',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF323232),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey[300]!, width: 1.w),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedCategory,
            isExpanded: true,
            hint: Text(
              'Select category',
              style: GoogleFonts.inter(
                fontSize: 10.sp,
                color: Colors.grey[500],
              ),
            ),
            items:
                _categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(
                      category,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        color: Colors.black87,
                      ),
                    ),
                  );
                }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCategory = newValue;
              });
            },
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 5.h,
              ),
            ),
            dropdownColor: Colors.white,
            icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildImageUpload({
    required String label,
    required VoidCallback onTap,
    File? image,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 132.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: const Color(0xFF33816C), width: 1.w),
          color: Colors.grey[50],
        ),
        child:
            image != null
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.file(image, fit: BoxFit.cover),
                )
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.teal[50],
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 32.sp,
                        color: Colors.teal[600],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildMultipleImageUpload() {
    return Column(
      children: [
        // Existing photos
        if (_shopPhotos.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 8.h,
            ),
            itemCount: _shopPhotos.length,
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.file(
                        _shopPhotos[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4.h,
                    right: 4.w,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _shopPhotos.removeAt(index);
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 16.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

        if (_shopPhotos.isNotEmpty) SizedBox(height: 12.h),

        // Add photo buttons
        Row(
          children: [
            Expanded(child: _buildAddPhotoButton(1)),
            SizedBox(width: 8.w),
            Expanded(child: _buildAddPhotoButton(2)),
            SizedBox(width: 8.w),
            Expanded(child: _buildAddPhotoButton(3)),
          ],
        ),
      ],
    );
  }

  Widget _buildAddPhotoButton(int photoNumber) {
    return GestureDetector(
      onTap: () => _pickShopPhoto(),
      child: Container(
        height: 90.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey[300]!, width: 1.w),
          color: Colors.grey[50],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.teal[50],
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                size: 20.sp,
                color: Colors.teal[600],
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Add Photo',
              style: GoogleFonts.inter(
                fontSize: 10.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryButton() {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        color: const Color(0xFF33816C),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:
              _isLoading
                  ? null
                  : (widget.isEditMode ? _handleUpdate : _handleNext),
          borderRadius: BorderRadius.circular(8.r),
          child: Center(
            child:
                _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                      widget.isEditMode ? 'Update' : 'Next',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
          ),
        ),
      ),
    );
  }

  // Address field with Google Maps button
  Widget _buildAddressField({FormFieldValidator<String>? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop Address',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF323232),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFF33816C), width: 1.w),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _shopAddressController,
                  maxLines: 1,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    color: Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your shop address or select from map',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 14.sp,
                      color: Colors.grey[500],
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                  ),
                  validator: validator,
                ),
              ),
              Container(
                width: 1.w,
                height: 40.h,
                color: const Color(0xFF33816C),
              ),
              GestureDetector(
                onTap: _openMapSelection,
                child: Container(
                  width: 50.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF33816C),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(8.r),
                      bottomRight: Radius.circular(8.r),
                    ),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Open Google Maps for address selection
  void _openMapSelection() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => MapSelectionScreen(
              initialLatitude: null,
              initialLongitude: null,
              onLocationConfirmed: () {
                // Just pop the map screen and return to registration screen
                Navigator.pop(context);
                // Update the address fields after returning
                _updateAddressFromSelection();
              },
            ),
      ),
    );
  }

  // Update address fields from location selection
  Future<void> _updateAddressFromSelection() async {
    final addressData = await CheckSharedPreference.getUserAddress();
    if (addressData['address'] != null && addressData['address']!.isNotEmpty) {
      setState(() {
        _shopAddressController.text = addressData['address']!;

        // Extract area and city from the address
        String fullAddress = addressData['address']!;
        List<String> addressParts = fullAddress.split(', ');

        if (addressParts.length >= 2) {
          // Set area (second to last part)
          String area = addressParts[addressParts.length - 2].trim();
          _areaController.text = area;

          // Set city (last part)
          String city = addressParts[addressParts.length - 1].trim();
          _cityController.text = city;
        }
      });
    }
  }

  // Image picker methods with gallery selection
  void _pickAadharFrontImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _aadharFrontImage = File(image.path);
      });
    }
  }

  void _pickAadharBackImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _aadharBackImage = File(image.path);
      });
    }
  }

  void _pickShopPhoto() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _shopPhotos.add(File(image.path));
      });
    }
  }

  void _handleNext() {
    if (_formKey.currentState!.validate()) {
      // Check for category selection - this is now handled by DropdownButtonFormField validator

      // Check for Aadhar images
      // if (_aadharFrontImage == null) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     const SnackBar(
      //       content: Text('Please upload front side of Aadhar card'),
      //       backgroundColor: Colors.red,
      //     ),
      //   );
      //   return;
      // }

      // if (_aadharBackImage == null) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     const SnackBar(
      //       content: Text('Please upload back side of Aadhar card'),
      //       backgroundColor: Colors.red,
      //     ),
      //   );
      //   return;
      // }

      // // Check for shop photos
      // if (_shopPhotos.isEmpty) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     const SnackBar(
      //       content: Text('Please upload at least one shop photo'),
      //       backgroundColor: Colors.red,
      //     ),
      //   );
      //   return;
      // }

      // All validations passed, proceed to next screen
      // Collect all registration data
      Map<String, dynamic> registrationData = {
        'shopDescription': _shopDescriptionController.text,
        'shopName': _shopNameController.text,
        'shopAddress': _shopAddressController.text,
        'category': _selectedCategory,
        'city': _areaController.text,
        'area': _areaController.text,
        'state': _cityController.text,
        'ownerFullName': _fullNameController.text,
        'ownerEmail': _emailController.text,
        'ownerPhone': _phoneController.text,
        'aadharFrontImage': _aadharFrontImage?.path,
        'aadharBackImage': _aadharBackImage?.path,
        'shopPhotos': _shopPhotos.map((photo) => photo.path).toList(),
        'userObjectId': CheckSharedPreference.getUserId(),
      };

      // Navigate to services & prices screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) =>
                  WorkerServiceScreen(registrationData: registrationData),
        ),
      );
    }
  }

  Future<void> _handleUpdate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = await CheckSharedPreference.getUserId() ?? '';
      // Build WorkerModel from current form values
      final workerModel = WorkerModel(
        id: _workerId ?? '',
        ownerAadharCardFront: _aadharFrontImage?.path ?? '',
        ownerAadharCardBack: _aadharBackImage?.path ?? '',
        shopPhoto1: _shopPhotos.isNotEmpty ? _shopPhotos[0].path : '',
        shopPhoto2: _shopPhotos.length > 1 ? _shopPhotos[1].path : '',
        shopPhoto3: _shopPhotos.length > 2 ? _shopPhotos[2].path : '',
        shopName: _shopNameController.text,
        shopDescription: _shopDescriptionController.text,
        shopAddress: _shopAddressController.text,
        shopCategory: _selectedCategory ?? '',
        area: _getAreaFromString(_areaController.text),
        city: _getCityFromString(_cityController.text),
        fullName: _fullNameController.text,
        shopEmail: _emailController.text,
        shopPhoneNumber: _phoneController.text,
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: userId,
      );

      final repo = WorkerRepositoryMock();
      final result = await repo.updateWorker(worker: workerModel);
      bool success = true;
      String errorMessage = '';
      result.fold(
        (error) {
          success = false;
          errorMessage = error.message;
        },
        (updated) async {
          await CheckSharedPreference.setIsSignedIn(true);
          await CheckSharedPreference.storeUserData(
            userId: updated.userObjectId,
            phoneNumber:
                int.tryParse(updated.shopPhoneNumber.replaceAll('+91 ', '')) ??
                0,
            isWorker: true,
          );
          await CheckSharedPreference.storeWorkerData(
            userId: updated.userObjectId,
            shopName: updated.shopName,
            workerId: updated.id,
            shopCategory: updated.shopCategory,
          );
        },
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration updated successfully!'),
            backgroundColor: Color(0xFF33816C),
          ),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder:
                (context) => WorkerHomeScreen(userId: workerModel.userObjectId),
          ),
          (route) => false,
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Update failed: $errorMessage'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Helpers to map strings to enums and back
  Area _getAreaFromString(String? areaString) {
    if (areaString == null || areaString.isEmpty) {
      return Area.civilLines;
    }
    final normalizedString = areaString.replaceAll(' ', '').toLowerCase();
    return Area.values.firstWhere(
      (e) => e.toString().split('.').last == normalizedString,
      orElse: () => Area.civilLines,
    );
  }

  City _getCityFromString(String? cityString) {
    if (cityString == null || cityString.isEmpty) {
      return City.prayagraj;
    }
    final normalizedString = cityString.toLowerCase();
    return City.values.firstWhere(
      (e) => e.toString().split('.').last == normalizedString,
      orElse: () => City.prayagraj,
    );
  }

  String _areaToString(Area area) {
    return area.toString().split('.').last;
  }

  String _cityToString(City city) {
    return city.toString().split('.').last;
  }
}
