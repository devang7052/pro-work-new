import 'package:dartz/dartz.dart';
import '../../models/worker_search/worker_search_request_model.dart';
import '../../models/worker_search/worker_search_response_model.dart';
import '../../models/worker_search/worker_count_request_model.dart';
import '../../models/worker_search/worker_count_response_model.dart';
import '../../models/authentication/error_model.dart';
import '../../models/worker_model/worker_model.dart';
import 'worker_repository.dart';

class WorkerRepositoryMock implements WorkerRepository {
  final Duration _networkDelay;

  WorkerRepositoryMock({Duration? networkDelay})
    : _networkDelay = networkDelay ?? const Duration(milliseconds: 150);

  @override
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>> searchWorkers({
    required WorkerSearchRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Generate mock workers based on query
    final mockWorkers = _generateMockWorkers(request);

    // Calculate pagination
    final totalCount = _getTotalMockCount(request);
    final totalPages = (totalCount / request.limit).ceil();

    return Right(
      WorkerSearchResponseModel(
        success: true,
        workers: mockWorkers,
        pagination: PaginationData(
          currentPage: request.page,
          totalPages: totalPages,
          totalCount: totalCount,
          limit: request.limit,
          hasNext: request.page < totalPages,
          hasPrev: request.page > 1,
        ),
        message: 'Workers found successfully',
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>>
  searchWorkersByParams({String? query, int page = 1, int limit = 5}) async {
    final request = WorkerSearchRequestModel(
      query: query,
      page: page,
      limit: limit,
    );
    return await searchWorkers(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerCountResponseModel>> getWorkerCount({
    required WorkerCountRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Simulate error scenarios (5% chance)
    if (DateTime.now().millisecond % 20 == 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Worker count fetch failed',
          error: ErrorDetails(
            code: 'WORKER_COUNT_ERROR',
            details: 'Mock network simulation error',
          ),
        ),
      );
    }

    // Mock worker counts for different categories
    final Map<String, int> categoryWorkerCounts = {
      'painter': 45,
      'plumber': 38,
      'carpenter': 52,
      'house help': 67,
      'electrician': 34,
      'priest': 12,
      'tutor': 89,
      'beautician': 41,
    };

    final normalizedCategory = request.category.toLowerCase();
    final count = categoryWorkerCounts[normalizedCategory] ?? 0;

    return Right(
      WorkerCountResponseModel(
        status: 'success',
        message: 'Worker count retrieved successfully',
        data: WorkerCountData(category: request.category, count: count),
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WorkerCountResponseModel>>
  getWorkerCountByCategory({required String category}) async {
    final request = WorkerCountRequestModel(category: category);
    return await getWorkerCount(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerSearchResponseModel>>
  getWorkersByCategory({
    required String serviceType,
    int page = 1,
    int limit = 10,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation
    if (serviceType.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Service type is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Service type cannot be empty',
          ),
        ),
      );
    }

    // Generate mock workers based on service type
    final workers = _generateMockWorkersByCategory(serviceType, page, limit);

    // Calculate pagination
    final totalCount = _getTotalCountForCategory(serviceType);
    final totalPages = (totalCount / limit).ceil();

    return Right(
      WorkerSearchResponseModel(
        success: true,
        workers: workers,
        pagination: PaginationData(
          currentPage: page,
          totalPages: totalPages,
          totalCount: totalCount,
          limit: limit,
          hasNext: page < totalPages,
          hasPrev: page > 1,
        ),
        message: 'Workers fetched successfully',
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WorkerModel>> updateWorker({
    required WorkerModel worker,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation checks
    if (worker.id.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Worker ID is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Worker ID cannot be empty',
          ),
        ),
      );
    }

    if (worker.shopName.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Shop name is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Shop name cannot be empty',
          ),
        ),
      );
    }

    if (worker.shopPhoneNumber.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Phone number is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Phone number cannot be empty',
          ),
        ),
      );
    }

    // Simulate error scenarios (15% chance)
    if (DateTime.now().millisecond % 7 == 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Failed to update worker details',
          error: ErrorDetails(
            code: 'UPDATE_ERROR',
            details: 'Mock network simulation error during update',
          ),
        ),
      );
    }

    // Simulate worker not found scenario (5% chance)
    if (DateTime.now().millisecond % 20 == 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Worker not found',
          error: ErrorDetails(
            code: 'NOT_FOUND',
            details: 'Worker with the provided ID does not exist',
          ),
        ),
      );
    }

    // Simulate successful update
    // Return the updated worker model with a timestamp to indicate it was updated
    final updatedWorker = worker.copyWith(
      // You can add any additional fields that might be updated by the server
      // For example, adding an updatedAt timestamp
    );

