import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'wallet_transaction_response_model.g.dart';

@JsonSerializable()
class WalletTransactionResponseModel extends Equatable {
  final bool success;
  final List<WalletTransactionData>? transactions;
  final int? totalCount;

  const WalletTransactionResponseModel({
    required this.success,
    this.transactions,
    this.totalCount,
  });

  factory WalletTransactionResponseModel.fromJson(Map<String, dynamic> json) {
    List<WalletTransactionData>? transactions;
    if (json['data'] != null && json['data'] is List) {
      transactions = (json['data'] as List)
          .map((item) => WalletTransactionData.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return WalletTransactionResponseModel(
      success: json['success'] as bool,
      transactions: transactions,
      totalCount: json['totalCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() => _$WalletTransactionResponseModelToJson(this);

  @override
  List<Object?> get props => [success, transactions, totalCount];

  // Helper getters
  bool get hasData => transactions != null && transactions!.isNotEmpty;
  
  WalletTransactionResponseModel copyWith({
    bool? success,
    List<WalletTransactionData>? transactions,
    int? totalCount,
  }) {
    return WalletTransactionResponseModel(
      success: success ?? this.success,
      transactions: transactions ?? this.transactions,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

@JsonSerializable()
class WalletTransactionData extends Equatable {
  final String id;
  final String userId;
  final double amount;
  final String transactionType;
  final DateTime transactionDate;
  final String? description;

  const WalletTransactionData({
    required this.id,
    required this.userId,
    required this.amount,
    required this.transactionType,
    required this.transactionDate,
    this.description,
  });

  factory WalletTransactionData.fromJson(Map<String, dynamic> json) {
    return WalletTransactionData(
      id: json['_id'] as String,
      userId: json['UserObjectID'] as String,
      amount: (json['Amount'] as num).toDouble(),
      transactionType: json['TransactionType'] as String,
      transactionDate: DateTime.parse(json['TransactionDate'] as String),
      description: json['Description'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$WalletTransactionDataToJson(this);

  @override
  List<Object?> get props => [id, userId, amount, transactionType, transactionDate, description];

  bool get isCredit => transactionType.toLowerCase() == 'credit';
  bool get isDebit => transactionType.toLowerCase() == 'debit';
} 