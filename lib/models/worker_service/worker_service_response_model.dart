import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_service_response_model.g.dart';

@JsonSerializable()
class ServiceDetail extends Equatable {
  @JsonKey(name: 'Detail')
  final String detail;
  
  @JsonKey(name: 'Charge')
  final double charge;
  
  @JsonKey(name: 'OverCharge')
  final double? overCharge;

  const ServiceDetail({
    required this.detail,
    required this.charge,
    this.overCharge,
  });

  factory ServiceDetail.fromJson(Map<String, dynamic> json) => 
    _$ServiceDetailFromJson(json);
  
  Map<String, dynamic> toJson() => _$ServiceDetailToJson(this);

  @override
  List<Object?> get props => [detail, charge, overCharge];

  /// Get total charge (base + over charge)
  double get totalCharge => charge + (overCharge ?? 0);

  ServiceDetail copyWith({
    String? detail,
    double? charge,
    double? overCharge,
  }) {
    return ServiceDetail(
      detail: detail ?? this.detail,
      charge: charge ?? this.charge,
      overCharge: overCharge ?? this.overCharge,
    );
  }
}

@JsonSerializable()
class SubService extends Equatable {
  @JsonKey(name: 'Service')
  final String service;
  
  @JsonKey(name: 'Details')
  final List<ServiceDetail> details;

  const SubService({
    required this.service,
    required this.details,
  });

  factory SubService.fromJson(Map<String, dynamic> json) => 
    _$SubServiceFromJson(json);
  
  Map<String, dynamic> toJson() => _$SubServiceToJson(this);

  @override
  List<Object?> get props => [service, details];

  SubService copyWith({
    String? service,
    List<ServiceDetail>? details,
  }) {
    return SubService(
      service: service ?? this.service,
      details: details ?? this.details,
    );
  }
}

@JsonSerializable()
class WorkerService extends Equatable {
  @JsonKey(name: 'ServiceName')
  final String serviceName;
  
  @JsonKey(name: 'SubServices')
  final List<SubService> subServices;

  const WorkerService({
    required this.serviceName,
    required this.subServices,
  });

  factory WorkerService.fromJson(Map<String, dynamic> json) => 
    _$WorkerServiceFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerServiceToJson(this);

  @override
  List<Object?> get props => [serviceName, subServices];

  WorkerService copyWith({
    String? serviceName,
    List<SubService>? subServices,
  }) {
    return WorkerService(
      serviceName: serviceName ?? this.serviceName,
      subServices: subServices ?? this.subServices,
    );
  }

  /// Get all details from all sub services
  List<ServiceDetail> getAllDetails() {
    return subServices.expand((subService) => subService.details).toList();
  }
}

@JsonSerializable()
class WorkerServiceData extends Equatable {
  @JsonKey(name: 'Category')
  final String category;
  
  @JsonKey(name: 'Services')
  final List<WorkerService> services;
  
  @JsonKey(name: 'isService')
  final bool isService;
  
  @JsonKey(name: 'UserObjectID')
  final String? userObjectId;
  
  @JsonKey(name: 'WorkerObjectID')
  final String? workerObjectId;

  const WorkerServiceData({
    required this.category,
    required this.services,
    required this.isService,
    this.userObjectId,
    this.workerObjectId,
  });

  factory WorkerServiceData.fromJson(Map<String, dynamic> json) => 
    _$WorkerServiceDataFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerServiceDataToJson(this);

  @override
  List<Object?> get props => [
    category,
    services,
    isService,
    userObjectId,
    workerObjectId,
  ];

  /// Create a copy of this WorkerServiceData with updated fields
  WorkerServiceData copyWith({
    String? category,
    List<WorkerService>? services,
    bool? isService,
    String? userObjectId,
    String? workerObjectId,
  }) {
    return WorkerServiceData(
      category: category ?? this.category,
      services: services ?? this.services,
      isService: isService ?? this.isService,
      userObjectId: userObjectId ?? this.userObjectId,
      workerObjectId: workerObjectId ?? this.workerObjectId,
    );
  }

  /// Get all service names
  List<String> getServiceNames() {
    return services.map((service) => service.serviceName).toList();
  }

  /// Get service by name
  WorkerService? getServiceByName(String serviceName) {
    try {
      return services.firstWhere(
        (service) => service.serviceName.toLowerCase() == serviceName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}

// Legacy ServiceItem class for backward compatibility
@JsonSerializable()
class ServiceItem extends Equatable {
  final String name;
  final double charge;
  final double overCharge;
  final int index;

  const ServiceItem({
    required this.name,
    required this.charge,
    required this.overCharge,
    required this.index,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) => 
    _$ServiceItemFromJson(json);
  
  Map<String, dynamic> toJson() => _$ServiceItemToJson(this);

  @override
  List<Object?> get props => [name, charge, overCharge, index];

  /// Get total charge (base + over charge)
  double get totalCharge => charge + overCharge;
}

@JsonSerializable()
class WorkerServiceResponseModel extends Equatable {
  final bool success;
  final WorkerServiceData? data;
  final String? message;

  const WorkerServiceResponseModel({
    required this.success,
    this.data,
    this.message,
  });

  factory WorkerServiceResponseModel.fromJson(Map<String, dynamic> json) {
    return WorkerServiceResponseModel(
      success: json['success'] as bool,
      data: json['data'] != null 
        ? WorkerServiceData.fromJson(json['data'] as Map<String, dynamic>)
        : null,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$WorkerServiceResponseModelToJson(this);

  @override
  List<Object?> get props => [success, data, message];

  // Helper getters
  bool get hasData => data != null;
  bool get hasServices => data?.isService ?? false;
  
  WorkerServiceResponseModel copyWith({
    bool? success,
    WorkerServiceData? data,
    String? message,
  }) {
    return WorkerServiceResponseModel(
      success: success ?? this.success,
      data: data ?? this.data,
      message: message ?? this.message,
    );
  }
} 