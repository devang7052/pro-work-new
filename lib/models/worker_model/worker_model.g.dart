// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkerModel _$WorkerModelFromJson(Map<String, dynamic> json) => WorkerModel(
  id: json['_id'] as String,
  ownerAadharCardFront: json['OwnerAadharCardFront'] as String,
  ownerAadharCardBack: json['OwnerAadharCardBack'] as String,
  shopPhoto1: json['ShopPhoto1'] as String,
  shopPhoto2: json['ShopPhoto2'] as String,
  shopPhoto3: json['ShopPhoto3'] as String,
  shopName: json['ShopName'] as String,
  shopDescription: json['ShopDescription'] as String,
  shopAddress: json['ShopAddress'] as String,
  shopCategory: json['ShopCategory'] as String,
  areas:
      (json['Areas'] as List<dynamic>)
          .map((e) => $enumDecode(_$AreaEnumMap, e))
          .toList(),
  city: $enumDecode(_$CityEnumMap, json['City']),
  fullName: json['FullName'] as String,
  shopEmail: json['ShopEmail'] as String,
  shopPhoneNumber: json['ShopPhoneNumber'] as String,
  isWorker: json['isWorker'] as bool,
  isService: json['isService'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
  userObjectId: json['UserObjectID'] as String,
);

Map<String, dynamic> _$WorkerModelToJson(WorkerModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'OwnerAadharCardFront': instance.ownerAadharCardFront,
      'OwnerAadharCardBack': instance.ownerAadharCardBack,
      'ShopPhoto1': instance.shopPhoto1,
      'ShopPhoto2': instance.shopPhoto2,
      'ShopPhoto3': instance.shopPhoto3,
      'ShopName': instance.shopName,
      'ShopDescription': instance.shopDescription,
      'ShopAddress': instance.shopAddress,
      'ShopCategory': instance.shopCategory,
      'Areas': instance.areas.map((e) => _$AreaEnumMap[e]!).toList(),
      'City': _$CityEnumMap[instance.city]!,
      'FullName': instance.fullName,
      'ShopEmail': instance.shopEmail,
      'ShopPhoneNumber': instance.shopPhoneNumber,
      'isWorker': instance.isWorker,
      'isService': instance.isService,
      'createdAt': instance.createdAt.toIso8601String(),
      'UserObjectID': instance.userObjectId,
    };

const _$AreaEnumMap = {
  Area.allapur: 'Allapur',
  Area.bairahna: 'Bairahna',
  Area.civilLines: 'Civil Lines',
  Area.daraganj: 'Daraganj',
  Area.georgeTown: 'George Town',
  Area.jhunsi: 'Jhunsi',
  Area.katra: 'Katra',
  Area.mamaBhanja: 'Mama Bhanja',
  Area.naini: 'Naini',
  Area.tagoreTown: 'Tagore Town',
};

const _$CityEnumMap = {City.prayagraj: 'Prayagraj'};