    return Right(updatedWorker);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerModel>> getWorkerByUserId({
    required String userId,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Simulate error scenarios (10% chance)
    if (DateTime.now().millisecond % 10 == 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Network error occurred',
          error: ErrorDetails(
            code: 'NETWORK_ERROR',
            details: 'Mock network simulation error',
          ),
        ),
      );
    }

    // Always return the same mock worker data regardless of userId
    // This simulates a real scenario where any valid userId returns worker data
    final workerData =
        _getMockWorkerData().first; // Return first worker from mock data

    // Simulate successful retrieval
    return Right(workerData);
  }

  List<WorkerModel> _generateMockWorkers(WorkerSearchRequestModel request) {
    final mockData = _getMockWorkerData();

    // Filter based on request parameters
    var filteredData =
        mockData.where((worker) {
          bool matches = true;

          if (request.query != null && request.query!.isNotEmpty) {
            final query = request.query!.toLowerCase();
            matches =
                matches &&
                (worker.shopName.toLowerCase().contains(query) ||
                    worker.shopCategory.toLowerCase().contains(query) ||
                    worker.fullName.toLowerCase().contains(query));
          }

          return matches;
        }).toList();

    // Apply pagination
    final startIndex = (request.page - 1) * request.limit;
    final endIndex = startIndex + request.limit;

    if (startIndex >= filteredData.length) return [];

    return filteredData.sublist(
      startIndex,
      endIndex > filteredData.length ? filteredData.length : endIndex,
    );
  }

  int _getTotalMockCount(WorkerSearchRequestModel request) {
    final mockData = _getMockWorkerData();

    return mockData.where((worker) {
      bool matches = true;

      if (request.query != null && request.query!.isNotEmpty) {
        final query = request.query!.toLowerCase();
        matches =
            matches &&
            (worker.shopName.toLowerCase().contains(query) ||
                worker.shopCategory.toLowerCase().contains(query) ||
                worker.fullName.toLowerCase().contains(query));
      }

      return matches;
    }).length;
  }

  List<WorkerModel> _getMockWorkerData() {
    return [
      WorkerModel(
        id: '507f1f77bcf86cd799439011',
        ownerAadharCardFront: 'https://example.com/aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/shop1_1.jpg',
        shopPhoto2: 'https://example.com/shop1_2.jpg',
        shopPhoto3: 'https://example.com/shop1_3.jpg',
        shopName: 'Sharma Electricals',
        shopDescription: 'Professional electrical services for home and office',
        shopAddress: '123 Main Street, Civil Lines',
        shopCategory: 'Electrician',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Rajesh Sharma',
        shopEmail: 'rajesh@sharmaelectricals.com',
        shopPhoneNumber: '9876543210',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_123',
      ),
      WorkerModel(
        id: '507f1f77bcf86cd799439012',
        ownerAadharCardFront: 'https://example.com/aadhar_front_2.jpg',
        ownerAadharCardBack: 'https://example.com/aadhar_back_2.jpg',
        shopPhoto1: 'https://example.com/shop2_1.jpg',
        shopPhoto2: 'https://example.com/shop2_2.jpg',
        shopPhoto3: 'https://example.com/shop2_3.jpg',
        shopName: 'Kumar Plumbing Works',
        shopDescription: 'Expert plumbing solutions and repairs',
        shopAddress: '456 Park Avenue, Naini',
        shopCategory: 'Plumber',
        areas: [Area.naini],
        city: City.prayagraj,
        fullName: 'Suresh Kumar',
        shopEmail: 'suresh@kumarplumbing.com',
        shopPhoneNumber: '9876543211',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_124',
      ),
      WorkerModel(
        id: '507f1f77bcf86cd799439013',
        ownerAadharCardFront: 'https://example.com/aadhar_front_3.jpg',
        ownerAadharCardBack: 'https://example.com/aadhar_back_3.jpg',
        shopPhoto1: 'https://example.com/shop3_1.jpg',
        shopPhoto2: 'https://example.com/shop3_2.jpg',
        shopPhoto3: 'https://example.com/shop3_3.jpg',
        shopName: 'Modern Carpentry',
        shopDescription: 'Custom furniture and woodwork',
        shopAddress: '789 Garden Road, Mama Bhanja',
        shopCategory: 'Carpenter',
        areas: [Area.mamaBhanja],
        city: City.prayagraj,
        fullName: 'Amit Singh',
        shopEmail: 'amit@moderncarpentry.com',
        shopPhoneNumber: '9876543212',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_125',
      ),
      WorkerModel(
        id: '507f1f77bcf86cd799439014',
        ownerAadharCardFront: 'https://example.com/aadhar_front_4.jpg',
        ownerAadharCardBack: 'https://example.com/aadhar_back_4.jpg',
        shopPhoto1: 'https://example.com/shop4_1.jpg',
        shopPhoto2: 'https://example.com/shop4_2.jpg',
        shopPhoto3: 'https://example.com/shop4_3.jpg',
        shopName: 'Beauty Parlour Express',
        shopDescription: 'Professional beauty and grooming services',
        shopAddress: '321 Mall Road, Civil Lines',
        shopCategory: 'Beautician',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Priya Verma',
        shopEmail: 'priya@beautyexpress.com',
        shopPhoneNumber: '9876543213',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_126',
      ),
      WorkerModel(
        id: '507f1f77bcf86cd799439015',
        ownerAadharCardFront: 'https://example.com/aadhar_front_5.jpg',
        ownerAadharCardBack: 'https://example.com/aadhar_back_5.jpg',
        shopPhoto1: 'https://example.com/shop5_1.jpg',
        shopPhoto2: 'https://example.com/shop5_2.jpg',
        shopPhoto3: 'https://example.com/shop5_3.jpg',
        shopName: 'Home Painting Services',
        shopDescription: 'Interior and exterior painting solutions',
        shopAddress: '654 Colony Road, Jhunsi',
        shopCategory: 'Painter',
        areas: [Area.jhunsi],
        city: City.prayagraj,
        fullName: 'Vikash Gupta',
        shopEmail: 'vikash@homepainting.com',
        shopPhoneNumber: '9876543214',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_127',
      ),
      WorkerModel(
        id: '507f1f77bcf86cd799439016',
        ownerAadharCardFront: 'https://example.com/aadhar_front_6.jpg',
        ownerAadharCardBack: 'https://example.com/aadhar_back_6.jpg',
        shopPhoto1: 'https://example.com/shop6_1.jpg',
        shopPhoto2: 'https://example.com/shop6_2.jpg',
        shopPhoto3: 'https://example.com/shop6_3.jpg',
        shopName: 'Elite Tutoring Center',
        shopDescription: 'Quality education and academic support',
        shopAddress: '987 School Street, Naini',
        shopCategory: 'Tutor',
        areas: [Area.naini],
        city: City.prayagraj,
        fullName: 'Dr. Sandeep Mishra',
        shopEmail: 'sandeep@elitetutoring.com',
        shopPhoneNumber: '9876543215',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_128',
      ),
    ];
  }

  List<WorkerModel> _generateMockWorkersByCategory(
    String serviceType,
    int page,
    int limit,
  ) {
    final workers = <WorkerModel>[];
    final startIndex = (page - 1) * limit;

    final mockData = _getMockDataForCategory(serviceType);
    final endIndex = (startIndex + limit).clamp(0, mockData.length);

    for (int i = startIndex; i < endIndex; i++) {
      if (i < mockData.length) {
        workers.add(mockData[i]);
      }
    }

    return workers;
  }

  int _getTotalCountForCategory(String serviceType) {
    return _getMockDataForCategory(serviceType).length;
  }

  List<WorkerModel> _getMockDataForCategory(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'plumber':
        return _getPlumberData();
      case 'electrician':
        return _getElectricianData();
      case 'carpenter':
        return _getCarpenterData();
      case 'painter':
        return _getPainterData();
      case 'beautician':
        return _getBeauticianData();
      case 'tutor':
        return _getTutorData();
      case 'househelp':
        return _getHousehelpData();
      case 'priest':
        return _getPriestData();
      default:
        return _getPlumberData(); // Default fallback
    }
  }

  List<WorkerModel> _getPlumberData() {
    return [
      WorkerModel(
        id: 'plumber_1',
        ownerAadharCardFront: 'https://example.com/plumber_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/plumber_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/plumber1.jpg',
        shopPhoto2: 'https://example.com/plumber1_2.jpg',
        shopPhoto3: 'https://example.com/plumber1_3.jpg',
        shopName: 'Quick Fix Plumbing',
        shopDescription:
            'Professional plumbing services for residential and commercial needs',
        shopAddress: '123 Civil Lines, Prayagraj',
        shopCategory: 'Plumber',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Raj Kumar',
        shopEmail: 'raj@quickfixplumbing.com',
        shopPhoneNumber: '+91 9876543210',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_plumber_1',
      ),
      WorkerModel(
        id: 'plumber_2',
        ownerAadharCardFront: 'https://example.com/plumber_aadhar_front_2.jpg',
        ownerAadharCardBack: 'https://example.com/plumber_aadhar_back_2.jpg',
        shopPhoto1: 'https://example.com/plumber2.jpg',
        shopPhoto2: 'https://example.com/plumber2_2.jpg',
        shopPhoto3: 'https://example.com/plumber2_3.jpg',
        shopName: 'Expert Pipe Works',
        shopDescription: 'Specialized in pipe installations and repairs',
        shopAddress: '456 Naini, Prayagraj',
        shopCategory: 'Plumber',
        areas: [Area.naini],
        city: City.prayagraj,
        fullName: 'Amit Singh',
        shopEmail: 'amit@expertpipe.com',
        shopPhoneNumber: '+91 9876543211',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_plumber_2',
      ),
      WorkerModel(
        id: 'plumber_3',
        ownerAadharCardFront: 'https://example.com/plumber_aadhar_front_3.jpg',
        ownerAadharCardBack: 'https://example.com/plumber_aadhar_back_3.jpg',
        shopPhoto1: 'https://example.com/plumber3.jpg',
        shopPhoto2: 'https://example.com/plumber3_2.jpg',
        shopPhoto3: 'https://example.com/plumber3_3.jpg',
        shopName: 'Water Works Pro',
        shopDescription: 'Complete water solution services',
        shopAddress: '789 Mama Bhanja, Prayagraj',
        shopCategory: 'Plumber',
        areas: [Area.mamaBhanja],
        city: City.prayagraj,
        fullName: 'Suresh Yadav',
        shopEmail: 'suresh@waterworks.com',
        shopPhoneNumber: '+91 9876543212',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_plumber_3',
      ),
    ];
  }

  List<WorkerModel> _getElectricianData() {
    return [
      WorkerModel(
        id: 'electrician_1',
        ownerAadharCardFront: 'https://example.com/elec_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/elec_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/electrician1.jpg',
        shopPhoto2: 'https://example.com/electrician1_2.jpg',
        shopPhoto3: 'https://example.com/electrician1_3.jpg',
        shopName: 'Voltage Masters',
        shopDescription: 'Electrical installations and repairs',
        shopAddress: '123 Civil Lines, Prayagraj',
        shopCategory: 'Electrician',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Vikram Sharma',
        shopEmail: 'vikram@voltagemasters.com',
        shopPhoneNumber: '+91 9876543220',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_electrician_1',
      ),
      WorkerModel(
        id: 'electrician_2',
        ownerAadharCardFront: 'https://example.com/elec_aadhar_front_2.jpg',
        ownerAadharCardBack: 'https://example.com/elec_aadhar_back_2.jpg',
        shopPhoto1: 'https://example.com/electrician2.jpg',
        shopPhoto2: 'https://example.com/electrician2_2.jpg',
        shopPhoto3: 'https://example.com/electrician2_3.jpg',
        shopName: 'Power Solutions',
        shopDescription: 'Complete electrical services',
        shopAddress: '456 Jhunsi, Prayagraj',
        shopCategory: 'Electrician',
        areas: [Area.jhunsi],
        city: City.prayagraj,
        fullName: 'Ravi Kumar',
        shopEmail: 'ravi@powersolutions.com',
        shopPhoneNumber: '+91 9876543221',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_electrician_2',
      ),
    ];
  }

  List<WorkerModel> _getCarpenterData() {
    return [
      WorkerModel(
        id: 'carpenter_1',
        ownerAadharCardFront: 'https://example.com/carp_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/carp_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/carpenter1.jpg',
        shopPhoto2: 'https://example.com/carpenter1_2.jpg',
        shopPhoto3: 'https://example.com/carpenter1_3.jpg',
        shopName: 'Wood Craft Studio',
        shopDescription: 'Custom furniture and woodworking',
        shopAddress: '123 Civil Lines, Prayagraj',
        shopCategory: 'Carpenter',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Ramesh Gupta',
        shopEmail: 'ramesh@woodcraft.com',
        shopPhoneNumber: '+91 9876543230',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_carpenter_1',
      ),
    ];
  }

  List<WorkerModel> _getPainterData() {
    return [
      WorkerModel(
        id: 'painter_1',
        ownerAadharCardFront: 'https://example.com/paint_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/paint_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/painter1.jpg',
        shopPhoto2: 'https://example.com/painter1_2.jpg',
        shopPhoto3: 'https://example.com/painter1_3.jpg',
        shopName: 'Color Magic',
        shopDescription: 'Professional painting services',
        shopAddress: '123 Naini, Prayagraj',
        shopCategory: 'Painter',
        areas: [Area.naini],
        city: City.prayagraj,
        fullName: 'Sunil Kumar',
        shopEmail: 'sunil@colormagic.com',
        shopPhoneNumber: '+91 9876543240',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_painter_1',
      ),
    ];
  }

  List<WorkerModel> _getBeauticianData() {
    return [
      WorkerModel(
        id: 'beautician_1',
        ownerAadharCardFront: 'https://example.com/beauty_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/beauty_aadhar_back_1.jpg',
        shopPhoto1:
            'https://tse3.mm.bing.net/th/id/OIP.QAP2ZE2pzvPtK1DLFYxbmAAAAA?pid=Api&P=0&h=220',
        shopPhoto2: 'https://example.com/beautician1_2.jpg',
        shopPhoto3: 'https://example.com/beautician1_3.jpg',
        shopName: 'Glamour Studio',
        shopDescription: 'Professional beauty services',
        shopAddress: '123 Civil Lines, Prayagraj',
        shopCategory: 'Beautician',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Priya Sharma',
        shopEmail: 'priya@glamourstudio.com',
        shopPhoneNumber: '+91 9876543250',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_beautician_1',
      ),
    ];
  }

  List<WorkerModel> _getTutorData() {
    return [
      WorkerModel(
        id: 'tutor_1',
        ownerAadharCardFront: 'https://example.com/tutor_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/tutor_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/tutor1.jpg',
        shopPhoto2: 'https://example.com/tutor1_2.jpg',
        shopPhoto3: 'https://example.com/tutor1_3.jpg',
        shopName: 'Knowledge Hub',
        shopDescription: 'Academic tutoring services',
        shopAddress: '123 Mama Bhanja, Prayagraj',
        shopCategory: 'Tutor',
        areas: [Area.mamaBhanja],
        city: City.prayagraj,
        fullName: 'Dr. Anjali Singh',
        shopEmail: 'anjali@knowledgehub.com',
        shopPhoneNumber: '+91 9876543260',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_tutor_1',
      ),
    ];
  }

  List<WorkerModel> _getHousehelpData() {
    return [
      WorkerModel(
        id: 'househelp_1',
        ownerAadharCardFront: 'https://example.com/house_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/house_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/househelp1.jpg',
        shopPhoto2: 'https://example.com/househelp1_2.jpg',
        shopPhoto3: 'https://example.com/househelp1_3.jpg',
        shopName: 'Home Care Services',
        shopDescription: 'Reliable household assistance',
        shopAddress: '123 Jhunsi, Prayagraj',
        shopCategory: 'Househelp',
        areas: [Area.jhunsi],
        city: City.prayagraj,
        fullName: 'Sunita Devi',
        shopEmail: 'sunita@homecare.com',
        shopPhoneNumber: '+91 9876543270',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_househelp_1',
      ),
    ];
  }

  List<WorkerModel> _getPriestData() {
    return [
      WorkerModel(
        id: 'priest_1',
        ownerAadharCardFront: 'https://example.com/priest_aadhar_front_1.jpg',
        ownerAadharCardBack: 'https://example.com/priest_aadhar_back_1.jpg',
        shopPhoto1: 'https://example.com/priest1.jpg',
        shopPhoto2: 'https://example.com/priest1_2.jpg',
        shopPhoto3: 'https://example.com/priest1_3.jpg',
        shopName: 'Divine Services',
        shopDescription: 'Religious ceremony services',
        shopAddress: '123 Civil Lines, Prayagraj',
        shopCategory: 'Priest',
        areas: [Area.civilLines],
        city: City.prayagraj,
        fullName: 'Pandit Rajesh Mishra',
        shopEmail: 'rajesh@divineservices.com',
        shopPhoneNumber: '+91 9876543280',
        isWorker: true,
        isService: true,
        createdAt: DateTime.now(),
        userObjectId: 'user_priest_1',
      ),
    ];
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Search by query - Electrician',
        'input': {'query': 'Electrician', 'page': 1, 'limit': 5},
        'expected': 'success: true, workers found with electrician category',
      },
      {
        'description': 'Search by query - Civil Lines',
        'input': {'query': 'Civil Lines', 'page': 1, 'limit': 5},
        'expected': 'success: true, workers found in Civil Lines area',
      },
      {
        'description': 'Search by query - plumbing',
        'input': {'query': 'plumbing', 'page': 1, 'limit': 5},
        'expected': 'success: true, workers found matching plumbing query',
      },
      {
        'description': 'Empty results',
        'input': {'query': 'nonexistent', 'page': 1, 'limit': 5},
        'expected': 'success: true, empty worker list',
      },
    ];
  }
}
