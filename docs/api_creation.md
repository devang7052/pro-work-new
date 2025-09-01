// ==============================================================
//  FLUTTER API IMPLEMENTATION TEMPLATE
// ==============================================================

// USE THIS TEMPLATE TO CREATE ANY NEW API IN THE PROJECT
// Replace [FEATURE_NAME] with actual feature name (e.g., user, product, order)
// Replace [API_ENDPOINT] with actual endpoint (e.g., /api/users, /api/products)

// ==============================================================
//  REQUIRED FOLDER STRUCTURE
// ==============================================================

/*
lib/
├── models/
│   ├── [feature_name]_request_model.dart
│   ├── [feature_name]_response_model.dart
│   └── [feature_name]_model.dart (if separate entity model needed)
├── repositories/
│   └── [feature_name]/
│       ├── [feature_name]_repository.dart (abstract)
│       ├── [feature_name]_repository_impl.dart (real API)
│       └── [feature_name]_repository_mock.dart (mock data)
├── features/
│   └── [feature_name]/
│       ├── controller/
│       │   └── [feature_name]_controller.dart
│       └── screens/
│           └── [feature_name]_screen.dart
└── utils/
    └── app_config.dart (add new repository factory)
*/

// ==============================================================
// REQUEST MODEL TEMPLATE
// ==============================================================

// lib/models/[feature_name]_request_model.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part '[feature_name]_request_model.g.dart';

@JsonSerializable()
class [FeatureName]RequestModel extends Equatable {
  // Add your request fields here
  final String field1;
  final int field2;
  final bool? optionalField;

  const [FeatureName]RequestModel({
    required this.field1,
    required this.field2,
    this.optionalField,
  });

  factory [FeatureName]RequestModel.fromJson(Map<String, dynamic> json) => 
    _$[FeatureName]RequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$[FeatureName]RequestModelToJson(this);

  @override
  List<Object?> get props => [field1, field2, optionalField];
}

// ==============================================================
//  RESPONSE MODEL TEMPLATE
// ==============================================================

// lib/models/[feature_name]_response_model.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'error_model.dart';

part '[feature_name]_response_model.g.dart';

@JsonSerializable()
class [FeatureName]ResponseModel extends Equatable {
  final bool success;
  // Add your response fields based on API response structure
  final String? dataId;           // If API returns just ID
  final List<String>? dataIds;    // If API returns list of IDs
  final Map<String, dynamic>? additionalData; // Any extra data

  const [FeatureName]ResponseModel({
    required this.success,
    this.dataId,
    this.dataIds,
    this.additionalData,
  });

