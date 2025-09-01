// lib/utils/constants/api_constants.dart
class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://your-api-domain.com';
  static const String apiVersion = '/api';
  
  // Auth endpoints
  static const String authBasePath = '$apiVersion/auth';
  static const String loginEndpoint = '$authBasePath/login';
  
  // User Address endpoints
  static const String userAddressEndpoint = '$apiVersion/user-address';
  
  // Worker Search endpoints
  static const String workerSearchEndpoint = '$apiVersion/workers/search';
  static const String workerCountEndpoint = '$apiVersion/workers/count';
  static const String categoryWorkersEndpoint = '$apiVersion/workers/category';
  static const String workerUpdateEndpoint = '$apiVersion/workers';
  static const String workerEndpoint = '$apiVersion/worker';
  
  // User Booking endpoints
  static const String userBookingCountEndpoint = '$apiVersion/user-bookings/count';
  static const String userBookingAddEndpoint = '$apiVersion/user-bookings/add';
  
  // Popular Service endpoints
  static const String popularServiceEndpoint = '$apiVersion/services/popular';
  
  // User Personal endpoints
  static const String userPersonalEndpoint = '$apiVersion/user-personal';
  
  // User Booking endpoints
  static const String userBookingEndpoint = '$apiVersion/user-bookings';
  static const String workerBookingsEndpoint = '$apiVersion/worker-bookings';
  
  // Offers endpoints
  static const String offersEndpoint = '$apiVersion/offers';
  
  // Wallet endpoints
  static const String walletBalanceEndpoint = '$apiVersion/wallet/balance';
  static const String walletTransactionEndpoint = '$apiVersion/wallet/transactions';
  static const String walletBalanceUpdateEndpoint = '$apiVersion/wallet/balance/update';
  static const String walletTransactionUpdateEndpoint = '$apiVersion/wallet/transactions/update';
  
  // Worker Service endpoints
  static const String workerServiceEndpoint = '$apiVersion/worker-service';
  
  // Worker Review endpoints
  static const String workerReviewEndpoint = '$apiVersion/worker-review';
  
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Status codes
  static const int successCode = 200;
  static const int createdCode = 201;
  static const int badRequestCode = 400;
  static const int unauthorizedCode = 401;
  static const int forbiddenCode = 403;
  static const int notFoundCode = 404;
  static const int internalServerErrorCode = 500;
}