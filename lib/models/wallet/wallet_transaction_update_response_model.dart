import 'package:equatable/equatable.dart';
import 'wallet_transaction_response_model.dart';

class WalletTransactionUpdateResponseModel extends Equatable {
  final bool success;
  final WalletTransactionData transaction;

  const WalletTransactionUpdateResponseModel({
    required this.success,
    required this.transaction,
  });

  factory WalletTransactionUpdateResponseModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionUpdateResponseModel(
      success: json['success'] as bool? ?? true,
      transaction: WalletTransactionData.fromJson(json['transaction'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'success': success,
        'transaction': transaction.toJson(),
      };

  @override
  List<Object?> get props => [success, transaction];
}


