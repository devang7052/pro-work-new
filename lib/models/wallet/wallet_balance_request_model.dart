import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'wallet_balance_request_model.g.dart';

@JsonSerializable()
class WalletBalanceRequestModel extends Equatable {
  final String userId;

  const WalletBalanceRequestModel({
    required this.userId,
  });

  factory WalletBalanceRequestModel.fromJson(Map<String, dynamic> json) => 
    _$WalletBalanceRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$WalletBalanceRequestModelToJson(this);

  @override
  List<Object?> get props => [userId];
} 