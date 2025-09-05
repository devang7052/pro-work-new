import 'dart:async';

import '../../../models/worker_booking/worker_booking_response_model.dart';
import '../../../repository/worker/worker_repository.dart';
import '../../../repository/user_booking/user_booking_repository.dart';
import '../../../utils/checksharedprefrence.dart';
import 'worker_home_state.dart';

/// Controller for Worker Home feature
///
/// Handles business logic for:
/// - Loading worker data from shared preferences or repository
/// - Fetching worker bookings
/// - Managing state transitions
class WorkerHomeController {
  final String _userId;
  final WorkerRepository _workerRepository;
  final UserBookingRepository _userBookingRepository;

  late final StreamController<WorkerHomeState> _stateController;
  WorkerHomeState _currentState = WorkerHomeState.initial();

  /// Exposes the state stream for UI to listen to
  Stream<WorkerHomeState> get stateStream => _stateController.stream;

  /// Current state getter
  WorkerHomeState get currentState => _currentState;

  WorkerHomeController({
    required String userId,
    required WorkerRepository workerRepository,
    required UserBookingRepository userBookingRepository,
  }) : _userId = userId,
       _workerRepository = workerRepository,
       _userBookingRepository = userBookingRepository {
    _stateController = StreamController<WorkerHomeState>.broadcast();

    // Emit initial state immediately so UI shows loading
    _emitState(_currentState);

    // Start data loading process
    _initializeWorkerHome();
  }

  /// Initialize worker home by checking shared preferences and loading data
  Future<void> _initializeWorkerHome() async {
    try {
      _emitState(_currentState.copyWithWorkerLoading());

      // Step 1: Check if worker data exists in shared preferences for this user
      final isWorkerDataStored = await CheckSharedPreference.isWorkerDataLoaded(
        _userId,
      );

      if (isWorkerDataStored) {
        // Load from shared preferences
        await _loadWorkerDataFromPreferences();
      } else {
        // Fetch from repository and store in shared preferences
        await _fetchAndStoreWorkerData();
      }

      // Step 2: Load worker bookings if we have worker ID
      print('🔍 Debug: Worker ID after loading: ${_currentState.workerId}');
      if (_currentState.workerId != null) {
        print('🔍 Debug: Loading worker bookings...');
        await _loadWorkerBookings();
      } else {
        print('❌ Debug: Worker ID is null, cannot load bookings');
      }
    } catch (e) {
      _emitState(
        _currentState.copyWithWorkerError(
          'Failed to initialize worker home: $e',
        ),
      );
    }
  }

  /// Load worker data from shared preferences
  Future<void> _loadWorkerDataFromPreferences() async {
    try {
      final workerData = await CheckSharedPreference.getWorkerData(_userId);
      final shopName = workerData['shopName'];
      final workerId = workerData['workerId'];
      final shopCategory = workerData['shopCategory'];

      if (shopName != null && workerId != null) {
        // If category is missing from shared preferences, fetch full worker data
        if (shopCategory == null || shopCategory.isEmpty) {
          print(
            '⚠️ Category missing from shared preferences, fetching full worker data...',
          );
          await _fetchAndStoreWorkerData();
          return;
        }

        _emitState(
          _currentState.copyWithWorkerSuccess(
            shopName: shopName,
            workerId: workerId,
            shopCategory: shopCategory,
          ),
        );
        print(
          '✅ Worker data loaded from shared preferences: $shopName (Category: $shopCategory, User: $_userId)',
        );
      } else {
        // Data is corrupted, fetch fresh data
        await _fetchAndStoreWorkerData();
      }
    } catch (e) {
      print('❌ Error loading worker data from preferences: $e');
      await _fetchAndStoreWorkerData();
    }
  }

  /// Fetch worker data from repository and store in shared preferences
  Future<void> _fetchAndStoreWorkerData() async {
    try {
      // Use the provided userId for fetching worker data
      print('🔍 Fetching worker data for userId: $_userId');

      // Fetch worker data from repository
      final result = await _workerRepository.getWorkerByUserId(userId: _userId);

      result.fold(
        (error) {
          _emitState(_currentState.copyWithWorkerError(error.message));
          print('❌ Failed to fetch worker data: ${error.message}');
        },
        (workerModel) async {
          // Store in shared preferences
          final isStored = await CheckSharedPreference.storeWorkerData(
            userId: _userId,
            shopName: workerModel.shopName,
            workerId: workerModel.id,
            shopCategory: workerModel.shopCategory,
          );

          if (isStored) {
            _emitState(
              _currentState.copyWithWorkerSuccess(
                shopName: workerModel.shopName,
                workerId: workerModel.id,
                shopCategory: workerModel.shopCategory,
                workerData: workerModel,
              ),
            );
            print(
              '✅ Worker data fetched and stored: ${workerModel.shopName} (Category: ${workerModel.shopCategory})',
            );
          } else {
            // Even if storage fails, we can still show the data
            _emitState(
              _currentState.copyWithWorkerSuccess(
                shopName: workerModel.shopName,
                workerId: workerModel.id,
                shopCategory: workerModel.shopCategory,
                workerData: workerModel,
              ),
            );
            print('⚠️ Worker data fetched but not stored in preferences');
          }
        },
      );
    } catch (e) {
      _emitState(
        _currentState.copyWithWorkerError('Failed to fetch worker data: $e'),
      );
      print('❌ Exception in _fetchAndStoreWorkerData: $e');
    }
  }

