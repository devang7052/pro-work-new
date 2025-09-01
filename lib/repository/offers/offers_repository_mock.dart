import 'package:dartz/dartz.dart';
import '../../models/offers/offers_request_model.dart';
import '../../models/offers/offers_response_model.dart';
import '../../models/authentication/error_model.dart';
import 'offers_repository.dart';

class OffersRepositoryMock implements OffersRepository {
  final Duration _networkDelay;

  OffersRepositoryMock({Duration? networkDelay}) 
      : _networkDelay = networkDelay ?? const Duration(milliseconds: 1500);

  @override
  Future<Either<ErrorResponseModel, OffersResponseModel>> getAllOffers({
    required OffersRequestModel request,
  }) async {
    // Simulate network delay
    await Future.delayed(_networkDelay);

    // Generate mock offers data, default to 2 to match the image
    final mockOffers = _generateMockOffers(2); // Show only 2 offers as in the image

    // Return mock success response
    return Right(
      OffersResponseModel(
        success: true,
        message: 'Offers fetched successfully',
        data: mockOffers,
        totalCount: mockOffers.length,
      ),
    );
  }

  // Helper method to generate mock offers
  List<OfferData> _generateMockOffers(int count) {
    return List.generate(count, (index) {
      final offerIndex = index + 1;
      return OfferData(
        id: 'offer_${DateTime.now().millisecondsSinceEpoch}_$offerIndex',
        heading: _getMockHeading(offerIndex),
        subheading: _getMockSubheading(offerIndex),
        details: _getMockDetails(offerIndex),
        couponCode: _getMockCouponCode(offerIndex),
        createdAt: DateTime.now().subtract(Duration(days: offerIndex)).toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );
    });
  }

  String _getMockHeading(int index) {
    final headings = [
      'Get Rs 100 off on first booking',
      'Refer a Friend',
    ];
    return headings[index % headings.length];
  }

  String _getMockSubheading(int index) {
    final subheadings = [
      '',
      'Earn ₹50 Each',
    ];
    return subheadings[index % subheadings.length];
  }

  String _getMockDetails(int index) {
    final details = [
      'Valid before 20 september 2025',
      'Valid for all services. Terms and conditions apply.',
    ];
    return details[index % details.length];
  }

  String _getMockCouponCode(int index) {
    final codes = [
      'FIRST100',
      'REFER50',
    ];
    return codes[index % codes.length];
  }



  // Helper method for test scenarios
  static List<Map<String, dynamic>> getMockScenarios() {
    return [
      {
        'description': 'Success scenario with 5 offers',
        'input': {'limit': 5},
        'expected': 'success: true, data: 5 offers',
      },
      {
        'description': 'Success scenario with 10 offers (default)',
        'input': {},
        'expected': 'success: true, data: 10 offers',
      },
      {
        'description': 'Success scenario with pagination',
        'input': {'limit': 3, 'skip': 2},
        'expected': 'success: true, data: 3 offers',
      },
    ];
  }
} 