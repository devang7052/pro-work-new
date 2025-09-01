import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'user_address_request_model.g.dart';

@JsonSerializable()
class UserAddressRequestModel extends Equatable {
  final String address;
  final String landmark;
  final int pinCode;
  final bool? isAddress;
  final String userObjectID;

  const UserAddressRequestModel({
    required this.address,
    required this.landmark,
    required this.pinCode,
    this.isAddress,
    required this.userObjectID,
  });

  factory UserAddressRequestModel.fromJson(Map<String, dynamic> json) => 
    _$UserAddressRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserAddressRequestModelToJson(this);

  @override
  List<Object?> get props => [address, landmark, pinCode, isAddress, userObjectID];

  UserAddressRequestModel copyWith({
    String? address,
    String? landmark,
    int? pinCode,
    bool? isAddress,
    String? userObjectID,
  }) {
    return UserAddressRequestModel(
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      pinCode: pinCode ?? this.pinCode,
      isAddress: isAddress ?? this.isAddress,
      userObjectID: userObjectID ?? this.userObjectID,
    );
  }
} 