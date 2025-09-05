import 'dart:async';
import '../../../repository/worker_service/worker_service_repository.dart';
import '../../../models/worker_service/worker_service_response_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/category_helper.dart';
import 'detailed_service_state.dart';

/// Controller for detailed service screen
class DetailedServiceController {
  late final WorkerServiceRepository _workerServiceRepository;
  late final StreamController<DetailedServiceState> _stateController;

  // Current state
  DetailedServiceState _currentState;

  DetailedServiceController({
    required String workerId,
    required String categoryName,
    required String workerName,
  }) : _currentState = DetailedServiceState(
         workerId: workerId,
         categoryName: categoryName,
         workerName: workerName,
       ) {
    _stateController = StreamController<DetailedServiceState>.broadcast();
    _workerServiceRepository = AppConfig.createWorkerServiceRepository();
  }

  // Getters
  Stream<DetailedServiceState> get stateStream => _stateController.stream;
  DetailedServiceState get currentState => _currentState;

  /// Initialize the controller and load service data
  Future<void> initialize() async {
    await loadServiceData();
  }

  /// Load worker service data with category information
  Future<void> loadServiceData() async {
    _updateState(_currentState.copyWith(isLoading: true, hasError: false));

    try {
      // Step 1: Get category information from CategoryHelper
      final categoryInfo = CategoryHelper.getCategoryInfoByString(
        _currentState.categoryName,
      );
      if (categoryInfo == null) {
        _updateState(
          _currentState.copyWith(
            isLoading: false,
            hasError: true,
            errorMessage: 'Invalid category: ${_currentState.categoryName}',
          ),
        );
        return;
      }

      // Step 2: Get pricing information from WorkerServiceRepository
      final pricingResult = await _workerServiceRepository
          .getWorkerServicesByWorkerId(workerId: _currentState.workerId);

      pricingResult.fold(
        (error) {
          _updateState(
            _currentState.copyWith(
              isLoading: false,
              hasError: true,
              errorMessage: error.message,
            ),
          );
        },
        (workerServiceResponse) {
          if (!workerServiceResponse.success ||
              workerServiceResponse.data == null) {
            _updateState(
              _currentState.copyWith(
                isLoading: false,
                hasError: true,
                errorMessage: 'Worker services not found',
              ),
            );
            return;
          }

          // Step 3: Filter worker services to only include those from the worker's category
          final filteredWorkerServices = _filterWorkerServicesByCategory(
            workerServiceResponse.data!,
            _currentState.categoryName,
          );

          // Step 4: Combine category info with filtered pricing data
          final combinedServices = _combineServiceData(
            categoryInfo,
            filteredWorkerServices,
          );

          _updateState(
            _currentState.copyWith(
              isLoading: false,
              hasError: false,
              categoryInfo: categoryInfo,
              workerServiceData: filteredWorkerServices,
              services: combinedServices,
            ),
          );
        },
      );
    } catch (e) {
      _updateState(
        _currentState.copyWith(
          isLoading: false,
          hasError: true,
          errorMessage: 'Failed to load service data: ${e.toString()}',
        ),
      );
    }
  }

  /// Combine category service information with pricing data
  /// Only include services and subservices that have pricing data from repository
  List<DetailedServiceItem> _combineServiceData(
    CategoryInfo categoryInfo,
    WorkerServiceData workerServiceData,
  ) {
    final List<DetailedServiceItem> combinedServices = [];

    // Map each category service with its corresponding worker service
    for (int i = 0; i < categoryInfo.services.length; i++) {
      final categoryService = categoryInfo.services[i];

      // Try to find matching worker service by name
      final workerService = workerServiceData.getServiceByName(
        categoryService.serviceName,
      );

      // Only include services that have pricing data (workerService is not null)
      if (workerService != null) {
        // Filter subservices to only include those with pricing details
        final filteredSubServices = _filterSubServicesWithPricing(
          categoryService,
          workerService,
        );

        // Only include the service if it has at least one subservice with pricing
        if (filteredSubServices.isNotEmpty) {
          // Create a new ServiceInfo with only the filtered subservices
          final filteredServiceInfo = categoryService.copyWith(
            subServices: filteredSubServices,
          );

          combinedServices.add(
            DetailedServiceItem(
              serviceInfo: filteredServiceInfo,
              workerService: workerService,
              workerId: _currentState.workerId,
            ),
          );
        }
      }
    }

    return combinedServices;
  }

