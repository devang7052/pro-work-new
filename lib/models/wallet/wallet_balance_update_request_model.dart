import 'package:equatable/equatable.dart';

class WalletBalanceUpdateRequestModel extends Equatable {
  final String userId;
  final double totalAmount;

  const WalletBalanceUpdateRequestModel({
    required this.userId,
    required this.totalAmount,
  });

  factory WalletBalanceUpdateRequestModel.fromJson(Map<String, dynamic> json) {
    return WalletBalanceUpdateRequestModel(
      userId: json['userId'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'userId': userId,
        'totalAmount': totalAmount,
      };

  @override
  List<Object?> get props => [userId, totalAmount];
}


