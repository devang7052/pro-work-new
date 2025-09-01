import 'package:dartz/dartz.dart';
import '../../models/worker_review/worker_review_request_model.dart';
import '../../models/worker_review/worker_review_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'worker_review_repository.dart';

class WorkerReviewRepositoryMock implements WorkerReviewRepository {
  final Duration _networkDelay;

  WorkerReviewRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, WorkerReviewFetchResponseModel>> getWorkerReviews({
    required WorkerReviewFetchRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation
    if (request.workerObjectID.isEmpty) {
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

    // Generate mock reviews
    final mockReviews = _generateMockReviews(request.page, request.limit);
    
    return Right(
      WorkerReviewFetchResponseModel(
        success: true,
        reviews: mockReviews,
        pagination: PaginationInfo(
          currentPage: request.page,
          limit: request.limit,
          hasNextPage: request.page < 3,
        ),
        stats: const ReviewStats(
          averageRating: 4.3,
          totalReviews: 25,
          ratingDistribution: {
            '5': 12,
            '4': 8,
            '3': 3,
            '2': 1,
            '1': 1,
          },
        ),
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WorkerReviewSubmitResponseModel>> submitWorkerReview({
    required WorkerReviewSubmitRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validation
    if (request.starRating < 1 || request.starRating > 5) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Star rating must be between 1 and 5',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Invalid star rating value',
          ),
        ),
      );
    }

    if (request.textReview.trim().isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Review text is required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Review text cannot be empty',
          ),
        ),
      );
    }

    if (request.userObjectID.isEmpty || request.workerObjectID.isEmpty) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'User ID and Worker ID are required',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Missing required IDs',
          ),
        ),
      );
    }

    // Return mock success response
    return Right(
      WorkerReviewSubmitResponseModel(
        success: true,
        message: 'Review submitted successfully',
        reviewId: 'mock_review_${DateTime.now().millisecondsSinceEpoch}',
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, WorkerReviewFetchResponseModel>> getWorkerReviewsByParams({
    required String workerId,
    int page = 1,
    int limit = 10,
  }) async {
    final request = WorkerReviewFetchRequestModel(
      workerObjectID: workerId,
      page: page,
      limit: limit,
    );
    return await getWorkerReviews(request: request);
  }

  @override
  Future<Either<ErrorResponseModel, WorkerReviewSubmitResponseModel>> submitWorkerReviewByParams({
    required String workerId,
    required String userId,
    required int starRating,
    required String textReview,
  }) async {
    final request = WorkerReviewSubmitRequestModel(
      starRating: starRating,
      textReview: textReview,
      userObjectID: userId,
      workerObjectID: workerId,
    );
    return await submitWorkerReview(request: request);
  }

  // Helper method to generate mock reviews
  List<WorkerReviewModel> _generateMockReviews(int page, int limit) {
    final mockUsers = [
      const UserReviewInfo(id: 'user1', name: 'John Doe', profileImage: null),
      const UserReviewInfo(id: 'user2', name: 'Jane Smith', profileImage: null),
      const UserReviewInfo(id: 'user3', name: 'Mike Johnson', profileImage: null),
      const UserReviewInfo(id: 'user4', name: 'Sarah Wilson', profileImage: null),
      const UserReviewInfo(id: 'user5', name: 'David Brown', profileImage: null),
    ];

    final mockReviews = [
      'Excellent service! Very professional and on time.',
      'Great work quality and friendly service.',
      'Highly recommend! Will definitely book again.',
      'Good service but could be faster.',
      'Amazing work! Exceeded my expectations.',
      'Professional and reliable. Happy with the service.',
      'Quick and efficient service. Very satisfied.',
      'Good value for money. Quality work done.',
      'Friendly staff and great results.',
      'Will definitely hire again. Excellent job!',
    ];

    final startIndex = (page - 1) * limit;
    final reviews = <WorkerReviewModel>[];

    for (int i = 0; i < limit && (startIndex + i) < 25; i++) {
      final index = startIndex + i;
      final userIndex = index % mockUsers.length;
      final reviewIndex = index % mockReviews.length;
      final rating = 5 - (index % 5); // Mix of ratings 1-5

      reviews.add(
        WorkerReviewModel(
          id: 'review_${index + 1}',
          starRating: rating,
          textReview: mockReviews[reviewIndex],
          createdAt: DateTime.now()
              .subtract(Duration(days: index * 2))
              .toIso8601String(),
          userInfo: mockUsers[userIndex],
          workerObjectID: 'worker_123',
        ),
      );
    }

    return reviews;
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Fetch reviews success scenario',
        'input': {'workerObjectID': 'worker_123', 'page': 1, 'limit': 10},
        'expected': 'success: true, reviews: 10 items, pagination: present',
      },
      {
        'description': 'Fetch reviews validation error',
        'input': {'workerObjectID': '', 'page': 1, 'limit': 10},
        'expected': 'Error: VALIDATION_ERROR',
      },
      {
        'description': 'Submit review success scenario',
        'input': {
          'starRating': 5,
          'textReview': 'Great service!',
          'userObjectID': 'user_123',
          'workerObjectID': 'worker_123'
        },
        'expected': 'success: true, reviewId: present',
      },
      {
        'description': 'Submit review validation error - invalid rating',
        'input': {
          'starRating': 6,
          'textReview': 'Great service!',
          'userObjectID': 'user_123',
          'workerObjectID': 'worker_123'
        },
        'expected': 'Error: VALIDATION_ERROR',
      },
      {
        'description': 'Submit review validation error - empty text',
        'input': {
          'starRating': 5,
          'textReview': '',
          'userObjectID': 'user_123',
          'workerObjectID': 'worker_123'
        },
        'expected': 'Error: VALIDATION_ERROR',
      },
    ];
  }
} 