  /// Filter worker services to only include those from the specified category
  WorkerServiceData _filterWorkerServicesByCategory(
    WorkerServiceData workerServiceData,
    String categoryName,
  ) {
    // If the worker service data already matches the category, return as is
    if (workerServiceData.category.toLowerCase() ==
        categoryName.toLowerCase()) {
      return workerServiceData;
    }

    // If categories don't match, return empty data (no services to show)
    return WorkerServiceData(
      category: categoryName,
      services: [],
      isService: false,
      userObjectId: workerServiceData.userObjectId,
      workerObjectId: workerServiceData.workerObjectId,
    );
  }

  /// Filter subservices to only include those that have pricing details
  List<SubServiceInfo> _filterSubServicesWithPricing(
    ServiceInfo categoryService,
    WorkerService workerService,
  ) {
    final List<SubServiceInfo> filteredSubServices = [];

    for (final categorySubService in categoryService.subServices) {
      // Check if this subservice exists in worker pricing data
      final workerSubService = workerService.subServices.firstWhere(
        (ws) =>
            ws.service.toLowerCase() ==
            categorySubService.service.toLowerCase(),
        orElse: () => SubService(service: '', details: []),
      );

      // Only include subservice if it has pricing details
      if (workerSubService.details.isNotEmpty) {
        filteredSubServices.add(categorySubService);
      }
    }

    return filteredSubServices;
  }

  /// Update selected sub service for a given service
  void updateSelectedSubService(int serviceIndex, int subServiceIndex) {
    if (serviceIndex < 0 || serviceIndex >= _currentState.services.length)
      return;

    final updatedServices = List<DetailedServiceItem>.from(
      _currentState.services,
    );
    updatedServices[serviceIndex] = updatedServices[serviceIndex].copyWith(
      selectedSubServiceIndex: subServiceIndex,
      selectedDetailIndex: 0, // Reset detail index when changing sub service
    );

    _updateState(_currentState.copyWith(services: updatedServices));
  }

  /// Update selected detail for a given service
  void updateSelectedDetail(int serviceIndex, int detailIndex) {
    if (serviceIndex < 0 || serviceIndex >= _currentState.services.length)
      return;

    final updatedServices = List<DetailedServiceItem>.from(
      _currentState.services,
    );
    updatedServices[serviceIndex] = updatedServices[serviceIndex].copyWith(
      selectedDetailIndex: detailIndex,
    );

    _updateState(_currentState.copyWith(services: updatedServices));
  }

  /// Refresh service data
  Future<void> refreshServiceData() async {
    await loadServiceData();
  }

  /// Update state and notify listeners
  void _updateState(DetailedServiceState newState) {
    _currentState = newState;
    if (!_stateController.isClosed) {
      _stateController.add(_currentState);
    }
  }

  /// Get formatted price for a service
  String getFormattedPrice(double basePrice, double overCharge) {
    return '₹${basePrice.toStringAsFixed(0)} + ₹${overCharge.toStringAsFixed(0)} (overtime)';
  }

  /// Get total price for a service
  String getFormattedTotalPrice(double totalPrice) {
    return '₹${totalPrice.toStringAsFixed(0)}';
  }

  /// Check if category is valid
  bool isValidCategory(String categoryName) {
    return CategoryHelper.isValidCategory(categoryName);
  }

  /// Get category information
  CategoryInfo? getCategoryInfo(String categoryName) {
    return CategoryHelper.getCategoryInfoByString(categoryName);
  }

  /// Dispose resources
  void dispose() {
    _stateController.close();
  }
}
