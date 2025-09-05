// lib/features/home/controller/home_controller.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proworkandroidapp/features/authentication/screen/signin_screen.dart';
import 'package:proworkandroidapp/features/location/screens/location_selection_screen.dart';
import 'dart:async';
import '../../../utils/routes/app_routes.dart';
import '../../../bloc/authentication/auth_bloc.dart';
import '../../../bloc/authentication/auth_event.dart';
import '../../search/screens/search_screen.dart';
import '../../location/screens/map_selection_screen.dart';
import '../../../utils/checksharedprefrence.dart';
import '../../../utils/app_config.dart';
import '../../../repository/popular_service/popular_service_repository.dart';
import '../../../models/popular_service/popular_service_request_model.dart';
import '../../../models/popular_service/popular_service_response_model.dart';
import '../../../repository/user_personal/user_personal_repository.dart';
import '../../../models/user_personal/user_personal_request_model.dart';
import '../../../models/user_personal/user_personal_response_model.dart';
import '../../../repository/offers/offers_repository.dart';
import '../../../models/offers/offers_request_model.dart';
import '../../../models/offers/offers_response_model.dart';
import '../../wallet/screens/wallet_screen.dart';
import '../../detailed_service/screens/detailed_service_screen.dart';

class HomeState {
  final bool isSignedIn;
  final String userAddress;
  final List<ServiceData> popularServices;
  final String selectedCategory;
  final String selectedFooterTab;
  final bool isLoadingServices;
  final UserPersonalData? userPersonalData;
  final bool isLoadingUserData;
  final bool isInitialLoading;
  final List<OfferData> offers;
  final bool isLoadingOffers;
  final bool isLocationAvailable;
  final String? userPincode;

  HomeState({
    required this.isSignedIn,
    required this.userAddress,
    required this.popularServices,
    required this.selectedCategory,
    required this.selectedFooterTab,
    required this.isLoadingServices,
    this.userPersonalData,
    required this.isLoadingUserData,
    required this.isInitialLoading,
    required this.offers,
    required this.isLoadingOffers,
    required this.isLocationAvailable,
    this.userPincode,
  });

  factory HomeState.initial() {
    return HomeState(
      isSignedIn: false,
      userAddress: 'Scanning location...',
      popularServices: [],
      selectedCategory: 'all',
      selectedFooterTab: 'home',
      isLoadingServices: false,
      userPersonalData: null,
      isLoadingUserData: false,
      isInitialLoading: true,
      offers: [],
      isLoadingOffers: false,
      isLocationAvailable: true, // Default to true until checked
      userPincode: null,
    );
  }

  HomeState copyWith({
    bool? isSignedIn,
    String? userAddress,
    List<ServiceData>? popularServices,
    String? selectedCategory,
    String? selectedFooterTab,
    bool? isLoadingServices,
    UserPersonalData? userPersonalData,
    bool? isLoadingUserData,
    bool? isInitialLoading,
    List<OfferData>? offers,
    bool? isLoadingOffers,
    bool? isLocationAvailable,
    String? userPincode,
  }) {
    return HomeState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      userAddress: userAddress ?? this.userAddress,
      popularServices: popularServices ?? this.popularServices,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedFooterTab: selectedFooterTab ?? this.selectedFooterTab,
      isLoadingServices: isLoadingServices ?? this.isLoadingServices,
      userPersonalData: userPersonalData ?? this.userPersonalData,
      isLoadingUserData: isLoadingUserData ?? this.isLoadingUserData,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      offers: offers ?? this.offers,
      isLoadingOffers: isLoadingOffers ?? this.isLoadingOffers,
      isLocationAvailable: isLocationAvailable ?? this.isLocationAvailable,
      userPincode: userPincode ?? this.userPincode,
    );
  }
}

class HomeController {
  final StreamController<HomeState> _stateController =
      StreamController<HomeState>.broadcast();
  HomeState _currentState = HomeState.initial();
  late PopularServiceRepository _popularServiceRepository;
  late UserPersonalRepository _userPersonalRepository;

  late OffersRepository _offersRepository;
  List<ServiceData> _allServices = [];

