import 'dart:async';
import '../../../models/user_booking/user_booking_request_model.dart';
import '../../../models/user_booking/user_booking_response_model.dart';
import '../../../repository/user_booking/user_booking_repository.dart';
import '../../../utils/app_config.dart';
import '../../../utils/checksharedprefrence.dart';

class PreviousBookingsState {
  final List<UserBookingData> bookings;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final int currentPage;
  final bool hasMore;
  final PaginationMetadata? pagination;
  final bool isDataCached;

  PreviousBookingsState({
    required this.bookings,
    required this.isLoading,
    required this.isLoadingMore,
    this.errorMessage,
    required this.currentPage,
    required this.hasMore,
    this.pagination,
    required this.isDataCached,
  });

  factory PreviousBookingsState.initial() {
    return PreviousBookingsState(
      bookings: [],
      isLoading: false,
      isLoadingMore: false,
      currentPage: 1,
      hasMore: false,
      isDataCached: false,
    );
  }

  PreviousBookingsState copyWith({
    List<UserBookingData>? bookings,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    int? currentPage,
    bool? hasMore,
    PaginationMetadata? pagination,
    bool? isDataCached,
  }) {
    return PreviousBookingsState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      pagination: pagination ?? this.pagination,
      isDataCached: isDataCached ?? this.isDataCached,
    );
  }
}

class PreviousBookingsController {
  final StreamController<PreviousBookingsState> _stateController = StreamController<PreviousBookingsState>.broadcast();
  late PreviousBookingsState _currentState;
  late UserBookingRepository _userBookingRepository;
  
  // Local cache to store all loaded bookings
  static List<UserBookingData> _cachedBookings = [];
  static int _cachedCurrentPage = 1;
  static bool _cachedHasMore = false;
  static PaginationMetadata? _cachedPagination;
  static String? _cachedUserId;
  
  Stream<PreviousBookingsState> get previousBookingsStateStream => _stateController.stream;
  PreviousBookingsState get currentState => _currentState;

  PreviousBookingsController() {
    _currentState = PreviousBookingsState.initial();
    _userBookingRepository = AppConfig.createUserBookingRepository();
    _stateController.add(_currentState);
    _initializeFromCache();
  }

  void dispose() {
    _stateController.close();
  }

  void _updateState(PreviousBookingsState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  // Initialize state from cache if available
  void _initializeFromCache() async {
    final userId = await CheckSharedPreference.getUserId();
    
    if (userId != null && 
        _cachedUserId == userId && 
        _cachedBookings.isNotEmpty) {
      // Load from cache
      _updateState(_currentState.copyWith(
        bookings: _cachedBookings,
        currentPage: _cachedCurrentPage,
        hasMore: _cachedHasMore,
        pagination: _cachedPagination,
        isDataCached: true,
      ));
    } else {
      // No cache available, load from API
      _loadUserBookings();
    }
  }

  // Update cache with current state
  void _updateCache() {
    _cachedBookings = List.from(_currentState.bookings);
    _cachedCurrentPage = _currentState.currentPage;
    _cachedHasMore = _currentState.hasMore;
    _cachedPagination = _currentState.pagination;
  }

  Future<void> _loadUserBookings({bool isLoadMore = false}) async {
    if (isLoadMore) {
      _updateState(_currentState.copyWith(isLoadingMore: true, errorMessage: null));
    } else {
      _updateState(_currentState.copyWith(isLoading: true, errorMessage: null));
    }
    
    try {
      final userId = await CheckSharedPreference.getUserId();
      if (userId == null || userId.isEmpty) {
        _updateState(_currentState.copyWith(
          isLoading: false,
          isLoadingMore: false,
          errorMessage: 'User ID not found. Please login again.',
        ));
        return;
      }

      // Update cached user ID
      _cachedUserId = userId;

      final pageToLoad = isLoadMore ? _currentState.currentPage + 1 : 1;
      final request = UserBookingRequestModel(
        userId: userId,
        page: pageToLoad,
        limit: 10,
      );
      
      final result = await _userBookingRepository.getUserBookings(request: request);
      
      result.fold(
        (error) {
          _updateState(_currentState.copyWith(
            isLoading: false,
            isLoadingMore: false,
            errorMessage: error.message,
          ));
        },
        (response) {
          final newBookings = response.data ?? [];
          final List<UserBookingData> allBookings;
          
          if (isLoadMore) {
            // Append new bookings to existing ones
            allBookings = [..._currentState.bookings, ...newBookings];
          } else {
            // Replace with new bookings (refresh scenario)
            allBookings = newBookings;
          }
          
          final newState = _currentState.copyWith(
            isLoading: false,
            isLoadingMore: false,
            bookings: allBookings,
            currentPage: pageToLoad,
            hasMore: response.hasMore,
            pagination: response.pagination,
            isDataCached: false,
          );
          
          _updateState(newState);
          _updateCache();
        },
      );
    } catch (e) {
      _updateState(_currentState.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      ));
    }
  }

  Future<void> refreshBookings() async {
    // Clear cache when refreshing
    _cachedBookings.clear();
    _cachedCurrentPage = 1;
    _cachedHasMore = false;
    _cachedPagination = null;
    
    await _loadUserBookings(isLoadMore: false);
  }

  Future<void> loadMoreBookings() async {
    if (!_currentState.hasMore || _currentState.isLoadingMore || _currentState.isLoading) {
      return;
    }
    await _loadUserBookings(isLoadMore: true);
  }

  void clearError() {
    _updateState(_currentState.copyWith(errorMessage: null));
  }

  // Static method to clear cache (useful when user logs out or data becomes stale)
  static void clearCache() {
    _cachedBookings.clear();
    _cachedCurrentPage = 1;
    _cachedHasMore = false;
    _cachedPagination = null;
    _cachedUserId = null;
  }
} 