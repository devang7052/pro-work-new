import 'package:dartz/dartz.dart';
import '../../models/popular_service/popular_service_request_model.dart';
import '../../models/popular_service/popular_service_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'popular_service_repository.dart';

class PopularServiceRepositoryMock implements PopularServiceRepository {
  final Duration _networkDelay;

  PopularServiceRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, PopularServiceResponseModel>> getPopularServices({
    required PopularServiceRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Validate limit if provided
    if (request.limit != null && request.limit! <= 0) {
      return Left(
        const ErrorResponseModel(
          success: false,
          message: 'Limit must be greater than 0',
          error: ErrorDetails(
            code: 'VALIDATION_ERROR',
            details: 'Limit parameter must be a positive integer',
          ),
        ),
      );
    }

    // Mock popular services data
    final List<ServiceData> mockServices = [
      const ServiceData(
        workerId: "1",
        fullName: "Sparkle Beauty Studio",
        shopPhoto: "https://tse2.mm.bing.net/th?id=OIP.Fvd0IdIvbutw90N9XGpwZAHaE8&pid=Api&P=0&h=220",
        shopCategory: "Beautician",
        starRating: 4.8,
        numberOfReviews: 152,
        description: "Sparkle Beauty Studio is a professional beauty salon offering a wide range of services including haircuts, styling, coloring, and more. Our experienced stylists use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "sparkle@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "2",
        fullName: "FixIt Carpentry",
        shopPhoto: "https://tse1.mm.bing.net/th?id=OIP.TyQg83ojv9LdP-TDVz-QSQHaEK&pid=Api&P=0&h=220",
        shopCategory: "Carpenter",
        starRating: 4.7,
        numberOfReviews: 120,
        description: "FixIt Carpentry is a professional carpentry service offering a wide range of services including carpentry, painting, and more. Our experienced carpenters use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "fixit@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "3",
        fullName: "ColorCraft Painters",
        shopPhoto: "https://jandhpainting.com/wp-content/uploads/2017/06/painter.jpg",
        shopCategory: "Painter",
        starRating: 4.8,
        numberOfReviews: 156,
        description: "ColorCraft Painters is a professional painter offering a wide range of services including painting, carpentry, and more. Our experienced painters use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "colorcraft@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "4",
        fullName: "ElectroMax Services",
        shopPhoto: "",
        shopCategory: "Electrician",
        starRating: 4.9,
        numberOfReviews: 98,
        description: "ElectroMax Services is a professional electrician offering a wide range of services including electrical, carpentry, and more. Our experienced electricians use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "electromax@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "5",
        fullName: "PlumbPro Solutions",
        shopPhoto: "",
        shopCategory: "Plumber",
        starRating: 4.6,
        numberOfReviews: 87,
        description: "PlumbPro Solutions is a professional plumber offering a wide range of services including plumbing, carpentry, and more. Our experienced plumbers use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "plumbpro@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "6",
        fullName: "CleanSweep House Help",
        shopPhoto: "https://example.com/images/cleansweep.jpg",
        shopCategory: "House Help",
        starRating: 4.5,
        numberOfReviews: 203,
        description: "CleanSweep House Help is a professional house help offering a wide range of services including cleaning, carpentry, and more. Our experienced house helps use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "cleansweep@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "7",
        fullName: "BrainBridge Tutoring",
        shopPhoto: "https://example.com/images/brainbridge.jpg",
        shopCategory: "Tutor",
        starRating: 4.8,
        numberOfReviews: 134,
        description: "BrainBridge Tutoring is a professional tutoring offering a wide range of services including tutoring, carpentry, and more. Our experienced tutors use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "brainbridge@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
      const ServiceData(
        workerId: "8",
        fullName: "Sacred Services",
        shopPhoto: "https://example.com/images/sacred.jpg",
        shopCategory: "Priest",
        starRating: 4.9,
        numberOfReviews: 76,
        description: "Sacred Services is a professional services offering a wide range of services including services, carpentry, and more. Our experienced services use the latest techniques and products to ensure you leave with a perfect look.",
        contactNumber: "9876543210",
        email: "sacred@gmail.com",
        address: "123 Main St, Anytown, USA",
      ),
    ];

    // Apply limit if specified
    final int limit = request.limit ?? 10;
    final List<ServiceData> limitedServices = mockServices.take(limit).toList();

    // Return mock success response
    return Right(
      PopularServiceResponseModel(
        status: 'success',
        data: limitedServices,
      ),
    );
  }

  @override
  Future<Either<ErrorResponseModel, PopularServiceResponseModel>> getPopularServicesByLimit({
    int? limit,
  }) async {
    final request = PopularServiceRequestModel(
      limit: limit,
    );
    return await getPopularServices(request: request);
  }

  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario with default limit',
        'input': {'limit': null},
        'expected': 'status: success, data: 8 services',
      },
      {
        'description': 'Success scenario with custom limit',
        'input': {'limit': 5},
        'expected': 'status: success, data: 5 services',
      },
      {
        'description': 'Validation error - negative limit',
        'input': {'limit': -1},
        'expected': 'Error: VALIDATION_ERROR',
      },
    ];
  }
} 