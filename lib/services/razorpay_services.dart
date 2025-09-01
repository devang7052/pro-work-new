import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../key.dart';

class RazorpayService {
  static const String _baseUrl = 'https://api.razorpay.com/v1';

  final Dio _dio;
  Razorpay? _razorpay;

  RazorpayService({Dio? dio}) : _dio = dio ?? Dio(BaseOptions(baseUrl: _baseUrl));

  Map<String, String> _basicAuthHeader() {
    final String credentials = '$razorpayKeyId:$razorpayKeySecret';
    final String encoded = base64Encode(utf8.encode(credentials));
    return {'Authorization': 'Basic $encoded'};
  }

  Future<Map<String, dynamic>> createOrder({
    required int amount,
    required String currency,
    Map<String, dynamic>? customerDetails,
    String? receipt,
  }) async {
    final Map<String, dynamic> payload = <String, dynamic>{
      'amount': amount,
      'currency': currency,
      if (receipt != null && receipt.isNotEmpty) 'receipt': receipt,
      if (customerDetails != null && customerDetails.isNotEmpty) 'notes': customerDetails,
    };

    final Response<dynamic> response = await _dio.post(
      '/orders',
      data: payload,
      options: Options(headers: _basicAuthHeader()),
    );

    final Map<String, dynamic> data = Map<String, dynamic>.from(response.data as Map);

    return <String, dynamic>{
      'order_id': data['id'],
      'amount': data['amount'],
      'currency': data['currency'],
      'key_id': razorpayKeyId,
    };
  }

