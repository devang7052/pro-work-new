import 'package:equatable/equatable.dart';

class WalletBalanceUpdateResponseModel extends Equatable {
  final bool success;
  final double totalAmount;
  final String userId;
  final DateTime lastUpdated;

  const WalletBalanceUpdateResponseModel({
    required this.success,
    required this.totalAmount,
    required this.userId,
    required this.lastUpdated,
  });

  factory WalletBalanceUpdateResponseModel.fromJson(Map<String, dynamic> json) {
    return WalletBalanceUpdateResponseModel(
      success: json['success'] as bool? ?? true,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      userId: json['userId'] as String,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'success': success,
        'totalAmount': totalAmount,
        'userId': userId,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  @override
  List<Object?> get props => [success, totalAmount, userId, lastUpdated];
}


