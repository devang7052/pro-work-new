import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'auth_request_model.g.dart';

@JsonSerializable()
class AuthRequestModel extends Equatable {
  final int phoneNumber;

  const AuthRequestModel({
    required this.phoneNumber,
  });

  factory AuthRequestModel.fromJson(Map<String, dynamic> json) => _$AuthRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$AuthRequestModelToJson(this);

  @override
  List<Object?> get props => [phoneNumber];
}