  // List of available pincodes for service delivery
  static const List<String> _availablePincodes = [
    '110001', '110002', '110003', '110004', '110005', // Delhi
    '400001', '400002', '400003', '400004', '400005', // Mumbai
    '560001', '560002', '560003', '560004', '560005', // Bangalore
    '600001', '600002', '600003', '600004', '600005', // Chennai
    '700001', '700002', '700003', '700004', '700005', // Kolkata
    '500001', '500002', '500003', '500004', '500005', // Hyderabad
    '411001', '411002', '411003', '411004', '411005', // Pune
    '380001', '380002', '380003', '380004', '380005', // Ahmedabad
    '302001', '302002', '302003', '302004', '302005', // Jaipur
    '695001',
    '695002',
    '695003',
    '695004',
    '695005',
    '382006',
    '500009',
    '382419',
    '94043', // Thiruvananthapuram
    // Add more pincodes as needed
  ];

  Stream<HomeState> get homeStateStream => _stateController.stream;
  HomeState get currentState => _currentState;

  HomeController() {
    _popularServiceRepository = AppConfig.createPopularServiceRepository();
    _userPersonalRepository = AppConfig.createUserPersonalRepository();
    _offersRepository = AppConfig.createOffersRepository();
    _loadInitialData();
  }

  void dispose() {
    _stateController.close();
  }

  void _updateState(HomeState newState) {
    _currentState = newState;
    if (!_stateController.isClosed) {
      _stateController.add(newState);
    }
  }

  Future<void> _loadInitialData() async {
    await _checkSignInStatus();
    await _loadUserAddress();
    await _checkLocationAvailability();
    await _loadPopularServices();
    await _loadOffers();

    // Set initial loading to false after all data is loaded
    _updateState(_currentState.copyWith(isInitialLoading: false));
  }

  bool _isPincodeAvailable(String pincode) {
    return _availablePincodes.contains(pincode);
  }

  Future<void> _checkLocationAvailability() async {
    final addressData = await CheckSharedPreference.getUserAddress();
    final pincode = addressData['pincode'];

    if (pincode != null && pincode.isNotEmpty) {
      final isAvailable = _isPincodeAvailable(pincode);
      _updateState(
        _currentState.copyWith(
          isLocationAvailable: isAvailable,
          userPincode: pincode,
        ),
      );
    } else {
      // If no pincode is saved, assume location is available
      _updateState(
        _currentState.copyWith(isLocationAvailable: true, userPincode: null),
      );
    }
  }

  Future<void> _checkSignInStatus() async {
    bool isSignedIn = (await CheckSharedPreference.getIsSignedIn()) ?? false;
    _updateState(_currentState.copyWith(isSignedIn: isSignedIn));
  }

  Future<void> _loadUserAddress() async {
    final addressData = await CheckSharedPreference.getUserAddress();
    if (addressData['address'] != null && addressData['address']!.isNotEmpty) {
      _updateState(
        _currentState.copyWith(userAddress: addressData['address']!),
      );
    } else {
      _updateState(_currentState.copyWith(userAddress: 'No address saved'));
    }
  }

  Future<void> _loadPopularServices() async {
    _updateState(_currentState.copyWith(isLoadingServices: true));

    try {
      final request = PopularServiceRequestModel(limit: 10);
      final result = await _popularServiceRepository.getPopularServices(
        request: request,
      );

      result.fold(
        (error) {
          print('Error loading popular services: ${error.message}');
          _updateState(
            _currentState.copyWith(
              isLoadingServices: false,
              popularServices: [],
            ),
          );
        },
        (response) {
          _allServices = response.data ?? [];
          _updateState(
            _currentState.copyWith(
              isLoadingServices: false,
              popularServices: _filterServicesByCategory(
                _currentState.selectedCategory,
              ),
            ),
          );
        },
      );
    } catch (e) {
      print('Exception loading popular services: $e');
      _updateState(
        _currentState.copyWith(isLoadingServices: false, popularServices: []),
      );
    }
  }