  factory [FeatureName]ResponseModel.fromJson(Map<String, dynamic> json) {
    // Customize this based on your actual API response structure
    return [FeatureName]ResponseModel(
      success: json['success'] as bool,
      dataId: json['data'] != null ? json['data']['_id'] as String? : null,
      dataIds: json['dataList'] != null 
        ? (json['dataList'] as List).map((item) => item['_id'] as String).toList()
        : null,
      additionalData: json['additionalData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => _$[FeatureName]ResponseModelToJson(this);

  @override
  List<Object?> get props => [success, dataId, dataIds, additionalData];

  // Helper getters
  bool get hasData => dataId != null || (dataIds != null && dataIds!.isNotEmpty);
  
  [FeatureName]ResponseModel copyWith({
    bool? success,
    String? dataId,
    List<String>? dataIds,
    Map<String, dynamic>? additionalData,
  }) {
    return [FeatureName]ResponseModel(
      success: success ?? this.success,
      dataId: dataId ?? this.dataId,
      dataIds: dataIds ?? this.dataIds,
      additionalData: additionalData ?? this.additionalData,
    );
  }
}

// ==============================================================
//  ABSTRACT REPOSITORY TEMPLATE
// ==============================================================

// lib/repositories/[feature_name]/[feature_name]_repository.dart
import 'package:dartz/dartz.dart';
import '../../models/[feature_name]_request_model.dart';
import '../../models/[feature_name]_response_model.dart';
import '../../models/error_model.dart';

abstract class [FeatureName]Repository {
  /// Main API method - describe what this API does
  /// 
  /// Takes [FeatureName]RequestModel and returns either:
  /// - Right([FeatureName]ResponseModel) on success
  /// - Left(ErrorResponseModel) on failure
  Future<Either<ErrorResponseModel, [FeatureName]ResponseModel>> [methodName]({
    required [FeatureName]RequestModel request,
  });

  /// Alternative method with direct parameters (if needed)
  Future<Either<ErrorResponseModel, [FeatureName]ResponseModel>> [methodName]ByParams({
    required String param1,
    required int param2,
    String? optionalParam,
  });
}

// ==============================================================
//  REAL IMPLEMENTATION TEMPLATE
// ==============================================================

// lib/repositories/[feature_name]/[feature_name]_repository_impl.dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../models/[feature_name]_request_model.dart';
import '../../models/[feature_name]_response_model.dart';
import '../../models/error_model.dart';
import '../../utils/constants/api_constants.dart';
import '[feature_name]_repository.dart';

class [FeatureName]RepositoryImpl implements [FeatureName]Repository {
  final Dio _dio;

  [FeatureName]RepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<Either<ErrorResponseModel, [FeatureName]ResponseModel>> [methodName]({
    required [FeatureName]RequestModel request,
  }) async {
    try {
      final response = await _dio.post(  // or get, put, delete based on API
        '[API_ENDPOINT]',  // e.g., '/api/users', '/api/products'
        data: request.toJson(),
      );

      final apiResponse = [FeatureName]ResponseModel.fromJson(response.data);
      return Right(apiResponse);

    } catch (e) {
      return Left(
        ErrorResponseModel(
          success: false,
          message: '[Feature] operation failed. Please try again.',
          error: ErrorDetails(
            code: '[FEATURE_NAME]_ERROR',
            details: e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ErrorResponseModel, [FeatureName]ResponseModel>> [methodName]ByParams({
    required String param1,
    required int param2,
    String? optionalParam,
  }) async {
    final request = [FeatureName]RequestModel(
      field1: param1,
      field2: param2,
      optionalField: optionalParam != null,
    );
    return await [methodName](request: request);
  }
}

// ==============================================================
//  MOCK IMPLEMENTATION TEMPLATE
// ==============================================================

// lib/repositories/[feature_name]/[feature_name]_repository_mock.dart
import 'package:dartz/dartz.dart';
import '../../models/[feature_name]_request_model.dart';
import '../../models/[feature_name]_response_model.dart';
import '../../models/error_model.dart';
import '[feature_name]_repository.dart';

class [FeatureName]RepositoryMock implements [FeatureName]Repository {
  final Duration _networkDelay;

  [FeatureName]RepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, [FeatureName]ResponseModel>> [methodName]({
    required [FeatureName]RequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Add validation if needed
    if (request.field1.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Field1 is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Field1 cannot be empty',
          ),
        ),
      );
    }

    // Return mock success response
    return Right(
      [FeatureName]ResponseModel(
        success: true,
        dataId: 'mock_id_${DateTime.now().millisecondsSinceEpoch}',
        additionalData: {
          'mockField': 'mockValue',
          'timestamp': DateTime.now().toIso8601String(),
        },
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, [FeatureName]ResponseModel>> [methodName]ByParams({
    required String param1,
    required int param2,
    String? optionalParam,
  }) async {
    final request = [FeatureName]RequestModel(
      field1: param1,
      field2: param2,
      optionalField: optionalParam != null,
    );
    return await [methodName](request: request);
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario',
        'input': {'field1': 'test', 'field2': 123},
        'expected': 'success: true, dataId: present',
      },
      {
        'description': 'Validation error',
        'input': {'field1': '', 'field2': 123},
        'expected': 'Error: VALIDATION_ERROR',
      },
    ];
  }
}


// ==============================================================
// APP CONFIG UPDATE TEMPLATE
// ==============================================================

// Add this to lib/utils/app_config.dart
class AppConfig {
  // ... existing code ...
  
  // Add new repository factory
  static [FeatureName]Repository create[FeatureName]Repository() {
    if (useMockData) {
      return [FeatureName]RepositoryMock(networkDelay: const Duration(milliseconds: 1500));
    } else {
      return [FeatureName]RepositoryImpl(dio: _dio);
    }
  }
}

// ==============================================================
// API CONSTANTS UPDATE TEMPLATE
// ==============================================================

// Add this to lib/utils/constants/api_constants.dart
class ApiConstants {
  // ... existing endpoints ...
  
  // Add new endpoint
  static const String [featureName]Endpoint = '$apiVersion/[feature-name]';
}

// ==============================================================
//  CHECKLIST FOR CREATING NEW API
// ==============================================================

/*
✅ STEP 1: Create Models
   - [feature_name]_request_model.dart
   - [feature_name]_response_model.dart

✅ STEP 2: Create Repository Files
   - [feature_name]_repository.dart (abstract)
   - [feature_name]_repository_impl.dart (real)
   - [feature_name]_repository_mock.dart (mock)

✅ STEP 3: Create Controller
   - [feature_name]_controller.dart

✅ STEP 4: Update App Config
   - Add create[FeatureName]Repository() method

✅ STEP 5: Update API Constants
   - Add endpoint constant

✅ STEP 6: Run Code Generation
   - flutter packages pub run build_runner build --delete-conflicting-outputs

✅ STEP 7: Test with Mock Data
   - Use mock repository first
   - Test all scenarios

✅ STEP 8: Switch to Real API
   - Change USE_MOCK_DATA to false
   - Test with real backend
*/

// ==============================================================
//  EXAMPLE USAGE
// ==============================================================

/*
// Example: User Profile API
// Replace [FeatureName] with "UserProfile"
// Replace [feature_name] with "user_profile"
// Replace [methodName] with "getUserProfile"
// Replace [API_ENDPOINT] with "/api/user/profile"

// Example: Product List API
// Replace [FeatureName] with "Product"
// Replace [feature_name] with "product"
// Replace [methodName] with "getProducts"
// Replace [API_ENDPOINT] with "/api/products"
*/