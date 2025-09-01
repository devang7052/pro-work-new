import 'package:dio/dio.dart';
import 'package:proworkandroidapp/repository/authentication/auth_repository.dart';
import 'package:proworkandroidapp/repository/authentication/auth_repository_impl.dart';
import 'package:proworkandroidapp/repository/authentication/auth_repository_mock.dart';
import 'package:proworkandroidapp/repository/user_address/user_address_repository.dart';
import 'package:proworkandroidapp/repository/user_address/user_address_repository_impl.dart';
import 'package:proworkandroidapp/repository/user_address/user_address_repository_mock.dart';
import 'package:proworkandroidapp/repository/worker/worker_repository.dart';
import 'package:proworkandroidapp/repository/worker/worker_repository_impl.dart';
import 'package:proworkandroidapp/repository/worker/worker_repository_mock.dart';
import 'package:proworkandroidapp/repository/user_booking_count/user_booking_count_repository.dart';
import 'package:proworkandroidapp/repository/user_booking_count/user_booking_count_repository_impl.dart';
import 'package:proworkandroidapp/repository/user_booking_count/user_booking_count_repository_mock.dart';
import 'package:proworkandroidapp/repository/popular_service/popular_service_repository.dart';
import 'package:proworkandroidapp/repository/popular_service/popular_service_repository_impl.dart';
import 'package:proworkandroidapp/repository/popular_service/popular_service_repository_mock.dart';
import 'package:proworkandroidapp/repository/user_personal/user_personal_repository.dart';
import 'package:proworkandroidapp/repository/user_personal/user_personal_repository_impl.dart';
import 'package:proworkandroidapp/repository/user_personal/user_personal_repository_mock.dart';
import 'package:proworkandroidapp/repository/offers/offers_repository.dart';
import 'package:proworkandroidapp/repository/offers/offers_repository_impl.dart';
import 'package:proworkandroidapp/repository/offers/offers_repository_mock.dart';
import 'package:proworkandroidapp/repository/user_booking/user_booking_repository.dart';
import 'package:proworkandroidapp/repository/user_booking/user_booking_repository_impl.dart';
import 'package:proworkandroidapp/repository/user_booking/user_booking_repository_mock.dart';
import 'package:proworkandroidapp/repository/wallet/wallet_repository.dart';
import 'package:proworkandroidapp/repository/wallet/wallet_repository_impl.dart';
import 'package:proworkandroidapp/repository/wallet/wallet_repository_mock.dart';
import 'package:proworkandroidapp/repository/worker_service/worker_service_repository.dart';
import 'package:proworkandroidapp/repository/worker_service/worker_service_repository_impl.dart';
import 'package:proworkandroidapp/repository/worker_service/worker_service_repository_mock.dart';
import 'package:proworkandroidapp/repository/worker_review/worker_review_repository.dart';
import 'package:proworkandroidapp/repository/worker_review/worker_review_repository_impl.dart';
import 'package:proworkandroidapp/repository/worker_review/worker_review_repository_mock.dart';

import 'package:proworkandroidapp/services/otp/otp_service.dart';
import 'constants/api_constants.dart';

class AppConfig {
  // Environment flag
  static const bool useMockData = bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);
  
  // Dio instance (shared across app)
  static final Dio _dio = _createDio();
  
  // Create configured Dio
  static Dio _createDio() {
    final dio = Dio();
    
    dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: ApiConstants.defaultHeaders,
    );
    
    // Add logging in debug mode
    if (const bool.fromEnvironment('dart.vm.product') == false) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
          error: true,
        ),
      );
    }
    
    return dio;
  }
  
  // Get Dio instance
  static Dio get dio => _dio;
  
  // Create AuthRepository based on environment
  static AuthRepository createAuthRepository() {
    if (useMockData) {
      return AuthRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return AuthRepositoryImpl(dio: _dio);
    }
  }

  // Create OtpService based on environment  
  static OtpService createOtpService() {
    if (useMockData) {
      return OtpServiceMock(networkDelay: const Duration(milliseconds: 1200));
    } else {
      return OtpServiceImpl(networkDelay: const Duration(milliseconds: 1500));
    }
  }

  // Create UserAddressRepository based on environment
  static UserAddressRepository createUserAddressRepository() {
    if (useMockData) {
      return UserAddressRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return UserAddressRepositoryImpl(dio: _dio);
    }
  }

  // Create WorkerSearchRepository based on environment (also handles category workers)
  static WorkerRepository createWorkerRepository() {
    if (useMockData) {
      return WorkerRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return WorkerRepositoryImpl(dio: _dio);
    }
  }

  // Create UserBookingCountRepository based on environment
  static UserBookingCountRepository createUserBookingCountRepository() {
    if (useMockData) {
      return UserBookingCountRepositoryMock(networkDelay: const Duration(milliseconds: 1000));
    } else {
      return UserBookingCountRepositoryImpl(dio: _dio);
    }
  }

  // Create PopularServiceRepository based on environment
  static PopularServiceRepository createPopularServiceRepository() {
    if (useMockData) {
      return PopularServiceRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return PopularServiceRepositoryImpl(dio: _dio);
    }
  }

  // Create UserPersonalRepository based on environment
  static UserPersonalRepository createUserPersonalRepository() {
    if (useMockData) {
      return UserPersonalRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return UserPersonalRepositoryImpl(dio: _dio);
    }
  }

  // Create OffersRepository based on environment
  static OffersRepository createOffersRepository() {
    if (useMockData) {
      return OffersRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return OffersRepositoryImpl(dio: _dio);
    }
  }

  // Create UserBookingRepository based on environment
  static UserBookingRepository createUserBookingRepository() {
    if (useMockData) {
      return UserBookingRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return UserBookingRepositoryImpl(dio: _dio);
    }
  }

  // Create WalletRepository based on environment
  static WalletRepository createWalletRepository() {
    if (useMockData) {
      return WalletRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return WalletRepositoryImpl(dio: _dio);
    }
  }

  // Create WorkerServiceRepository based on environment
  static WorkerServiceRepository createWorkerServiceRepository() {
    if (useMockData) {
      return WorkerServiceRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return WorkerServiceRepositoryImpl(dio: _dio);
    }
  }

  // Create WorkerReviewRepository based on environment
  static WorkerReviewRepository createWorkerReviewRepository() {
    if (useMockData) {
      return WorkerReviewRepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return WorkerReviewRepositoryImpl(dio: _dio);
    }
  }

}
