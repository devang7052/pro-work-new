import 'dart:async';
import '../../../repository/worker/worker_repository.dart';
import 'category_detail_state.dart';

class CategoryDetailController {
  final WorkerRepository _workerRepository;
  final StreamController<CategoryDetailState> _stateController = StreamController<CategoryDetailState>();
  
  CategoryDetailState _currentState;

  CategoryDetailController({
    required WorkerRepository workerRepository,
    required String categoryName,
  }) : _workerRepository = workerRepository,
       _currentState = CategoryDetailState(categoryName: categoryName);

  // Expose the state stream
  Stream<CategoryDetailState> get stateStream => _stateController.stream;
  
  // Get current state
  CategoryDetailState get currentState => _currentState;

  // Initialize and load first page
  Future<void> initialize() async {
    await loadWorkers(refresh: true);
  }

  // Load workers for the category
  Future<void> loadWorkers({bool refresh = false}) async {
    if (refresh) {
      _updateState(_currentState.copyWith(
        isLoading: true,
        errorMessage: null,
        currentPage: 1,
        workers: [],
        hasMorePages: true,
      ));
    } else {
      if (!_currentState.canLoadMore) return;
      
      _updateState(_currentState.copyWith(
        isLoadingMore: true,
        errorMessage: null,
      ));
    }

    final result = await _workerRepository.getWorkersByCategory(
      serviceType: _currentState.categoryName,
      page: refresh ? 1 : _currentState.currentPage + 1,
      limit: 10,
    );

    result.fold(
      (error) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          isLoadingMore: false,
          errorMessage: error.message,
        ));
      },
      (response) {
        if (response.success && response.hasWorkers) {
          final newWorkers = refresh 
            ? response.workers!
            : [..._currentState.workers, ...response.workers!];
          
          _updateState(_currentState.copyWith(
            isLoading: false,
            isLoadingMore: false,
            workers: newWorkers,
            currentPage: response.pagination?.currentPage ?? 1,
            hasMorePages: response.pagination?.hasNext ?? false,
            totalCount: response.pagination?.totalCount ?? 0,
            errorMessage: null,
          ));
        } else {
          _updateState(_currentState.copyWith(
            isLoading: false,
            isLoadingMore: false,
            errorMessage: response.message ?? 'Failed to load workers',
          ));
        }
      },
    );
  }

  // Load more workers (pagination)
  Future<void> loadMoreWorkers() async {
    if (_currentState.canLoadMore) {
      await loadWorkers(refresh: false);
    }
  }

  // Refresh workers
  Future<void> refreshWorkers() async {
    await loadWorkers(refresh: true);
  }

  // Search workers within current category
  Future<void> searchWorkersInCategory(String query) async {
    if (query.isEmpty) {
      await refreshWorkers();
      return;
    }

    _updateState(_currentState.copyWith(
      isLoading: true,
      errorMessage: null,
    ));

    // Filter current workers based on search query
    final filteredWorkers = _currentState.workers.where((worker) {
      final searchQuery = query.toLowerCase();
      return worker.shopName.toLowerCase().contains(searchQuery) ||
             worker.fullName.toLowerCase().contains(searchQuery) ||
             worker.shopDescription.toLowerCase().contains(searchQuery) ||
             worker.areas.toString().toLowerCase().contains(searchQuery);
    }).toList();

    _updateState(_currentState.copyWith(
      isLoading: false,
      workers: filteredWorkers,
      errorMessage: filteredWorkers.isEmpty ? 'No workers found matching "$query"' : null,
    ));
  }

  // Clear search and reload original data
  Future<void> clearSearch() async {
    await refreshWorkers();
  }

  // Update state and notify listeners
  void _updateState(CategoryDetailState newState) {
    _currentState = newState;
    _stateController.add(_currentState);
  }

  // Dispose resources
  void dispose() {
    _stateController.close();
  }
} 