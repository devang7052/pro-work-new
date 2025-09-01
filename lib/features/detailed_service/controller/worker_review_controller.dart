import 'dart:async';
import 'package:dartz/dartz.dart';
import '../../../models/worker_review/worker_review_request_model.dart';
import '../../../models/worker_review/worker_review_response_model.dart';
import '../../../models/authentication/error_model.dart';
import '../../../repository/worker_review/worker_review_repository.dart';
import '../../../utils/app_config.dart';
import 'worker_review_state.dart';

class WorkerReviewController {
  final WorkerReviewRepository _repository;
  final String workerId;
  
  // Stream controller for state management
  final StreamController<WorkerReviewState> _stateController = StreamController<WorkerReviewState>.broadcast();
  
  // Current state
  WorkerReviewState _currentState = const WorkerReviewState();

  WorkerReviewController({
    required this.workerId,
    WorkerReviewRepository? repository,
  }) : _repository = repository ?? AppConfig.createWorkerReviewRepository();

  // Getters
  Stream<WorkerReviewState> get stateStream => _stateController.stream;
  WorkerReviewState get currentState => _currentState;

  // Initialize the controller
  void initialize() {
    loadReviews();
  }

  // Dispose resources
  void dispose() {
    _stateController.close();
  }

  // Private method to emit new state
  void _emitState(WorkerReviewState newState) {
    _currentState = newState;
    if (!_stateController.isClosed) {
      _stateController.add(newState);
    }
  }

  // Load reviews (first page or refresh)
  Future<void> loadReviews({bool refresh = false}) async {
    if (_currentState.isLoading && !refresh) return;

    _emitState(_currentState.copyWith(
      isLoading: true,
      errorMessage: null,
    ));

    final request = WorkerReviewFetchRequestModel(
      workerObjectID: workerId,
      page: 1,
      limit: 10,
    );

    final result = await _repository.getWorkerReviews(request: request);

    result.fold(
      (error) => _handleFetchError(error),
      (response) => _handleFetchSuccess(response, refresh: refresh),
    );
  }

  // Load more reviews (pagination)
  Future<void> loadMoreReviews() async {
    if (!_currentState.canLoadMore) return;

    final nextPage = _currentState.currentPage + 1;
    
    _emitState(_currentState.copyWith(isLoading: true));

    final request = WorkerReviewFetchRequestModel(
      workerObjectID: workerId,
      page: nextPage,
      limit: 10,
    );

    final result = await _repository.getWorkerReviews(request: request);

    result.fold(
      (error) => _handleFetchError(error),
      (response) => _handleLoadMoreSuccess(response, nextPage),
    );
  }

  // Submit a new review
  Future<bool> submitReview({
    required String userId,
    required int starRating,
    required String textReview,
  }) async {
    if (_currentState.isSubmitting) return false;

    _emitState(_currentState.copyWith(
      isSubmitting: true,
      errorMessage: null,
    ));

    final request = WorkerReviewSubmitRequestModel(
      starRating: starRating,
      textReview: textReview,
      userObjectID: userId,
      workerObjectID: workerId,
    );

    final result = await _repository.submitWorkerReview(request: request);

    return result.fold(
      (error) => _handleSubmitError(error),
      (response) => _handleSubmitSuccess(response),
    );
  }

  // Handle fetch error
  void _handleFetchError(ErrorResponseModel error) {
    _emitState(_currentState.copyWith(
      isLoading: false,
      errorMessage: error.message,
    ));
  }

  // Handle fetch success
  void _handleFetchSuccess(WorkerReviewFetchResponseModel response, {bool refresh = false}) {
    _emitState(_currentState.copyWith(
      isLoading: false,
      errorMessage: null,
      reviews: response.reviews,
      pagination: response.pagination,
      stats: response.stats,
      hasMorePages: response.hasMorePages,
      currentPage: response.pagination.currentPage,
    ));
  }

  // Handle load more success
  void _handleLoadMoreSuccess(WorkerReviewFetchResponseModel response, int page) {
    final updatedReviews = List<WorkerReviewModel>.from(_currentState.reviews)
      ..addAll(response.reviews);

    _emitState(_currentState.copyWith(
      isLoading: false,
      errorMessage: null,
      reviews: updatedReviews,
      pagination: response.pagination,
      stats: response.stats,
      hasMorePages: response.hasMorePages,
      currentPage: page,
    ));
  }

  // Handle submit error
  bool _handleSubmitError(ErrorResponseModel error) {
    _emitState(_currentState.copyWith(
      isSubmitting: false,
      errorMessage: error.message,
    ));
    return false;
  }

  // Handle submit success
  bool _handleSubmitSuccess(WorkerReviewSubmitResponseModel response) {
    _emitState(_currentState.copyWith(
      isSubmitting: false,
      errorMessage: null,
    ));
    
    // Refresh reviews to show the new review
    loadReviews(refresh: true);
    
    return true;
  }

  // Refresh reviews
  Future<void> refreshReviews() async {
    await loadReviews(refresh: true);
  }

  // Clear error
  void clearError() {
    if (_currentState.hasError) {
      _emitState(_currentState.copyWith(errorMessage: null));
    }
  }

  // Get review stats
  ReviewStats? get reviewStats => _currentState.stats;
  
  // Check if worker has reviews
  bool get hasReviews => _currentState.hasData;
  
  // Get total reviews count
  int get totalReviews => _currentState.totalReviewsCount;
  
  // Get average rating
  double get averageRating => _currentState.stats?.averageRating ?? 0.0;
} 