  Future<void> _loadOffers() async {
    _updateState(_currentState.copyWith(isLoadingOffers: true));

    try {
      final request = OffersRequestModel();
      final result = await _offersRepository.getAllOffers(request: request);

      result.fold(
        (error) {
          print('Error loading offers: ${error.message}');
          _updateState(
            _currentState.copyWith(isLoadingOffers: false, offers: []),
          );
        },
        (response) {
          print('Offers loaded successfully: ${response.data?.length} offers');
          _updateState(
            _currentState.copyWith(
              isLoadingOffers: false,
              offers: response.data ?? [],
            ),
          );
        },
      );
    } catch (e) {
      print('Exception loading offers: $e');
      _updateState(_currentState.copyWith(isLoadingOffers: false, offers: []));
    }
  }

  List<ServiceData> _filterServicesByCategory(String category) {
    if (category == 'all') {
      return _allServices;
    }
    return _allServices
        .where(
          (service) =>
              service.shopCategory.toLowerCase() == category.toLowerCase(),
        )
        .toList();
  }

  void onCategoryChange(String category) {
    _updateState(
      _currentState.copyWith(
        selectedCategory: category,
        popularServices: _filterServicesByCategory(category),
      ),
    );
  }

  void onFooterTabChange(String tab) {
    _updateState(_currentState.copyWith(selectedFooterTab: tab));
    // TODO: Navigate to respective screens when implemented
    print('Tab changed to: $tab');
  }

  void onLocationTap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => MapSelectionScreen(
              initialLatitude: null,
              initialLongitude: null,
            ),
      ),
    ).then((_) {
      // Reload address and check location availability after returning from map selection
      _loadUserAddress();
      _checkLocationAvailability();
    });
  }

  void onProfileTap(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.profile);
  }

  void onCategoryTap(String category) {
    // TODO: Navigate to category-specific screen
    print('Category tapped: $category');
  }

  Future<void> handleLogout(BuildContext context) async {
    await CheckSharedPreference.setIsSignedIn(false);
    await CheckSharedPreference.clearUserAddress();
    _updateState(HomeState.initial()); // Reset state after logout
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
    );
  }

  void handleSignIn(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
    );
  }

  void navigateToSearch(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.search);
  }

  void navigateToSearchScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchScreen()),
    );
  }

  void navigateToMenu(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.menu);
  }

  void navigateToProfile(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.profile);
  }

  void navigateToSignIn(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.signIn);
  }

  void navigateToAllCategories(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.allCategories);
  }

  void logout(BuildContext context) {
    context.read<AuthBloc>().add(const LogOutEvent());
    Navigator.pushReplacementNamed(context, AppRoutes.signIn);
  }

  void navigateToRegisterAsWorker(BuildContext context) {
    _showMockScreen(context, 'Register as Worker Screen');
  }

  void navigateToViewServices(BuildContext context) {
    _showMockScreen(context, 'View Services Screen');
  }

  void navigateToAddService(BuildContext context) {
    _showMockScreen(context, 'Add Service Screen');
  }

  void navigateToEditProfile(BuildContext context) {
    _showMockScreen(context, 'Edit Profile Screen');
  }

  void navigateToFAQ(BuildContext context) {
    _showMockScreen(context, 'FAQ Screen');
  }

  void navigateToContactUs(BuildContext context) {
    _showMockScreen(context, 'Contact Us Screen');
  }

  void _showMockScreen(BuildContext context, String screenName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => Scaffold(
              appBar: AppBar(
                title: Text(screenName),
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.construction, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    Text(
                      screenName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Coming Soon...',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  void showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  void handleBookNowWithContext(BuildContext context, ServiceData serviceData) {
    // Navigate to detailed service screen using the service data
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => DetailedServiceScreen(
              workerId: serviceData.workerId,
              categoryName: serviceData.shopCategory,
              workerName: serviceData.fullName,
              description: serviceData.description,
              contactNumber: serviceData.contactNumber,
              email: serviceData.email,
              address: serviceData.address,
            ),
      ),
    );
  }

  void navigateToWallet(BuildContext context) {
    // Get user ID from current state or shared preferences
    final userId = _currentState.userPersonalData?.id ?? 'default_user_id';
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => WalletScreen(userId: userId)),
    );
  }
}
