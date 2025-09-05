import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proworkandroidapp/features/worker_home/screens/worker_home_screen.dart';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart'; // Import WorkerModel
import 'package:proworkandroidapp/models/worker_service/worker_service_response_model.dart'; // Import WorkerServiceData
import 'package:proworkandroidapp/repository/worker/worker_repository_mock.dart';
import 'package:proworkandroidapp/repository/worker_service/worker_service_repository_mock.dart';
import 'package:proworkandroidapp/utils/checksharedprefrence.dart'; // Import CheckSharedPreference
import 'package:proworkandroidapp/utils/category_helper.dart';
import 'dart:math'; // Import dart:math for random number generation

class WorkerServiceScreen extends StatelessWidget {
  final Map<String, dynamic> registrationData;

  const WorkerServiceScreen({super.key, required this.registrationData});

  @override
  Widget build(BuildContext context) {
    return WorkerServiceView(registrationData: registrationData);
  }
}

class WorkerServiceView extends StatefulWidget {
  final Map<String, dynamic> registrationData;

  const WorkerServiceView({super.key, required this.registrationData});

  @override
  State<WorkerServiceView> createState() => _WorkerServiceViewState();
}

/// Data class to hold worker service detail pricing
class WorkerServiceDetailData {
  final String detailName;
  final TextEditingController chargeController;
  final TextEditingController overChargeController;

  WorkerServiceDetailData({
    required this.detailName,
    required this.chargeController,
    required this.overChargeController,
  });

  void dispose() {
    chargeController.dispose();
    overChargeController.dispose();
  }
}

/// Data class to hold worker sub service data
class WorkerSubServiceData {
  final String subServiceName;
  final List<WorkerServiceDetailData> details;

  WorkerSubServiceData({required this.subServiceName, required this.details});

  void dispose() {
    for (final detail in details) {
      detail.dispose();
    }
  }
}

/// Data class to hold worker service data
class WorkerServiceSelectionData {
  final String serviceName;
  final List<WorkerSubServiceData> subServices;
  bool isSelected;
  bool isExpanded;

  WorkerServiceSelectionData({
    required this.serviceName,
    required this.subServices,
    this.isSelected = false,
    this.isExpanded = false,
  });

  void dispose() {
    for (final subService in subServices) {
      subService.dispose();
    }
  }
}

class _WorkerServiceViewState extends State<WorkerServiceView> {
  final _formKey = GlobalKey<FormState>();

  // Available services based on category with their pricing structure
  List<WorkerServiceSelectionData> _availableServiceData = [];

  // Loading state for the submit button
  bool _isLoading = false;

  // Edit mode variables
  bool _isEditMode = false;
  bool _isLoadingExistingData = false;
  WorkerServiceData? _existingServiceData;

  @override
  void initState() {
    super.initState();
    _checkEditMode();
    _loadServicesFromCategory();
    if (_isEditMode) {
      _loadExistingServiceData();
    }
  }

  void _checkEditMode() {
    _isEditMode = widget.registrationData['isEditMode'] as bool? ?? false;
    // _isEditMode = false;
  }

  void _loadServicesFromCategory() {
    final category = widget.registrationData['category'] as String?;
    print('🔍 Debug: Category: $category');
    print('🔍 Debug: Is Edit Mode: $_isEditMode');

    if (category != null && category.isNotEmpty) {
      // Load services for specific category
      final categoryInfo = CategoryHelper.getCategoryInfoByString(category);
      if (categoryInfo != null) {
        _availableServiceData = _createServiceDataFromCategory(categoryInfo);
        print(
          '🔍 Debug: Loaded ${_availableServiceData.length} services for category: $category',
        );
      } else {
        print('❌ Debug: CategoryInfo not found for category: $category');
        // Fallback to all categories if specific category not found
        _loadAllCategories();
      }
    } else if (_isEditMode) {
      // In edit mode without category, load all available services from all categories
      print('🔍 Debug: Loading all categories in edit mode');
      _loadAllCategories();
    } else {
      print('❌ Debug: No category provided and not in edit mode');
      // Fallback: Load all categories but show warning
      if (!_isEditMode) {
        print('⚠️ Debug: Loading all categories as fallback in non-edit mode');
        _loadAllCategories();
      }
    }
  }

  void _loadAllCategories() {
    _availableServiceData = [];
    for (final categoryInfo in CategoryHelper.getAllCategories()) {
      _availableServiceData.addAll(
        _createServiceDataFromCategory(categoryInfo),
      );
    }
    print(
      '🔍 Debug: Loaded ${_availableServiceData.length} services from all categories',
    );
  }

