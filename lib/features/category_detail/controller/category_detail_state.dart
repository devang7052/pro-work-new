import 'package:equatable/equatable.dart';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart';
import '../../../models/worker_search/worker_search_response_model.dart';

class CategoryDetailState extends Equatable {
  final String categoryName;
  final List<WorkerModel> workers;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final int currentPage;
  final bool hasMorePages;
  final int totalCount;

  const CategoryDetailState({
    required this.categoryName,
    this.workers = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.currentPage = 1,
    this.hasMorePages = true,
    this.totalCount = 0,
  });

  CategoryDetailState copyWith({
    String? categoryName,
    List<WorkerModel>? workers,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    int? currentPage,
    bool? hasMorePages,
    int? totalCount,
  }) {
    return CategoryDetailState(
      categoryName: categoryName ?? this.categoryName,
      workers: workers ?? this.workers,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMorePages: hasMorePages ?? this.hasMorePages,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  // Helper getters
  bool get hasWorkers => workers.isNotEmpty;
  bool get hasError => errorMessage != null;
  bool get isEmpty => !isLoading && workers.isEmpty;
  bool get canLoadMore => hasMorePages && !isLoading && !isLoadingMore;

  @override
  List<Object?> get props => [
    categoryName,
    workers,
    isLoading,
    isLoadingMore,
    errorMessage,
    currentPage,
    hasMorePages,
    totalCount,
  ];
} 