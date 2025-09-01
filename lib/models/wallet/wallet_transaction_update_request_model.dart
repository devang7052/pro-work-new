import 'package:equatable/equatable.dart';

class WalletTransactionUpdateRequestModel extends Equatable {
  final String userId;
  final double amount;
  final String transactionType; // 'Credit' or 'Debit'
  final String? description;
  final DateTime? transactionDate;

  const WalletTransactionUpdateRequestModel({
    required this.userId,
    required this.amount,
    required this.transactionType,
    this.description,
    this.transactionDate,
  });

  factory WalletTransactionUpdateRequestModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionUpdateRequestModel(
      userId: json['userId'] as String,
      amount: (json['amount'] as num).toDouble(),
      transactionType: json['transactionType'] as String,
      description: json['description'] as String?,
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'userId': userId,
        'amount': amount,
        'transactionType': transactionType,
        'description': description,
        'transactionDate': transactionDate?.toIso8601String(),
      };

  @override
  List<Object?> get props => [userId, amount, transactionType, description, transactionDate];
}


