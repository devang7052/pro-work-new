import 'package:equatable/equatable.dart';
import '../../../models/worker_model/worker_model.dart';
import '../../../models/worker_booking/worker_booking_response_model.dart';

/// State class for Worker Home feature
///
/// Manages the state of worker home screen including:
/// - Worker data (shop name, worker ID)
/// - Recent bookings data
/// - Loading states and errors

class WorkerHomeState extends Equatable {
  final bool isLoading;
  final bool isLoadingBookings;
  final String? error;
  final String? bookingsError;

  // Worker data
  final String? shopName;
  final String? workerId;
  final String? shopCategory;
  final WorkerModel? workerData;

  // Bookings data
  final List<WorkerBookingData> recentBookings;
  final bool hasMoreBookings;

  // Data fetching status
  final bool isWorkerDataLoaded;
  final bool isBookingsLoaded;

  const WorkerHomeState({
    this.isLoading = false,
    this.isLoadingBookings = false,
    this.error,
    this.bookingsError,
    this.shopName,
    this.workerId,
    this.shopCategory,
    this.workerData,
    this.recentBookings = const [],
    this.hasMoreBookings = false,
    this.isWorkerDataLoaded = false,
    this.isBookingsLoaded = false,
  });

  /// Creates initial state when worker home is first loaded
  factory WorkerHomeState.initial() {
    return const WorkerHomeState(
      isLoading: true,
      isLoadingBookings: false,
      recentBookings: [],
      hasMoreBookings: false,
      isWorkerDataLoaded: false,
      isBookingsLoaded: false,
    );
  }

  /// Creates loading state when fetching worker data
  WorkerHomeState copyWithWorkerLoading() {
    return copyWith(isLoading: true, error: null);
  }

  /// Creates loading state when fetching bookings
  WorkerHomeState copyWithBookingsLoading() {
    return copyWith(isLoadingBookings: true, bookingsError: null);
  }

  /// Creates success state when worker data is loaded
  WorkerHomeState copyWithWorkerSuccess({
    required String shopName,
    required String workerId,
    String? shopCategory,
    WorkerModel? workerData,
  }) {
    return copyWith(
      isLoading: false,
      error: null,
      shopName: shopName,
      workerId: workerId,
      shopCategory: shopCategory,
      workerData: workerData,
      isWorkerDataLoaded: true,
    );
  }

  /// Creates success state when bookings are loaded
  WorkerHomeState copyWithBookingsSuccess({
    required List<WorkerBookingData> bookings,
    bool hasMoreBookings = false,
  }) {
    return copyWith(
      isLoadingBookings: false,
      bookingsError: null,
      recentBookings: bookings,
      hasMoreBookings: hasMoreBookings,
      isBookingsLoaded: true,
    );
  }

  /// Creates error state when worker data fetch fails
  WorkerHomeState copyWithWorkerError(String error) {
    return copyWith(isLoading: false, error: error);
  }

  /// Creates error state when bookings fetch fails
  WorkerHomeState copyWithBookingsError(String error) {
    return copyWith(isLoadingBookings: false, bookingsError: error);
  }

  /// Generic copyWith method for creating new state instances
  WorkerHomeState copyWith({
    bool? isLoading,
    bool? isLoadingBookings,
    String? error,
    String? bookingsError,
    String? shopName,
    String? workerId,
    String? shopCategory,
    WorkerModel? workerData,
    List<WorkerBookingData>? recentBookings,
    bool? hasMoreBookings,
    bool? isWorkerDataLoaded,
    bool? isBookingsLoaded,
  }) {
    return WorkerHomeState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingBookings: isLoadingBookings ?? this.isLoadingBookings,
      error: error ?? this.error,
      bookingsError: bookingsError ?? this.bookingsError,
      shopName: shopName ?? this.shopName,
      workerId: workerId ?? this.workerId,
      shopCategory: shopCategory ?? this.shopCategory,
      workerData: workerData ?? this.workerData,
      recentBookings: recentBookings ?? this.recentBookings,
      hasMoreBookings: hasMoreBookings ?? this.hasMoreBookings,
      isWorkerDataLoaded: isWorkerDataLoaded ?? this.isWorkerDataLoaded,
      isBookingsLoaded: isBookingsLoaded ?? this.isBookingsLoaded,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isLoadingBookings,
    error,
    bookingsError,
    shopName,
    workerId,
    shopCategory,
    workerData,
    recentBookings,
    hasMoreBookings,
    isWorkerDataLoaded,
    isBookingsLoaded,
  ];

  @override
  String toString() {
    return 'WorkerHomeState('
        'isLoading: $isLoading, '
        'isLoadingBookings: $isLoadingBookings, '
        'error: $error, '
        'bookingsError: $bookingsError, '
        'shopName: $shopName, '
        'workerId: $workerId, '
        'shopCategory: $shopCategory, '
        'recentBookings: ${recentBookings.length}, '
        'hasMoreBookings: $hasMoreBookings, '
        'isWorkerDataLoaded: $isWorkerDataLoaded, '
        'isBookingsLoaded: $isBookingsLoaded'
        ')';
  }
}
