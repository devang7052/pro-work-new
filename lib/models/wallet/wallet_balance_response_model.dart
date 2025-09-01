import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'wallet_balance_response_model.g.dart';

@JsonSerializable()
class WalletBalanceResponseModel extends Equatable {
  final bool success;
  final double? totalAmount;
  final String? userId;
  final DateTime? lastUpdated;

  const WalletBalanceResponseModel({
    required this.success,
    this.totalAmount,
    this.userId,
    this.lastUpdated,
  });

  factory WalletBalanceResponseModel.fromJson(Map<String, dynamic> json) {
    return WalletBalanceResponseModel(
      success: json['success'] as bool,
      totalAmount: json['data'] != null ? (json['data']['TotalAmount'] as num?)?.toDouble() : null,
      userId: json['data'] != null ? json['data']['UserObjectID'] as String? : null,
      lastUpdated: json['data'] != null && json['data']['LastUpdated'] != null 
        ? DateTime.parse(json['data']['LastUpdated'] as String)
        : null,
    );
  }

  Map<String, dynamic> toJson() => _$WalletBalanceResponseModelToJson(this);

  @override
  List<Object?> get props => [success, totalAmount, userId, lastUpdated];

  // Helper getters
  bool get hasData => totalAmount != null;
  
  WalletBalanceResponseModel copyWith({
    bool? success,
    double? totalAmount,
    String? userId,
    DateTime? lastUpdated,
  }) {
    return WalletBalanceResponseModel(
      success: success ?? this.success,
      totalAmount: totalAmount ?? this.totalAmount,
      userId: userId ?? this.userId,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
} 