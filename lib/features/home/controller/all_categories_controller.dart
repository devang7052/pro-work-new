import 'dart:async';
import 'package:flutter/material.dart';
import '../../../repository/worker/worker_repository.dart';
import '../../../models/worker_search/worker_count_response_model.dart';

class CategoryData {
  final String name;
  final String imagePath;
  final String description;
  final int workerCount;

  const CategoryData({
    required this.name,
    required this.imagePath,
    required this.description,
    required this.workerCount,
  });

  CategoryData copyWith({
    String? name,
    String? imagePath,
    String? description,
    int? workerCount,
  }) {
    return CategoryData(
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      workerCount: workerCount ?? this.workerCount,
    );
  }
}

class AllCategoriesState {
  final List<CategoryData> categories;
  final List<CategoryData> filteredCategories;
  final bool isLoading;
  final String searchQuery;
  final String? errorMessage;
  final bool isDataCached;

  const AllCategoriesState({
    required this.categories,
    required this.filteredCategories,
    this.isLoading = false,
    this.searchQuery = '',
    this.errorMessage,
    required this.isDataCached,
  });

  AllCategoriesState copyWith({
    List<CategoryData>? categories,
    List<CategoryData>? filteredCategories,
    bool? isLoading,
    String? searchQuery,
    String? errorMessage,
    bool? isDataCached,
  }) {
    return AllCategoriesState(
      categories: categories ?? this.categories,
      filteredCategories: filteredCategories ?? this.filteredCategories,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
      isDataCached: isDataCached ?? this.isDataCached,
    );
  }
}

class AllCategoriesController {
  final WorkerRepository _workerRepository;
  late StreamController<AllCategoriesState> _stateController;
  late AllCategoriesState _currentState;

  // Local cache to store worker counts
  static Map<String, int> _cachedWorkerCounts = {};
  static bool _isCacheInitialized = false;

  AllCategoriesController({required WorkerRepository workerRepository})
      : _workerRepository = workerRepository {
    _stateController = StreamController<AllCategoriesState>.broadcast();
    _initializeState();
  }

  Stream<AllCategoriesState> get stateStream => _stateController.stream;
  AllCategoriesState get currentState => _currentState;

  void _initializeState() {
    final initialCategories = _getInitialCategories();
    
    if (_isCacheInitialized && _cachedWorkerCounts.isNotEmpty) {
      // Load from cache
      final cachedCategories = _loadCategoriesFromCache(initialCategories);
      _currentState = AllCategoriesState(
        categories: cachedCategories,
        filteredCategories: cachedCategories,
        isDataCached: true,
      );
    } else {
      // No cache available, start with initial categories
      _currentState = AllCategoriesState(
        categories: initialCategories,
        filteredCategories: initialCategories,
        isDataCached: false,
      );
      _loadWorkerCounts();
    }
    
    _stateController.add(_currentState);
  }

  List<CategoryData> _getInitialCategories() {
    return [
      const CategoryData(
        name: 'Beautician',
        imagePath: 'assets/images/beautician1.png',
        description: 'A skilled beautician enhances your natural beauty through personalized skincare, hair, and makeup services.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'Carpenter',
        imagePath: 'assets/images/carpenter_cat.jpg',
        description: 'Skilled carpenter crafting custom woodwork, quality furniture, and home improvements with precision.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'Electrician',
        imagePath: 'assets/images/electrician_cat.jpg',
        description: 'Reliable electrician delivering expert installations, repairs, and safe, efficient electrical solutions.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'House Help',
        imagePath: 'assets/images/househelp_cat.jpg',
        description: 'Dependable house helper for cleaning, organizing, and home support.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'Plumber',
        imagePath: 'assets/images/plumber_cat.jpg',
        description: 'Skilled plumber providing reliable repairs, installations, and lasting solutions.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'Priest',
        imagePath: 'assets/images/priest_cat.jpg',
        description: 'Compassionate priest offering spiritual guidance, meaningful services, and support.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'Tutor',
        imagePath: 'assets/images/tutor_cat.jpg',
        description: 'Dedicated tutor providing personalized lessons and academic support across subjects.',
        workerCount: 0,
      ),
      const CategoryData(
        name: 'Painter',
        imagePath: 'assets/images/painter.jpg',
        description: 'Professional house painter offering precise, vibrant, and flawless results.',
        workerCount: 0,
      ),
    ];
  }

  // Load categories with cached worker counts
  List<CategoryData> _loadCategoriesFromCache(List<CategoryData> initialCategories) {
    return initialCategories.map((category) {
      final cachedCount = _cachedWorkerCounts[category.name] ?? 0;
      return category.copyWith(workerCount: cachedCount);
    }).toList();
  }

  // Update cache with worker counts
  void _updateCache(List<CategoryData> categories) {
    for (final category in categories) {
      _cachedWorkerCounts[category.name] = category.workerCount;
    }
    _isCacheInitialized = true;
  }

  Future<void> _loadWorkerCounts() async {
    _updateState(_currentState.copyWith(isLoading: true));

    try {
      final List<CategoryData> updatedCategories = [];
      
      for (final category in _currentState.categories) {
        final result = await _workerRepository.getWorkerCountByCategory(
          category: category.name,
        );
        
        result.fold(
          (error) {
            // If error, keep the original category with 0 count
            updatedCategories.add(category);
          },
          (response) {
            updatedCategories.add(
              category.copyWith(workerCount: response.data.count),
            );
          },
        );
      }

      final newState = _currentState.copyWith(
        categories: updatedCategories,
        filteredCategories: _filterCategories(updatedCategories, _currentState.searchQuery),
        isLoading: false,
        errorMessage: null,
        isDataCached: false,
      );

      _updateState(newState);
      _updateCache(updatedCategories);
    } catch (e) {
      _updateState(_currentState.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load worker counts',
      ));
    }
  }

  void updateSearchQuery(String query) {
    final filteredCategories = _filterCategories(_currentState.categories, query);
    _updateState(_currentState.copyWith(
      searchQuery: query,
      filteredCategories: filteredCategories,
    ));
  }

  List<CategoryData> _filterCategories(List<CategoryData> categories, String query) {
    if (query.isEmpty) {
      return categories;
    }
    
    return categories.where((category) {
      return category.name.toLowerCase().contains(query.toLowerCase()) ||
             category.description.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  void _updateState(AllCategoriesState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  // Method to refresh worker counts (clears cache and reloads)
  Future<void> refreshWorkerCounts() async {
    _cachedWorkerCounts.clear();
    _isCacheInitialized = false;
    _loadWorkerCounts();
  }

  // Static method to clear cache (useful when app restarts or data becomes stale)
  static void clearCache() {
    _cachedWorkerCounts.clear();
    _isCacheInitialized = false;
  }

  void dispose() {
    _stateController.close();
  }
} 