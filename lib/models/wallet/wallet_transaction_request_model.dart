import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'wallet_transaction_request_model.g.dart';

@JsonSerializable()
class WalletTransactionRequestModel extends Equatable {
  final String userId;
  final int? limit;
  final int? offset;

  const WalletTransactionRequestModel({
    required this.userId,
    this.limit,
    this.offset,
  });

  factory WalletTransactionRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WalletTransactionRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WalletTransactionRequestModelToJson(this);

  @override
  List<Object?> get props => [userId, limit, offset];
} 