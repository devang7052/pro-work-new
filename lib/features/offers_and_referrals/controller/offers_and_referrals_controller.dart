import 'dart:async';
import 'package:flutter/material.dart';
import '../../../models/offers/offers_request_model.dart';
import '../../../models/offers/offers_response_model.dart';
import '../../../repository/offers/offers_repository.dart';
import '../../../utils/app_config.dart';

class OffersAndReferralsState {
  final List<OfferData> offers;
  final bool isLoading;
  final String? error;
  final double totalEarned;

  OffersAndReferralsState({
    required this.offers,
    required this.isLoading,
    this.error,
    required this.totalEarned,
  });

  factory OffersAndReferralsState.initial() {
    return OffersAndReferralsState(
      offers: [],
      isLoading: false,
      error: null,
      totalEarned: 350.0, // Default value as shown in the image
    );
  }

  OffersAndReferralsState copyWith({
    List<OfferData>? offers,
    bool? isLoading,
    String? error,
    double? totalEarned,
  }) {
    return OffersAndReferralsState(
      offers: offers ?? this.offers,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      totalEarned: totalEarned ?? this.totalEarned,
    );
  }
}

class OffersAndReferralsController {
  final StreamController<OffersAndReferralsState> _stateController = 
      StreamController<OffersAndReferralsState>.broadcast();
  late OffersAndReferralsState _currentState;
  late OffersRepository _offersRepository;

  Stream<OffersAndReferralsState> get stateStream => _stateController.stream;
  OffersAndReferralsState get currentState => _currentState;

  OffersAndReferralsController() {
    _currentState = OffersAndReferralsState.initial();
    _offersRepository = AppConfig.createOffersRepository();
    _stateController.add(_currentState);
    _loadOffers();
  }

  void dispose() {
    _stateController.close();
  }

  void _updateState(OffersAndReferralsState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  Future<void> _loadOffers() async {
    _updateState(_currentState.copyWith(isLoading: true, error: null));

    try {
      final request = OffersRequestModel();
      final result = await _offersRepository.getAllOffers(request: request);

      result.fold(
        (error) {
          _updateState(_currentState.copyWith(
            isLoading: false,
            error: error.message ?? 'Failed to load offers',
          ));
        },
        (response) {
          _updateState(_currentState.copyWith(
            isLoading: false,
            offers: response.data ?? [],
          ));
        },
      );
    } catch (e) {
      _updateState(_currentState.copyWith(
        isLoading: false,
        error: 'An error occurred while loading offers',
      ));
    }
  }

  Future<void> refreshOffers() async {
    await _loadOffers();
  }
} 