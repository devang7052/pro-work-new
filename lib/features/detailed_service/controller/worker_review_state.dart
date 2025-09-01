import 'package:equatable/equatable.dart';
import '../../../models/worker_review/worker_review_response_model.dart';

class WorkerReviewState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final List<WorkerReviewModel> reviews;
  final PaginationInfo pagination;
  final ReviewStats? stats;
  final bool hasMorePages;
  final int currentPage;

  const WorkerReviewState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.reviews = const [],
    this.pagination = const PaginationInfo(),
    this.stats,
    this.hasMorePages = false,
    this.currentPage = 1,
  });

  WorkerReviewState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    List<WorkerReviewModel>? reviews,
    PaginationInfo? pagination,
    ReviewStats? stats,
    bool? hasMorePages,
    int? currentPage,
  }) {
    return WorkerReviewState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      reviews: reviews ?? this.reviews,
      pagination: pagination ?? this.pagination,
      stats: stats ?? this.stats,
      hasMorePages: hasMorePages ?? this.hasMorePages,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  // Helper getters
  bool get hasData => reviews.isNotEmpty;
  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;
  bool get isEmpty => !isLoading && !hasError && reviews.isEmpty;
  bool get canLoadMore => hasMorePages && !isLoading;
  
  String get averageRatingText => stats?.formattedRating ?? '0.0';
  int get totalReviewsCount => stats?.totalReviews ?? reviews.length;

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    errorMessage,
    reviews,
    pagination,
    stats,
    hasMorePages,
    currentPage,
  ];
} 