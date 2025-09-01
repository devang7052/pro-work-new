import 'package:equatable/equatable.dart';

class BookingSummaryState extends Equatable {
  final String workerId;
  final String workerName;
  final String categoryName;
  final String serviceName;
  final double serviceCharge;
  final double additionalCharges;
  final double totalPrice;
  final DateTime? selectedDate;
  final String? selectedTime;
  final String userAddress;
  final bool isLoadingLocation;
  final bool isProcessingPayment;
  final String? errorMessage;

  const BookingSummaryState({
    required this.workerId,
    required this.workerName,
    required this.categoryName,
    required this.serviceName,
    required this.serviceCharge,
    this.additionalCharges = 0.0,
    required this.totalPrice,
    this.selectedDate,
    this.selectedTime,
    required this.userAddress,
    this.isLoadingLocation = false,
    this.isProcessingPayment = false,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
    workerId,
    workerName,
    categoryName,
    serviceName,
    serviceCharge,
    additionalCharges,
    totalPrice,
    selectedDate,
    selectedTime,
    userAddress,
    isLoadingLocation,
    isProcessingPayment,
    errorMessage,
  ];

  /// Check if booking is ready to proceed
  bool get isReadyToBook => 
    selectedDate != null && 
    selectedTime != null && 
    userAddress.isNotEmpty && 
    !isProcessingPayment;

  /// Get formatted service charge
  String get formattedServiceCharge => '₹${serviceCharge.toStringAsFixed(0)}';

  /// Get formatted additional charges
  String get formattedAdditionalCharges => '₹${additionalCharges.toStringAsFixed(0)}';

  /// Get formatted total price
  String get formattedTotalPrice => '₹${totalPrice.toStringAsFixed(0)}';

  /// Get formatted selected date
  String get formattedSelectedDate {
    if (selectedDate == null) return 'Select Date';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${selectedDate!.day} ${months[selectedDate!.month - 1]} ${selectedDate!.year}';
  }

  /// Get formatted selected time
  String get formattedSelectedTime => selectedTime ?? 'Select Time';

  BookingSummaryState copyWith({
    String? workerId,
    String? workerName,
    String? categoryName,
    String? serviceName,
    double? serviceCharge,
    double? additionalCharges,
    double? totalPrice,
    DateTime? selectedDate,
    String? selectedTime,
    String? userAddress,
    bool? isLoadingLocation,
    bool? isProcessingPayment,
    String? errorMessage,
  }) {
    return BookingSummaryState(
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      categoryName: categoryName ?? this.categoryName,
      serviceName: serviceName ?? this.serviceName,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      additionalCharges: additionalCharges ?? this.additionalCharges,
      totalPrice: totalPrice ?? this.totalPrice,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime: selectedTime ?? this.selectedTime,
      userAddress: userAddress ?? this.userAddress,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      isProcessingPayment: isProcessingPayment ?? this.isProcessingPayment,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  factory BookingSummaryState.initial({
    required String workerId,
    required String workerName,
    required String categoryName,
    required String serviceName,
    required double serviceCharge,
    double additionalCharges = 0.0,
  }) {
    final total = serviceCharge + additionalCharges;
    return BookingSummaryState(
      workerId: workerId,
      workerName: workerName,
      categoryName: categoryName,
      serviceName: serviceName,
      serviceCharge: serviceCharge,
      additionalCharges: additionalCharges,
      totalPrice: total,
      userAddress: 'Loading location...',
    );
  }
} 