// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_transaction_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletTransactionRequestModel _$WalletTransactionRequestModelFromJson(
  Map<String, dynamic> json,
) => WalletTransactionRequestModel(
  userId: json['userId'] as String,
  limit: (json['limit'] as num?)?.toInt(),
  offset: (json['offset'] as num?)?.toInt(),
);

Map<String, dynamic> _$WalletTransactionRequestModelToJson(
  WalletTransactionRequestModel instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'limit': instance.limit,
  'offset': instance.offset,
};
