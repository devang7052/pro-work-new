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
      final categoryInfo = CategoryHelper.getCategoryInfoByString(_currentState.categoryName);
      if (categoryInfo == null) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          hasError: true,
          errorMessage: 'Invalid category: ${_currentState.categoryName}',
        ));
        return;
      }

      // Step 2: Get pricing information from WorkerServiceRepository
      final pricingResult = await _workerServiceRepository.getWorkerServicesByWorkerId(
        workerId: _currentState.workerId,
      );

      pricingResult.fold(
        (error) {
          _updateState(_currentState.copyWith(
            isLoading: false,
            hasError: true,
            errorMessage: error.message,
          ));
        },
        (workerServiceResponse) {
          if (!workerServiceResponse.success || workerServiceResponse.data == null) {
            _updateState(_currentState.copyWith(
              isLoading: false,
              hasError: true,
              errorMessage: 'Worker services not found',
            ));
            return;
          }

          // Step 3: Combine category info with pricing data
          final combinedServices = _combineServiceData(
            categoryInfo, 
            workerServiceResponse.data!
          );

          _updateState(_currentState.copyWith(
            isLoading: false,
            hasError: false,
            categoryInfo: categoryInfo,
            workerServiceData: workerServiceResponse.data,
            services: combinedServices,
          ));
        },
      );
    } catch (e) {
      _updateState(_currentState.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: 'Failed to load service data: ${e.toString()}',
      ));
    }
  }

  /// Combine category service information with pricing data
  List<DetailedServiceItem> _combineServiceData(
    CategoryInfo categoryInfo, 
    WorkerServiceData workerServiceData
  ) {
    final List<DetailedServiceItem> combinedServices = [];

    // Map each category service with its corresponding worker service
    for (int i = 0; i < categoryInfo.services.length; i++) {
      final categoryService = categoryInfo.services[i];
      
      // Try to find matching worker service by name
      final workerService = workerServiceData.getServiceByName(categoryService.serviceName);
      
      // Include all services from category, even if no pricing is available
      combinedServices.add(DetailedServiceItem(
        serviceInfo: categoryService,
        workerService: workerService,
        workerId: _currentState.workerId,
      ));
    }

    return combinedServices;
  }

  /// Update selected sub service for a given service
  void updateSelectedSubService(int serviceIndex, int subServiceIndex) {
    if (serviceIndex < 0 || serviceIndex >= _currentState.services.length) return;
    
    final updatedServices = List<DetailedServiceItem>.from(_currentState.services);
    updatedServices[serviceIndex] = updatedServices[serviceIndex].copyWith(
      selectedSubServiceIndex: subServiceIndex,
      selectedDetailIndex: 0, // Reset detail index when changing sub service
    );
    
    _updateState(_currentState.copyWith(services: updatedServices));
  }

  /// Update selected detail for a given service
  void updateSelectedDetail(int serviceIndex, int detailIndex) {
    if (serviceIndex < 0 || serviceIndex >= _currentState.services.length) return;
    
    final updatedServices = List<DetailedServiceItem>.from(_currentState.services);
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