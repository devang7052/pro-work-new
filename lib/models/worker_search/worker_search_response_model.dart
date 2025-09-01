import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';
import '../worker_model/worker_model.dart';

part 'worker_search_response_model.g.dart';

@JsonSerializable()
class WorkerSearchResponseModel extends Equatable {
  final bool success;
  final List<WorkerModel>? workers;
  final PaginationData? pagination;
  final String? message;

  const WorkerSearchResponseModel({
    required this.success,
    this.workers,
    this.pagination,
    this.message,
  });

  factory WorkerSearchResponseModel.fromJson(Map<String, dynamic> json) {
    return WorkerSearchResponseModel(
      success: json['success'] as bool? ?? false,
      workers: json['data'] != null 
        ? (json['data']['workers'] as List?)?.map((item) => WorkerModel.fromJson(item as Map<String, dynamic>)).toList()
        : null,
      pagination: json['data'] != null && json['data']['pagination'] != null
        ? PaginationData.fromJson(json['data']['pagination'] as Map<String, dynamic>)
        : null,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$WorkerSearchResponseModelToJson(this);

  @override
  List<Object?> get props => [success, workers, pagination, message];

  bool get hasWorkers => workers != null && workers!.isNotEmpty;
  
  WorkerSearchResponseModel copyWith({
    bool? success,
    List<WorkerModel>? workers,
    PaginationData? pagination,
    String? message,
  }) {
    return WorkerSearchResponseModel(
      success: success ?? this.success,
      workers: workers ?? this.workers,
      pagination: pagination ?? this.pagination,
      message: message ?? this.message,
    );
  }
}


@JsonSerializable()
class PaginationData extends Equatable {
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int limit;
  final bool hasNext;
  final bool hasPrev;

  const PaginationData({
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.limit,
    required this.hasNext,
    required this.hasPrev,
  });

  factory PaginationData.fromJson(Map<String, dynamic> json) => _$PaginationDataFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationDataToJson(this);

  @override
  List<Object?> get props => [currentPage, totalPages, totalCount, limit, hasNext, hasPrev];
} 