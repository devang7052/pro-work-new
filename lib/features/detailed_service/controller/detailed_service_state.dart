import 'package:equatable/equatable.dart';
import '../../../utils/category_helper.dart';
import '../../../models/worker_service/worker_service_response_model.dart';

/// Combined service item that includes category service info with pricing
class DetailedServiceItem extends Equatable {
  final ServiceInfo serviceInfo;
  final WorkerService? workerService;
  final String workerId;
  final int selectedSubServiceIndex;
  final int selectedDetailIndex;

  const DetailedServiceItem({
    required this.serviceInfo,
    this.workerService,
    required this.workerId,
    this.selectedSubServiceIndex = 0,
    this.selectedDetailIndex = 0,
  });

  @override
  List<Object?> get props => [
    serviceInfo,
    workerService,
    workerId,
    selectedSubServiceIndex,
    selectedDetailIndex,
  ];

  /// Get service display name
  String get displayName => serviceInfo.serviceName;

  /// Get currently selected sub service
  SubServiceInfo? get currentSubService {
    if (serviceInfo.subServices.isEmpty ||
        selectedSubServiceIndex >= serviceInfo.subServices.length) {
      return null;
    }
    return serviceInfo.subServices[selectedSubServiceIndex];
  }

  /// Get currently selected detail
  ServiceDetailInfo? get currentDetail {
    final subService = currentSubService;
    if (subService == null ||
        subService.details.isEmpty ||
        selectedDetailIndex >= subService.details.length) {
      return null;
    }
    return subService.details[selectedDetailIndex];
  }

  /// Get current detail description
  String get description => currentDetail?.detailsDescription ?? '';

  /// Get current detail image URL
  String get imageUrl => currentDetail?.detailsImage1 ?? '';

  /// Get base price from worker service (0 if no pricing info)
  double get basePrice {
    if (workerService == null) return 0.0;

    final details = workerService!.getAllDetails();
    if (details.isEmpty || selectedDetailIndex >= details.length) return 0.0;

    return details[selectedDetailIndex].charge;
  }

  /// Get overtime charge from worker service (0 if no pricing info)
  double get overtimeCharge {
    if (workerService == null) return 0.0;

    final details = workerService!.getAllDetails();
    if (details.isEmpty || selectedDetailIndex >= details.length) return 0.0;

    return details[selectedDetailIndex].overCharge ?? 0.0;
  }

  /// Get total price
  double get totalPrice => basePrice + overtimeCharge;

  /// Get formatted pricing information
  String get formattedPrice =>
      '₹${basePrice.toStringAsFixed(0)} + ₹${overtimeCharge.toStringAsFixed(0)} (overtime)';

  /// Get total price formatted
  String get formattedTotalPrice => '₹${totalPrice.toStringAsFixed(0)}';

  /// Check if pricing is available
  bool get hasPricing => workerService != null;

  /// Get all available sub services
  List<SubServiceInfo> get subServices => serviceInfo.subServices;

  /// Get all available details for current sub service
  List<ServiceDetailInfo> get availableDetails =>
      currentSubService?.details ?? [];

  DetailedServiceItem copyWith({
    ServiceInfo? serviceInfo,
    WorkerService? workerService,
    String? workerId,
    int? selectedSubServiceIndex,
    int? selectedDetailIndex,
  }) {
    return DetailedServiceItem(
      serviceInfo: serviceInfo ?? this.serviceInfo,
      workerService: workerService ?? this.workerService,
      workerId: workerId ?? this.workerId,
      selectedSubServiceIndex:
          selectedSubServiceIndex ?? this.selectedSubServiceIndex,
      selectedDetailIndex: selectedDetailIndex ?? this.selectedDetailIndex,
    );
  }
}

/// State class for detailed service screen
class DetailedServiceState extends Equatable {
  final bool isLoading;
  final bool hasError;
  final String? errorMessage;
  final CategoryInfo? categoryInfo;
  final WorkerServiceData? workerServiceData;
  final List<DetailedServiceItem> services;
  final String workerId;
  final String categoryName;
  final String workerName;

  const DetailedServiceState({
    this.isLoading = false,
    this.hasError = false,
    this.errorMessage,
    this.categoryInfo,
    this.workerServiceData,
    this.services = const [],
    required this.workerId,
    required this.categoryName,
    required this.workerName,
  });

  @override
  List<Object?> get props => [
    isLoading,
    hasError,
    errorMessage,
    categoryInfo,
    workerServiceData,
    services,
    workerId,
    categoryName,
    workerName,
  ];

  // Helper getters
  bool get hasData =>
      categoryInfo != null && workerServiceData != null && hasServices;
  bool get hasServices => services.isNotEmpty;
  double get totalEstimatedCost =>
      services.fold(0.0, (sum, service) => sum + service.totalPrice);

  // Category information
  String get categoryDisplayName => categoryInfo?.displayName ?? categoryName;
  String get categoryDescription {
    if (categoryInfo?.services.isNotEmpty ?? false) {
      return 'Professional ${categoryDisplayName} services with years of experience. Quality service guaranteed.';
    }
    return '';
  }

  DetailedServiceState copyWith({
    bool? isLoading,
    bool? hasError,
    String? errorMessage,
    CategoryInfo? categoryInfo,
    WorkerServiceData? workerServiceData,
    List<DetailedServiceItem>? services,
    String? workerId,
    String? categoryName,
    String? workerName,
  }) {
    return DetailedServiceState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      categoryInfo: categoryInfo ?? this.categoryInfo,
      workerServiceData: workerServiceData ?? this.workerServiceData,
      services: services ?? this.services,
      workerId: workerId ?? this.workerId,
      categoryName: categoryName ?? this.categoryName,
      workerName: workerName ?? this.workerName,
    );
  }

  // Factory constructors for common states
  factory DetailedServiceState.loading({
    required String workerId,
    required String categoryName,
    required String workerName,
  }) {
    return DetailedServiceState(
      isLoading: true,
      workerId: workerId,
      categoryName: categoryName,
      workerName: workerName,
    );
  }

  factory DetailedServiceState.error({
    required String errorMessage,
    required String workerId,
    required String categoryName,
    required String workerName,
  }) {
    return DetailedServiceState(
      hasError: true,
      errorMessage: errorMessage,
      workerId: workerId,
      categoryName: categoryName,
      workerName: workerName,
    );
  }

  factory DetailedServiceState.success({
    required CategoryInfo categoryInfo,
    required WorkerServiceData workerServiceData,
    required List<DetailedServiceItem> services,
    required String workerId,
    required String categoryName,
    required String workerName,
  }) {
    return DetailedServiceState(
      categoryInfo: categoryInfo,
      workerServiceData: workerServiceData,
      services: services,
      workerId: workerId,
      categoryName: categoryName,
      workerName: workerName,
    );
  }
}
