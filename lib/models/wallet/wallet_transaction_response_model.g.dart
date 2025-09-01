// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_transaction_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletTransactionResponseModel _$WalletTransactionResponseModelFromJson(
  Map<String, dynamic> json,
) => WalletTransactionResponseModel(
  success: json['success'] as bool,
  transactions:
      (json['transactions'] as List<dynamic>?)
          ?.map(
            (e) => WalletTransactionData.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
  totalCount: (json['totalCount'] as num?)?.toInt(),
);

Map<String, dynamic> _$WalletTransactionResponseModelToJson(
  WalletTransactionResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'transactions': instance.transactions,
  'totalCount': instance.totalCount,
};

WalletTransactionData _$WalletTransactionDataFromJson(
  Map<String, dynamic> json,
) => WalletTransactionData(
  id: json['id'] as String,
  userId: json['userId'] as String,
  amount: (json['amount'] as num).toDouble(),
  transactionType: json['transactionType'] as String,
  transactionDate: DateTime.parse(json['transactionDate'] as String),
  description: json['description'] as String?,
);

Map<String, dynamic> _$WalletTransactionDataToJson(
  WalletTransactionData instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'amount': instance.amount,
  'transactionType': instance.transactionType,
  'transactionDate': instance.transactionDate.toIso8601String(),
  'description': instance.description,
};
