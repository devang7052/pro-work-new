import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import '../authentication/error_model.dart';

part 'user_personal_response_model.g.dart';

@JsonSerializable()
class UserPersonalData extends Equatable {
  @JsonKey(name: '_id')
  final String id;
  @JsonKey(name: 'Name')
  final String name;
  @JsonKey(name: 'Email')
  final String email;
  @JsonKey(name: 'isPersonal')
  final bool isPersonal;
  @JsonKey(name: 'UserObjectID')
  final String userObjectId;

  const UserPersonalData({
    required this.id,
    required this.name,
    required this.email,
    required this.isPersonal,
    required this.userObjectId,
  });

  factory UserPersonalData.fromJson(Map<String, dynamic> json) => 
    _$UserPersonalDataFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserPersonalDataToJson(this);

  @override
  List<Object?> get props => [id, name, email, isPersonal, userObjectId];
}

@JsonSerializable()
class UserPersonalResponseModel extends Equatable {
  final bool success;
  final UserPersonalData? data;
  final String? message;

  const UserPersonalResponseModel({
    required this.success,
    this.data,
    this.message,
  });

  factory UserPersonalResponseModel.fromJson(Map<String, dynamic> json) {
    return UserPersonalResponseModel(
      success: json['success'] as bool? ?? false,
      data: json['data'] != null ? UserPersonalData.fromJson(json['data']) : null,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$UserPersonalResponseModelToJson(this);

  @override
  List<Object?> get props => [success, data, message];

  bool get hasData => data != null;
  
  UserPersonalResponseModel copyWith({
    bool? success,
    UserPersonalData? data,
    String? message,
  }) {
    return UserPersonalResponseModel(
      success: success ?? this.success,
      data: data ?? this.data,
      message: message ?? this.message,
    );
  }
} 