  List<WorkerServiceSelectionData> _createServiceDataFromCategory(
    CategoryInfo categoryInfo,
  ) {
    return categoryInfo.services.map((serviceInfo) {
      final subServices =
          serviceInfo.subServices.map((subServiceInfo) {
            final details =
                subServiceInfo.details.map((detailInfo) {
                  return WorkerServiceDetailData(
                    detailName: detailInfo.detailsName,
                    chargeController: TextEditingController(),
                    overChargeController: TextEditingController(),
                  );
                }).toList();

            return WorkerSubServiceData(
              subServiceName: subServiceInfo.service,
              details: details,
            );
          }).toList();

      return WorkerServiceSelectionData(
        serviceName: serviceInfo.serviceName,
        subServices: subServices,
        isExpanded: false,
      );
    }).toList();
  }

  // Removed _ensureExistingServicesAreAvailable() since mock data now uses correct service names

  Future<void> _loadExistingServiceData() async {
    final workerId = widget.registrationData['workerId'] as String?;
    if (workerId == null) return;

    setState(() {
      _isLoadingExistingData = true;
    });

    try {
      final workerServiceRepository = WorkerServiceRepositoryMock();
      final result = await workerServiceRepository.getWorkerServices(
        workerId: workerId,
      );

      result.fold(
        (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load service data: ${error.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (serviceResponse) {
          if (serviceResponse.data != null) {
            _existingServiceData = serviceResponse.data!;
            _populateFieldsWithExistingData();
          }
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading service data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoadingExistingData = false;
      });
    }
  }

  void _populateFieldsWithExistingData() {
    if (_existingServiceData == null) return;

    final data = _existingServiceData!;

    // Match existing worker services with our available service data
    for (final workerService in data.services) {
      // Find matching service in available data
      final serviceIndex = _availableServiceData.indexWhere(
        (serviceData) => serviceData.serviceName == workerService.serviceName,
      );

      if (serviceIndex != -1) {
        // Mark service as selected and expanded
        setState(() {
          _availableServiceData[serviceIndex].isSelected = true;
          _availableServiceData[serviceIndex].isExpanded = true;
        });

        // Populate sub service details with pricing
        for (
          int subIndex = 0;
          subIndex < workerService.subServices.length;
          subIndex++
        ) {
          final workerSubService = workerService.subServices[subIndex];

          if (subIndex <
              _availableServiceData[serviceIndex].subServices.length) {
            final availableSubService =
                _availableServiceData[serviceIndex].subServices[subIndex];

            // Match details and populate pricing
            for (
              int detailIndex = 0;
              detailIndex < workerSubService.details.length;
              detailIndex++
            ) {
              final workerDetail = workerSubService.details[detailIndex];

              if (detailIndex < availableSubService.details.length) {
                final availableDetail =
                    availableSubService.details[detailIndex];
                availableDetail.chargeController.text =
                    workerDetail.charge.toString();
                availableDetail.overChargeController.text =
                    (workerDetail.overCharge ?? 0.0).toString();
              }
            }
          }
        }
      }
    }
  }

  @override
  void dispose() {
    // Dispose all service data controllers
    for (final serviceData in _availableServiceData) {
      serviceData.dispose();
    }
    super.dispose();
  }

  // Helper to convert string to Area enum
  Area _getAreaFromString(String? areaString) {
    if (areaString == null || areaString.isEmpty) {
      return Area.civilLines; // Default value or handle error
    }
    try {
      final normalizedString = areaString.replaceAll(' ', '').toLowerCase();
      return Area.values.firstWhere(
        (e) => e.toString().split('.').last == normalizedString,
        orElse: () => Area.civilLines, // Provide a default if not found
      );
    } catch (e) {
      print('Error parsing Area: $e');
      return Area.civilLines; // Fallback in case of any error
    }
  }

  // Helper to convert string to City enum
  City _getCityFromString(String? cityString) {
    if (cityString == null || cityString.isEmpty) {
      return City.prayagraj; // Default value or handle error
    }
    try {
      final normalizedString = cityString.toLowerCase();
      return City.values.firstWhere(
        (e) => e.toString().split('.').last == normalizedString,
        orElse: () => City.prayagraj, // Provide a default if not found
      );
    } catch (e) {
      print('Error parsing City: $e');
      return City.prayagraj; // Fallback in case of any error
    }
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
                      _isEditMode
                          ? 'Edit Services & Prices'
                          : 'Add Services & Prices',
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
          SizedBox(height: 15.h),

          // Form Content
          Expanded(
            child:
                _isLoadingExistingData
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: Color(0xFF33816C)),
                          SizedBox(height: 16.h),
                          Text(
                            'Loading existing service data...',
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                    : SingleChildScrollView(
                      padding: EdgeInsets.all(15.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // Services List
                            ..._availableServiceData.asMap().entries.map((
                              entry,
                            ) {
                              final index = entry.key;
                              final serviceData = entry.value;
                              return _buildServiceCard(index, serviceData);
                            }).toList(),

                            SizedBox(height: 40.h),

                            // Submit Button
                            _buildSubmitButton(),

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

  Widget _buildServiceCard(int index, WorkerServiceSelectionData serviceData) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color:
            serviceData.isSelected
                ? const Color(0xFF33816C).withOpacity(0.05)
                : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color:
              serviceData.isSelected
                  ? const Color(0xFF33816C)
                  : Colors.grey.shade300,
          width: serviceData.isSelected ? 2.w : 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service Header with Dropdown Arrow
          Row(
            children: [
              // Selection Checkbox
              Checkbox(
                value: serviceData.isSelected,
                onChanged: (value) {
                  setState(() {
                    serviceData.isSelected = value ?? false;
                  });
                },
                activeColor: const Color(0xFF33816C),
              ),
              Expanded(
                child: Text(
                  serviceData.serviceName,
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color:
                        serviceData.isSelected
                            ? const Color(0xFF33816C)
                            : Colors.black87,
                  ),
                ),
              ),
              // Dropdown Arrow
              IconButton(
                onPressed: () {
                  setState(() {
                    serviceData.isExpanded = !serviceData.isExpanded;
                  });
                },
                icon: AnimatedRotation(
                  turns: serviceData.isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color:
                        serviceData.isSelected
                            ? const Color(0xFF33816C)
                            : Colors.grey.shade600,
                    size: 24.sp,
                  ),
                ),
              ),
            ],
          ),

          // Sub Services and Details (only show if service is expanded)
          if (serviceData.isExpanded) ...[
            SizedBox(height: 16.h),
            ...serviceData.subServices.asMap().entries.map((subEntry) {
              final subIndex = subEntry.key;
              final subServiceData = subEntry.value;
              return _buildSubServiceSection(subServiceData, index, subIndex);
            }).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildSubServiceSection(
    WorkerSubServiceData subServiceData,
    int serviceIndex,
    int subServiceIndex,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Details List (without subservice name)
          ...subServiceData.details.asMap().entries.map((detailEntry) {
            final detailIndex = detailEntry.key;
            final detailData = detailEntry.value;
            return _buildDetailRow(
              detailData,
              serviceIndex,
              subServiceIndex,
              detailIndex,
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    WorkerServiceDetailData detailData,
    int serviceIndex,
    int subServiceIndex,
    int detailIndex,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Detail Name
          Text(
            detailData.detailName,
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),

          SizedBox(height: 8.h),

          // Charge and Over Charge Fields
          Row(
            children: [
              // Base Charge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Base Charge (₹)',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    TextFormField(
                      controller: detailData.chargeController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.inter(fontSize: 14.sp),
                      decoration: _buildInputDecoration('Enter amount'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              SizedBox(width: 12.w),

              // Over Charge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Over Charge (₹)',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    TextFormField(
                      controller: detailData.overChargeController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.inter(fontSize: 14.sp),
                      decoration: _buildInputDecoration(
                        'Enter amount (optional)',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.inter(
        fontSize: 12.sp,
        color: Colors.grey.shade500,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6.r),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1.w),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6.r),
        borderSide: BorderSide(color: const Color(0xFF33816C), width: 1.w),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6.r),
        borderSide: BorderSide(color: Colors.red, width: 1.w),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6.r),
        borderSide: BorderSide(color: Colors.red, width: 1.w),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        color: const Color(0xFF33816C),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:
              _isLoading ? null : _handleSubmit, // Disable button when loading
          borderRadius: BorderRadius.circular(12.r),
          child: Center(
            child:
                _isLoading
                    ? const CircularProgressIndicator(
                      color: Colors.white,
                    ) // Show loading indicator
                    : Text(
                      _isEditMode ? 'Update Services' : 'Submit',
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

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      // Check if at least one service is selected
      final selectedServices =
          _availableServiceData.where((service) => service.isSelected).toList();
      if (selectedServices.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one service.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final workerData = widget.registrationData;

        // Generate a 6-digit random worker ID if not already present
        String? workerId = workerData['workerId']?.toString();
        if (workerId == null || workerId.isEmpty) {
          final random = Random();
          workerId = (random.nextInt(900000) + 100000).toString();
          print('Generated new Worker ID: $workerId');
        }

        // Create WorkerServiceData with new structure
        final category = workerData['category']?.toString() ?? '';
        final workerServices = _buildWorkerServices(selectedServices);

        final workerServiceData = WorkerServiceData(
          category: category,
          services: workerServices,
          isService: true,
          userObjectId: workerData['userObjectId']?.toString(),
          workerObjectId: workerId,
        );

        // If in edit mode, only update worker service
        if (_isEditMode) {
          await _handleEditModeSubmit(workerServiceData);
          return;
        }

        // Construct WorkerModel
        final workerModel = WorkerModel(
          id: workerId,
          ownerAadharCardFront:
              workerData['aadharFrontImage']?.toString() ?? '',
          ownerAadharCardBack: workerData['aadharBackImage']?.toString() ?? '',
          shopPhoto1: workerData['shopPhoto1']?.toString() ?? '',
          shopPhoto2: workerData['shopPhoto2']?.toString() ?? '',
          shopPhoto3: workerData['shopPhoto3']?.toString() ?? '',
          shopName: workerData['shopName']?.toString() ?? '',
          shopDescription: workerData['shopDescription']?.toString() ?? '',
          shopAddress: workerData['shopAddress']?.toString() ?? '',
          shopCategory: category,
          area: _getAreaFromString(workerData['area']?.toString()),
          city: _getCityFromString(workerData['city']?.toString()),
          fullName: workerData['fullName']?.toString() ?? '',
          shopEmail: workerData['shopEmail']?.toString() ?? '',
          shopPhoneNumber: workerData['ownerPhone']?.toString() ?? '',
          isWorker: true,
          isService: true,
          createdAt:
              DateTime.tryParse(workerData['createdAt']?.toString() ?? '') ??
              DateTime.now(),
          userObjectId: workerData['userObjectId']?.toString() ?? '',
        );

        // Initialize repositories
        final workerRepository = WorkerRepositoryMock();
        final workerServiceRepository = WorkerServiceRepositoryMock();

        // Call update functions
        final workerResult = await workerRepository.updateWorker(
          worker: workerModel,
        );
        final serviceResult = await workerServiceRepository.updateWorkerService(
          workerService: workerServiceData,
        );

        // Handle results
        bool success = true;
        String errorMessage = '';

        workerResult.fold(
          (error) {
            success = false;
            errorMessage +=
                'Worker update failed: ${error.message} (${error.error?.details})\n';
          },
          (worker) {
            print('Worker updated successfully: ${worker.fullName}');
          },
        );

        serviceResult.fold(
          (error) {
            success = false;
            errorMessage +=
                'Worker service update failed: ${error.message} (${error.error?.details})\n';
          },
          (service) {
            print('Worker service updated successfully');
          },
        );

        if (success) {
          // Update is_worker status in shared preferences
          await CheckSharedPreference.setIsSignedIn(true);
          await CheckSharedPreference.storeUserData(
            userId: workerModel.userObjectId,
            phoneNumber: int.tryParse(workerModel.shopPhoneNumber) ?? 0,
            isWorker: true,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Worker registration completed successfully!'),
              backgroundColor: Color(0xFF33816C),
            ),
          );

          // Navigate to WorkerHomeScreen
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder:
                  (context) =>
                      WorkerHomeScreen(userId: workerModel.userObjectId),
            ),
            (Route<dynamic> route) => false,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration failed: $errorMessage'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<WorkerService> _buildWorkerServices(
    List<WorkerServiceSelectionData> selectedServices,
  ) {
    return selectedServices
        .map((serviceData) {
          final subServices =
              serviceData.subServices
                  .map((subServiceData) {
                    final details =
                        subServiceData.details
                            .where((detail) {
                              return detail.chargeController.text.isNotEmpty;
                            })
                            .map((detail) {
                              return ServiceDetail(
                                detail: detail.detailName,
                                charge:
                                    double.tryParse(
                                      detail.chargeController.text,
                                    ) ??
                                    0.0,
                                overCharge: double.tryParse(
                                  detail.overChargeController.text,
                                ),
                              );
                            })
                            .toList();

                    return SubService(
                      service: subServiceData.subServiceName,
                      details: details,
                    );
                  })
                  .where((subService) => subService.details.isNotEmpty)
                  .toList();

          return WorkerService(
            serviceName: serviceData.serviceName,
            subServices: subServices,
          );
        })
        .where((service) => service.subServices.isNotEmpty)
        .toList();
  }

  Future<void> _handleEditModeSubmit(
    WorkerServiceData workerServiceData,
  ) async {
    try {
      // Initialize repository and update
      final workerServiceRepository = WorkerServiceRepositoryMock();
      final serviceResult = await workerServiceRepository.updateWorkerService(
        workerService: workerServiceData,
      );

      serviceResult.fold(
        (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Update failed: ${error.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (updatedService) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Services updated successfully!'),
              backgroundColor: Color(0xFF33816C),
            ),
          );

          // Navigate back to worker home screen
          Navigator.pop(context);
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating services: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