  Future<Map<String, dynamic>> startPayment({
    required int amount,
    String currency = 'INR',
    Map<String, dynamic>? customerDetails,
    String? receipt,
  }) async {
    final Map<String, dynamic> order = await createOrder(
      amount: amount,
      currency: currency,
      customerDetails: customerDetails,
      receipt: receipt,
    );

    final Map<String, Object?> options = <String, Object?>{
      'key': order['key_id'],
      'amount': order['amount'],
      'currency': order['currency'],
      'order_id': order['order_id'],
      if (customerDetails != null && customerDetails.isNotEmpty) 'prefill': <String, String?>{
        'contact': customerDetails['customer_phone'] as String?,
        'email': customerDetails['customer_email'] as String?,
        'name': customerDetails['customer_name'] as String?,
      },
      'theme': <String, String>{'color': '#33816C'},
    };

    _razorpay = Razorpay();

    final Completer<Map<String, dynamic>> completer = Completer<Map<String, dynamic>>();

    void clear() {
      try {
        _razorpay?.clear();
      } catch (_) {}
      _razorpay = null;
    }

    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) async {
      final Map<String, dynamic> verification = verifyPayment(
        paymentId: response.paymentId ?? '',
        orderId: response.orderId ?? '',
        signature: response.signature ?? '',
      );
      if (!completer.isCompleted) {
        completer.complete(<String, dynamic>{
          'success': verification['success'] == true,
          'payment_id': response.paymentId,
          'order_id': response.orderId,
          'signature': response.signature,
        });
      }
      clear();
    });

    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      if (!completer.isCompleted) {
        completer.complete(<String, dynamic>{
          'success': false,
          'code': response.code,
          'message': response.message,
        });
      }
      clear();
    });

    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {
      if (!completer.isCompleted) {
        completer.complete(<String, dynamic>{
          'success': false,
          'message': 'External wallet flow not supported',
        });
      }
      clear();
    });

    _razorpay!.open(options);

    return completer.future;
  }

  Map<String, dynamic> verifyPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) {
    final String payload = '$orderId|$paymentId';
    final Hmac hmacSha256 = Hmac(sha256, utf8.encode(razorpayKeySecret));
    final Digest digest = hmacSha256.convert(utf8.encode(payload));
    final String expectedSignature = digest.toString();

    final bool isValid = expectedSignature == signature;

    return <String, dynamic>{
      'success': isValid,
      'expected_signature': expectedSignature,
    };
  }

  /// Create a payout/transfer to bank account
  /// In a real implementation, this would use Razorpay X (RazorpayX) API for payouts
  /// For now, we'll simulate the transfer process
  Future<Map<String, dynamic>> createPayout({
    required int amount,
    required String currency,
    required Map<String, dynamic> bankAccountDetails,
    String? purpose,
    String? reference,
  }) async {
    try {
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 2));
      
      // In a real implementation, you would call Razorpay X API:
      // POST https://api.razorpay.com/v1/payouts
      // with bank account details, amount, etc.
      
      // For now, we'll simulate a successful payout
      // In production, you need to:
      // 1. Verify bank account details
      // 2. Create fund account if needed
      // 3. Create the actual payout
      
      // In production, this payload would be sent to Razorpay X API
      // final Map<String, dynamic> payload = <String, dynamic>{
      //   'account_number': '2323230000000000', // Your business account
      //   'amount': amount,
      //   'currency': currency,
      //   'mode': 'IMPS', // or NEFT, RTGS
      //   'purpose': purpose ?? 'payout',
      //   'queue_if_low_balance': true,
      //   'reference_id': reference ?? 'ref_${DateTime.now().millisecondsSinceEpoch}',
      //   'fund_account': <String, dynamic>{
      //     'account_type': 'bank_account',
      //     'bank_account': bankAccountDetails,
      //   },
      // };

      // Simulate successful response
      return <String, dynamic>{
        'success': true,
        'payout_id': 'pout_${DateTime.now().millisecondsSinceEpoch}',
        'amount': amount,
        'currency': currency,
        'status': 'processing',
        'utr': 'UTR${DateTime.now().millisecondsSinceEpoch}',
        'message': 'Payout initiated successfully',
      };
      
    } catch (e) {
      return <String, dynamic>{
        'success': false,
        'message': 'Payout failed: $e',
      };
    }
  }

  /// Start withdrawal process with custom bank details collection
  Future<Map<String, dynamic>> startWithdrawalWithBankDetails({
    required int amount,
    String currency = 'INR',
    String? purpose,
    required BuildContext context,
  }) async {
    try {
      // Collect bank details using custom form
      final Map<String, dynamic>? bankDetails = await _showBankDetailsForm(context);
      if (bankDetails == null) {
        return <String, dynamic>{
          'success': false,
          'message': 'Bank details collection cancelled',
        };
      }

      // Create withdrawal order
      final Map<String, dynamic> order = await createWithdrawalOrder(
        amount: amount,
        currency: currency,
        purpose: purpose,
      );

      // Process withdrawal with collected bank details
      final Map<String, dynamic> result = await _processWithdrawalWithDetails(
        order: order,
        paymentId: 'withdraw_${DateTime.now().millisecondsSinceEpoch}',
        bankDetails: bankDetails,
      );
      
      return result;
    } catch (e) {
      return <String, dynamic>{
        'success': false,
        'message': 'Withdrawal error: $e',
      };
    }
  }

  /// Show custom bank details collection form
  Future<Map<String, dynamic>?> _showBankDetailsForm(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController accountController = TextEditingController();
    final TextEditingController ifscController = TextEditingController();
    final TextEditingController bankController = TextEditingController();

    return await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.account_balance, color: Color(0xFF33816C)),
              SizedBox(width: 8),
              Text('Bank Details'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Enter your bank account details for withdrawal',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Account Holder Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: accountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Account Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance_wallet),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: ifscController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'IFSC Code',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.code),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: bankController,
                  decoration: InputDecoration(
                    labelText: 'Bank Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final account = accountController.text.trim();
                final ifsc = ifscController.text.trim();
                final bank = bankController.text.trim();

                if (name.isEmpty || account.isEmpty || ifsc.isEmpty || bank.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please fill all fields'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                Navigator.of(context).pop(<String, dynamic>{
                  'name': name,
                  'account_number': account,
                  'ifsc': ifsc,
                  'bank_name': bank,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF33816C),
                foregroundColor: Colors.white,
              ),
              child: Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  /// Create withdrawal order (test API)
  Future<Map<String, dynamic>> createWithdrawalOrder({
    required int amount,
    required String currency,
    String? purpose,
  }) async {
    try {
      // Simulate creating withdrawal order
      await Future.delayed(const Duration(seconds: 1));
      
      return <String, dynamic>{
        'order_id': 'withdraw_${DateTime.now().millisecondsSinceEpoch}',
        'amount': amount,
        'currency': currency,
        'key_id': razorpayKeyId,
        'purpose': purpose ?? 'worker_withdrawal',
      };
    } catch (e) {
      throw Exception('Failed to create withdrawal order: $e');
    }
  }

  // Note: Removed _openWithdrawalScreen method as Razorpay payment screen
  // is not suitable for withdrawals (it's for receiving payments, not sending money)

  // Note: Removed _extractBankDetailsFromResponse as it's no longer needed
  // Bank details are now collected through custom form

  /// Process withdrawal with collected bank details
  Future<Map<String, dynamic>> _processWithdrawalWithDetails({
    required Map<String, dynamic> order,
    required String paymentId,
    required Map<String, dynamic> bankDetails,
  }) async {
    try {
      // Simulate processing time
      await Future.delayed(const Duration(seconds: 2));
      
      // In a real implementation, you would:
      // 1. Create contact with bank details
      // 2. Create fund account
      // 3. Process the payout
      
      return <String, dynamic>{
        'success': true,
        'payout_id': 'pout_${DateTime.now().millisecondsSinceEpoch}',
        'amount': order['amount'],
        'currency': order['currency'],
        'status': 'processing',
        'utr': 'UTR${DateTime.now().millisecondsSinceEpoch}',
        'message': 'Withdrawal initiated successfully',
        'bank_details': bankDetails,
        'payment_id': paymentId,
      };
    } catch (e) {
      return <String, dynamic>{
        'success': false,
        'message': 'Failed to process withdrawal: $e',
      };
    }
  }

  /// Start withdrawal process - prompts user for bank details and initiates transfer
  Future<Map<String, dynamic>> startWithdrawal({
    required int amount,
    String currency = 'INR',
    Map<String, dynamic>? bankAccountDetails,
    String? purpose,
  }) async {
    try {
      // In a real app, bank details would be pre-saved or collected from user
      // For simulation, we'll use default details if not provided
      final Map<String, dynamic> defaultBankDetails = bankAccountDetails ?? <String, dynamic>{
        'name': 'Worker Account',
        'ifsc': 'SBIN0007679',
        'account_number': '38479384793847',
      };

      final Map<String, dynamic> result = await createPayout(
        amount: amount,
        currency: currency,
        bankAccountDetails: defaultBankDetails,
        purpose: purpose ?? 'worker_withdrawal',
        reference: 'withdraw_${DateTime.now().millisecondsSinceEpoch}',
      );

      return result;
    } catch (e) {
      return <String, dynamic>{
        'success': false,
        'message': 'Withdrawal error: $e',
      };
    }
  }

  void dispose() {
    try {
      _razorpay?.clear();
    } catch (_) {}
    _razorpay = null;
  }
}


