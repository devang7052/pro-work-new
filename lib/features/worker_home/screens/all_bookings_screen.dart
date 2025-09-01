import 'package:flutter/material.dart';
import '../../../models/worker_booking/worker_booking_response_model.dart';
import '../../../repository/worker/worker_repository_mock.dart';
import '../../../repository/user_booking/user_booking_repository_mock.dart';
import '../controller/worker_home_controller.dart';
import '../../../utils/responsive_helper.dart';

/// All Bookings Screen
/// 
/// Displays:
/// - All bookings (past and upcoming) with pagination
/// - Filter options (Upcoming, Past)
/// - Loading states and error handling
class AllBookingsScreen extends StatefulWidget {
  final String userId;
  final String workerId;
  
  const AllBookingsScreen({
    super.key,
    required this.userId,
    required this.workerId,
  });

  @override
  State<AllBookingsScreen> createState() => _AllBookingsScreenState();
}

class _AllBookingsScreenState extends State<AllBookingsScreen> {
  late final WorkerHomeController _controller;
  int _currentPage = 1;
  bool _isLoadingMore = false;
  String _selectedFilter = 'Upcoming'; // Upcoming, Past
  List<WorkerBookingData> _allBookings = [];
  bool _hasMoreBookings = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize controller with mock repositories and userId
    _controller = WorkerHomeController(
      userId: widget.userId,
      workerRepository: WorkerRepositoryMock(),
      userBookingRepository: UserBookingRepositoryMock(),
    );
    
    // Load initial bookings
    _loadAllBookings();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Load all bookings with pagination
  Future<void> _loadAllBookings({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _allBookings = [];
      });
    }

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await _controller.userBookingRepository.getWorkerBookings(
        workerId: widget.workerId,
        page: _currentPage,
        limit: 10,
      );

      result.fold(
        (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load bookings: ${error.message}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (bookingResponse) {
          final newBookings = bookingResponse.data ?? [];
          
          setState(() {
            if (isRefresh) {
              _allBookings = newBookings;
            } else {
              _allBookings.addAll(newBookings);
            }
            _hasMoreBookings = bookingResponse.pagination?.hasMore ?? false;
            _isLoadingMore = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading bookings: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Load more bookings (pagination)
  Future<void> _loadMoreBookings() async {
    if (_isLoadingMore || !_hasMoreBookings) return;

    setState(() {
      _currentPage++;
    });

    await _loadAllBookings();
  }

  /// Get filtered bookings based on selected filter
  List<WorkerBookingData> get _filteredBookings {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    switch (_selectedFilter) {
      case 'Upcoming':
        return _allBookings
            .where((booking) => booking.bookingDateTime.isAfter(today))
            .toList();
      case 'Past':
        return _allBookings
            .where((booking) => booking.bookingDateTime.isBefore(today))
            .toList();
      default:
        return _allBookings;
    }
  }

  /// Group bookings by date
  Map<String, List<WorkerBookingData>> get _groupedBookings {
    final grouped = <String, List<WorkerBookingData>>{};
    
    for (final booking in _filteredBookings) {
      final dateKey = _formatDateKey(booking.bookingDateTime);
      grouped.putIfAbsent(dateKey, () => []).add(booking);
    }
    
    // Sort bookings within each group by time
    for (final bookings in grouped.values) {
      bookings.sort((a, b) => a.bookingDateTime.compareTo(b.bookingDateTime));
    }
    
    return grouped;
  }

  /// Format date key for grouping
  String _formatDateKey(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final bookingDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (bookingDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (bookingDate.isAfter(today)) {
      return _formatDate(dateTime);
    } else {
      return _formatDate(dateTime);
    }
  }

  /// Format date for display
  String _formatDate(DateTime dateTime) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    final day = dateTime.day;
    final month = months[dateTime.month - 1];
    final year = dateTime.year;
    
    return "$day $month $year";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'All Bookings',
          style: TextStyle(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18),
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: _buildBookingsList(),
          ),
        ],
      ),
    );
  }

  /// Filter section with only Upcoming and Past options
  Widget _buildFilterSection() {
    return Container(
      padding: ResponsiveHelper.getOptimalHorizontalPadding(context),
      child: Row(
        children: [
          Text(
            'Filter:',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14),
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(width: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12)),
          Expanded(
            child: Row(
              children: ['Upcoming', 'Past'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 20)),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      child: Container(
                        padding: ResponsiveHelper.getResponsiveButtonPadding(context),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.teal[700] : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 8)),
                          border: Border.all(
                            color: isSelected ? Colors.teal[700]! : Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            filter,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Bookings list with pagination and grouped by date
  Widget _buildBookingsList() {
    final groupedBookings = _groupedBookings;
    final sortedDates = groupedBookings.keys.toList()..sort((a, b) {
      if (a == 'Today') return -1;
      if (b == 'Today') return 1;
      return a.compareTo(b);
    });

    if (_allBookings.isEmpty && !_isLoadingMore) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: ResponsiveHelper.getOptimalHorizontalPadding(context),
      itemCount: sortedDates.length + (_hasMoreBookings ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == sortedDates.length) {
          // Load more indicator
          if (_isLoadingMore) {
            return Padding(
              padding: ResponsiveHelper.getResponsivePadding(context),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );
          } else if (_hasMoreBookings) {
            // Load more trigger
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadMoreBookings();
            });
            return SizedBox.shrink();
          }
          return SizedBox.shrink();
        }

        final dateKey = sortedDates[index];
        final bookings = groupedBookings[dateKey]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date header
            Padding(
              padding: EdgeInsets.symmetric(vertical: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12)),
              child: Text(
                dateKey,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16),
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ),
            // Bookings for this date
            ...bookings.map((booking) => Padding(
              padding: EdgeInsets.only(bottom: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 12)),
              child: _buildBookingCard(booking),
            )).toList(),
          ],
        );
      },
    );
  }

  /// Empty state when no bookings
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: ResponsiveHelper.getResponsiveImageSize(context, phoneSize: 64),
            color: Colors.grey[400],
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 16)),
          Text(
            'No Bookings Found',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 18),
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8)),
          Text(
            'You don\'t have any bookings yet',
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14),
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Individual booking card
  Widget _buildBookingCard(WorkerBookingData booking) {
    final now = DateTime.now();
    final isUpcoming = booking.bookingDateTime.isAfter(now);
    final isPast = booking.bookingDateTime.isBefore(now);
    
    Color cardColor;
    
    if (isUpcoming) {
      cardColor = const Color(0xFF2E7D69); // Green for upcoming
    } else if (isPast) {
      cardColor = Colors.grey[600]!; // Grey for past
    } else {
      cardColor = Colors.orange[600]!; // Orange for today
    }

    return Container(
      padding: ResponsiveHelper.getResponsivePadding(context),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: 14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            booking.bookingService,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 16),
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8)),
          Text(
            booking.shopName,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14),
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4)),
          Text(
            _formatDateTime(booking.bookingDateTime),
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12),
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4)),
          Text(
            booking.userAddress,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12),
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 4)),
          Text(
            booking.userPhone,
            style: TextStyle(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12),
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: 8)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${booking.totalAmount}',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 14),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                booking.paymentStatus,
                style: TextStyle(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, phoneSize: 12),
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Format date and time
  String _formatDateTime(DateTime dateTime) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final day = dateTime.day;
    final month = months[dateTime.month - 1];
    final year = dateTime.year;
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final ampm = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    
    return "$day $month $year at $displayHour:$displayMinute $ampm";
  }
}
