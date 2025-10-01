// lib/models/worker_model.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'worker_model.g.dart';

enum Area {
  @JsonValue('Allapur')
  allapur,
  @JsonValue('Bairahna')
  bairahna,
  @JsonValue('Civil Lines')
  civilLines,
  @JsonValue('Daraganj')
  daraganj,
  @JsonValue('George Town')
  georgeTown,
  @JsonValue('Jhunsi')
  jhunsi,
  @JsonValue('Katra')
  katra,
  @JsonValue('Mama Bhanja')
  mamaBhanja,
  @JsonValue('Naini')
  naini,
  @JsonValue('Tagore Town')
  tagoreTown,
}

enum City {
  @JsonValue('Prayagraj')
  prayagraj,
}

@JsonSerializable()
class WorkerModel extends Equatable {
  @JsonKey(name: '_id')
  final String id;

  @JsonKey(name: 'OwnerAadharCardFront')
  final String ownerAadharCardFront;

  @JsonKey(name: 'OwnerAadharCardBack')
  final String ownerAadharCardBack;

  @JsonKey(name: 'ShopPhoto1')
  final String shopPhoto1;

  @JsonKey(name: 'ShopPhoto2')
  final String shopPhoto2;

  @JsonKey(name: 'ShopPhoto3')
  final String shopPhoto3;

  @JsonKey(name: 'ShopName')
  final String shopName;

  @JsonKey(name: 'ShopDescription')
  final String shopDescription;

  @JsonKey(name: 'ShopAddress')
  final String shopAddress;

  @JsonKey(name: 'ShopCategory')
  final String shopCategory;

  @JsonKey(name: 'Areas')
  final List<Area> areas;

  @JsonKey(name: 'City')
  final City city;

  @JsonKey(name: 'FullName')
  final String fullName;

  @JsonKey(name: 'ShopEmail')
  final String shopEmail;

  @JsonKey(name: 'ShopPhoneNumber')
  final String shopPhoneNumber;

  final bool isWorker;
  final bool isService;

  final DateTime createdAt;

  @JsonKey(name: 'UserObjectID')
  final String userObjectId;

  const WorkerModel({
    required this.id,
    required this.ownerAadharCardFront,
    required this.ownerAadharCardBack,
    required this.shopPhoto1,
    required this.shopPhoto2,
    required this.shopPhoto3,
    required this.shopName,
    required this.shopDescription,
    required this.shopAddress,
    required this.shopCategory,
    required this.areas,
    required this.city,
    required this.fullName,
    required this.shopEmail,
    required this.shopPhoneNumber,
    required this.isWorker,
    required this.isService,
    required this.createdAt,
    required this.userObjectId,
  });

  factory WorkerModel.fromJson(Map<String, dynamic> json) =>
      _$WorkerModelFromJson(json);
  Map<String, dynamic> toJson() => _$WorkerModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    ownerAadharCardFront,
    ownerAadharCardBack,
    shopPhoto1,
    shopPhoto2,
    shopPhoto3,
    shopName,
    shopDescription,
    shopAddress,
    shopCategory,
    areas,
    city,
    fullName,
    shopEmail,
    shopPhoneNumber,
    isWorker,
    isService,
    createdAt,
    userObjectId,
  ];

  WorkerModel copyWith({
    String? id,
    String? ownerAadharCardFront,
    String? ownerAadharCardBack,
    String? shopPhoto1,
    String? shopPhoto2,
    String? shopPhoto3,
    String? shopName,
    String? shopDescription,
    String? shopAddress,
    String? shopCategory,
    List<Area>? areas,
    City? city,
    String? fullName,
    String? shopEmail,
    String? shopPhoneNumber,
    bool? isWorker,
    bool? isService,
    DateTime? createdAt,
    String? userObjectId,
  }) {
    return WorkerModel(
      id: id ?? this.id,
      ownerAadharCardFront: ownerAadharCardFront ?? this.ownerAadharCardFront,
      ownerAadharCardBack: ownerAadharCardBack ?? this.ownerAadharCardBack,
      shopPhoto1: shopPhoto1 ?? this.shopPhoto1,
      shopPhoto2: shopPhoto2 ?? this.shopPhoto2,
      shopPhoto3: shopPhoto3 ?? this.shopPhoto3,
      shopName: shopName ?? this.shopName,
      shopDescription: shopDescription ?? this.shopDescription,
      shopAddress: shopAddress ?? this.shopAddress,
      shopCategory: shopCategory ?? this.shopCategory,
      areas: areas ?? this.areas,
      city: city ?? this.city,
      fullName: fullName ?? this.fullName,
      shopEmail: shopEmail ?? this.shopEmail,
      shopPhoneNumber: shopPhoneNumber ?? this.shopPhoneNumber,
      isWorker: isWorker ?? this.isWorker,
      isService: isService ?? this.isService,
      createdAt: createdAt ?? this.createdAt,
      userObjectId: userObjectId ?? this.userObjectId,
    );
  }
}
