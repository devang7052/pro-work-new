import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'user_personal_request_model.g.dart';

@JsonSerializable()
class UserPersonalRequestModel extends Equatable {
  final String userId;

  const UserPersonalRequestModel({
    required this.userId,
  });

  factory UserPersonalRequestModel.fromJson(Map<String, dynamic> json) => 
    _$UserPersonalRequestModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserPersonalRequestModelToJson(this);

  @override
  List<Object?> get props => [userId];
} 