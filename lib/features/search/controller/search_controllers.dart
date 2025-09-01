import 'dart:async';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart';

import '../../../models/worker_search/worker_search_request_model.dart';
import '../../../repository/worker/worker_repository.dart';
import '../../../utils/app_config.dart';

class SearchState {
  final List<WorkerModel> workers;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasError;
  final String? errorMessage;
  final int currentPage;
  final int? totalCount;
  final bool hasMore;

  SearchState({
    required this.workers,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasError,
    this.errorMessage,
    required this.currentPage,
    this.totalCount,
    required this.hasMore,
  });

  factory SearchState.initial() {
    return SearchState(
      workers: [],
      isLoading: false,
      isLoadingMore: false,
      hasError: false,
      currentPage: 1,
      hasMore: false,
    );
  }

  SearchState copyWith({
    List<WorkerModel>? workers,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasError,
    String? errorMessage,
    int? currentPage,
    int? totalCount,
    bool? hasMore,
  }) {
    return SearchState(
      workers: workers ?? this.workers,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class SearchControllers {
  final WorkerRepository _repository;
  final StreamController<SearchState> _stateController = StreamController<SearchState>.broadcast();
  
  SearchState _currentState = SearchState.initial();
  Timer? _debounceTimer;
  String _lastQuery = '';
  
  static const int _resultsPerPage = 10;
  static const Duration _searchDelay = Duration(milliseconds: 1000);

  SearchControllers() : _repository = AppConfig.createWorkerRepository();

  Stream<SearchState> get searchStateStream => _stateController.stream;
  SearchState get currentState => _currentState;

  void dispose() {
    _debounceTimer?.cancel();
    _stateController.close();
  }

  void searchWorkersWithDelay(String query) {
    _debounceTimer?.cancel();
    
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _debounceTimer = Timer(_searchDelay, () {
      if (query.trim() != _lastQuery) {
        searchWorkers(query.trim());
      }
    });
  }

  Future<void> searchWorkers(String query, {bool isLoadMore = false}) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _lastQuery = query.trim();
    final page = isLoadMore ? _currentState.currentPage + 1 : 1;

    if (isLoadMore) {
      _updateState(_currentState.copyWith(isLoadingMore: true));
    } else {
      _updateState(_currentState.copyWith(
        isLoading: true,
        hasError: false,
        errorMessage: null,
      ));
    }

    try {
      final request = WorkerSearchRequestModel(
        query: query.trim(),
        page: page,
        limit: _resultsPerPage,
      );

      final result = await _repository.searchWorkers(request: request);

      result.fold(
        (error) {
          _updateState(_currentState.copyWith(
            isLoading: false,
            isLoadingMore: false,
            hasError: true,
            errorMessage: error.message,
          ));
        },
        (response) {
          if (response.success && response.hasWorkers) {
            final newWorkers = response.workers!;
            final pagination = response.pagination;
            
            List<WorkerModel> allWorkers;
            if (isLoadMore) {
              allWorkers = [..._currentState.workers, ...newWorkers];
            } else {
              allWorkers = newWorkers;
            }

            _updateState(_currentState.copyWith(
              workers: allWorkers,
              isLoading: false,
              isLoadingMore: false,
              hasError: false,
              errorMessage: null,
              currentPage: page,
              totalCount: pagination?.totalCount,
              hasMore: pagination?.hasNext ?? false,
            ));
          } else {
            _updateState(_currentState.copyWith(
              workers: isLoadMore ? _currentState.workers : [],
              isLoading: false,
              isLoadingMore: false,
              hasError: false,
              errorMessage: null,
              currentPage: page,
              totalCount: 0,
              hasMore: false,
            ));
          }
        },
      );
    } catch (e) {
      _updateState(_currentState.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasError: true,
        errorMessage: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  Future<void> loadMoreResults() async {
    if (_currentState.isLoadingMore || 
        !_currentState.hasMore || 
        _lastQuery.isEmpty) {
      return;
    }

    await searchWorkers(_lastQuery, isLoadMore: true);
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _lastQuery = '';
    _updateState(SearchState.initial());
  }

  void _updateState(SearchState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }
} 