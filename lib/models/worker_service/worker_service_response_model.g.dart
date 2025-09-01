// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_service_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceDetail _$ServiceDetailFromJson(Map<String, dynamic> json) =>
    ServiceDetail(
      detail: json['Detail'] as String,
      charge: (json['Charge'] as num).toDouble(),
      overCharge: (json['OverCharge'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$ServiceDetailToJson(ServiceDetail instance) =>
    <String, dynamic>{
      'Detail': instance.detail,
      'Charge': instance.charge,
      'OverCharge': instance.overCharge,
    };

SubService _$SubServiceFromJson(Map<String, dynamic> json) => SubService(
  service: json['Service'] as String,
  details:
      (json['Details'] as List<dynamic>)
          .map((e) => ServiceDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$SubServiceToJson(SubService instance) =>
    <String, dynamic>{'Service': instance.service, 'Details': instance.details};

WorkerService _$WorkerServiceFromJson(Map<String, dynamic> json) =>
    WorkerService(
      serviceName: json['ServiceName'] as String,
      subServices:
          (json['SubServices'] as List<dynamic>)
              .map((e) => SubService.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$WorkerServiceToJson(WorkerService instance) =>
    <String, dynamic>{
      'ServiceName': instance.serviceName,
      'SubServices': instance.subServices,
    };

WorkerServiceData _$WorkerServiceDataFromJson(Map<String, dynamic> json) =>
    WorkerServiceData(
      category: json['Category'] as String,
      services:
          (json['Services'] as List<dynamic>)
              .map((e) => WorkerService.fromJson(e as Map<String, dynamic>))
              .toList(),
      isService: json['isService'] as bool,
      userObjectId: json['UserObjectID'] as String?,
      workerObjectId: json['WorkerObjectID'] as String?,
    );

Map<String, dynamic> _$WorkerServiceDataToJson(WorkerServiceData instance) =>
    <String, dynamic>{
      'Category': instance.category,
      'Services': instance.services,
      'isService': instance.isService,
      'UserObjectID': instance.userObjectId,
      'WorkerObjectID': instance.workerObjectId,
    };

ServiceItem _$ServiceItemFromJson(Map<String, dynamic> json) => ServiceItem(
  name: json['name'] as String,
  charge: (json['charge'] as num).toDouble(),
  overCharge: (json['overCharge'] as num).toDouble(),
  index: (json['index'] as num).toInt(),
);

Map<String, dynamic> _$ServiceItemToJson(ServiceItem instance) =>
    <String, dynamic>{
      'name': instance.name,
      'charge': instance.charge,
      'overCharge': instance.overCharge,
      'index': instance.index,
    };

WorkerServiceResponseModel _$WorkerServiceResponseModelFromJson(
  Map<String, dynamic> json,
) => WorkerServiceResponseModel(
  success: json['success'] as bool,
  data:
      json['data'] == null
          ? null
          : WorkerServiceData.fromJson(json['data'] as Map<String, dynamic>),
  message: json['message'] as String?,
);

Map<String, dynamic> _$WorkerServiceResponseModelToJson(
  WorkerServiceResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'data': instance.data,
  'message': instance.message,
};