  /// Load worker bookings (upcoming bookings only for home screen)
  Future<void> _loadWorkerBookings() async {
    if (_currentState.workerId == null) {
      print('❌ Cannot load bookings: Worker ID is null');
      return;
    }

    try {
      _emitState(_currentState.copyWithBookingsLoading());

      // Get more bookings initially to filter for upcoming ones
      final result = await _userBookingRepository.getWorkerBookings(
        workerId: _currentState.workerId!,
        page: 1,
        limit: 20, // Get more to filter for upcoming bookings
      );

      result.fold(
        (error) {
          _emitState(_currentState.copyWithBookingsError(error.message));
          print('❌ Failed to fetch worker bookings: ${error.message}');
        },
        (bookingResponse) {
          final allBookings = bookingResponse.data ?? [];

          // Filter for upcoming bookings only (from current date onwards)
          final now = DateTime.now();
          final upcomingBookings =
              allBookings
                  .where((booking) => booking.bookingDateTime.isAfter(now))
                  .toList();

          // Sort by date (earliest upcoming first)
          upcomingBookings.sort(
            (a, b) => a.bookingDateTime.compareTo(b.bookingDateTime),
          );

          // Take only top 3 upcoming bookings for home screen
          final displayBookings = upcomingBookings.take(3).toList();

          // Check if there are more upcoming bookings or if we have past bookings
          final hasMoreUpcoming = upcomingBookings.length > 3;
          final hasPastBookings = allBookings.any(
            (booking) => booking.bookingDateTime.isBefore(now),
          );
          final hasMore =
              hasMoreUpcoming ||
              hasPastBookings ||
              (bookingResponse.pagination?.hasMore ?? false);

          print('🔍 Debug: Worker ID: ${_currentState.workerId}');
          print('🔍 Debug: Total bookings: ${allBookings.length}');
          print('🔍 Debug: Upcoming bookings: ${upcomingBookings.length}');
          print('🔍 Debug: Display bookings: ${displayBookings.length}');
          print('🔍 Debug: Has past bookings: $hasPastBookings');

          _emitState(
            _currentState.copyWithBookingsSuccess(
              bookings: displayBookings,
              hasMoreBookings: hasMore,
            ),
          );
          print(
            '✅ Worker bookings loaded: ${displayBookings.length} upcoming bookings',
          );
        },
      );
    } catch (e) {
      _emitState(
        _currentState.copyWithBookingsError('Failed to load bookings: $e'),
      );
      print('❌ Exception in _loadWorkerBookings: $e');
    }
  }

  /// Refresh worker data (force fetch from repository)
  Future<void> refreshWorkerData() async {
    await _fetchAndStoreWorkerData();
  }

  /// Force reload worker data with fresh category information
  Future<void> forceReloadWorkerData() async {
    try {
      // Clear existing worker data to force fresh fetch
      await CheckSharedPreference.clearWorkerData(_userId);
      // Fetch fresh data from repository
      await _fetchAndStoreWorkerData();
    } catch (e) {
      print('❌ Error in forceReloadWorkerData: $e');
    }
  }

  /// Refresh worker bookings
  Future<void> refreshBookings() async {
    await _loadWorkerBookings();
  }

  /// Refresh all data
  Future<void> refreshAll() async {
    await _initializeWorkerHome();
  }

  /// Get worker data specifically for display
  Map<String, String?> getWorkerDisplayData() {
    return {
      'shopName': _currentState.shopName,
      'workerId': _currentState.workerId,
      'shopCategory': _currentState.shopCategory,
    };
  }

  /// Get recent bookings for display
  List<WorkerBookingData> getRecentBookings() {
    return _currentState.recentBookings;
  }

  /// Get user booking repository for external use
  UserBookingRepository get userBookingRepository => _userBookingRepository;

  /// Check if data is ready to display
  bool get isDataReady {
    return _currentState.isWorkerDataLoaded &&
        _currentState.shopName != null &&
        _currentState.workerId != null;
  }

  /// Check if bookings are ready to display
  bool get areBookingsReady {
    return _currentState.isBookingsLoaded;
  }

  /// Emit new state and update current state
  void _emitState(WorkerHomeState newState) {
    _currentState = newState;
    if (!_stateController.isClosed) {
      _stateController.add(newState);
    }
  }

  /// Dispose resources
  void dispose() {
    _stateController.close();
  }
}
