// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_balance_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletBalanceResponseModel _$WalletBalanceResponseModelFromJson(
  Map<String, dynamic> json,
) => WalletBalanceResponseModel(
  success: json['success'] as bool,
  totalAmount: (json['totalAmount'] as num?)?.toDouble(),
  userId: json['userId'] as String?,
  lastUpdated:
      json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
);

Map<String, dynamic> _$WalletBalanceResponseModelToJson(
  WalletBalanceResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'totalAmount': instance.totalAmount,
  'userId': instance.userId,
  'lastUpdated': instance.lastUpdated?.toIso8601String(),
};
