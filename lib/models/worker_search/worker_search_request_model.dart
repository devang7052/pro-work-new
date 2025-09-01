import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_search_request_model.g.dart';

@JsonSerializable()
class WorkerSearchRequestModel extends Equatable {
  final String? query;           // Search query for shop name, category, etc.
  final int page;               // Page number for pagination
  final int limit;              // Number of results per page (default 5)

  const WorkerSearchRequestModel({
    this.query,
    this.page = 1,
    this.limit = 5,
  });

  factory WorkerSearchRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WorkerSearchRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WorkerSearchRequestModelToJson(this);

  // Convert to query parameters for GET request
  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    
    if (query != null && query!.isNotEmpty) {
      params['query'] = query;
    }
    
    return params;
  }

  @override
  List<Object?> get props => [query, page, limit];

  WorkerSearchRequestModel copyWith({
    String? query,
    int? page,
    int? limit,
  }) {
    return WorkerSearchRequestModel(
      query: query ?? this.query,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
} 