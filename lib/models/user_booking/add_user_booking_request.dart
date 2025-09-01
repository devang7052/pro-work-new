import 'package:equatable/equatable.dart';

class AddUserBookingRequest extends Equatable {
  final String userId;
  final String workerId;
  final String categoryName;
  final String serviceName;
  final DateTime bookingDateTime;
  final String userAddress;
  final double serviceAmount;
  final double additionalCharges;
  final double totalAmount;

  const AddUserBookingRequest({
    required this.userId,
    required this.workerId,
    required this.categoryName,
    required this.serviceName,
    required this.bookingDateTime,
    required this.userAddress,
    required this.serviceAmount,
    required this.additionalCharges,
    required this.totalAmount,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'userId': userId,
        'workerId': workerId,
        'categoryName': categoryName,
        'serviceName': serviceName,
        'bookingDateTime': bookingDateTime.toIso8601String(),
        'userAddress': userAddress,
        'serviceAmount': serviceAmount,
        'additionalCharges': additionalCharges,
        'totalAmount': totalAmount,
      };

  @override
  List<Object?> get props => [
        userId,
        workerId,
        categoryName,
        serviceName,
        bookingDateTime,
        userAddress,
        serviceAmount,
        additionalCharges,
        totalAmount,
      ];
}


