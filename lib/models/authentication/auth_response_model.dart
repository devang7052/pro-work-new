// lib/models/auth_response_model.dart
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'error_model.dart';

part 'auth_response_model.g.dart';

@JsonSerializable()
class AuthResponseModel extends Equatable {
  final bool success;
  
  @JsonKey(name: 'user')
  final String userId;
  
  @JsonKey(name: 'is_worker')
  final bool isWorker;

  const AuthResponseModel({
    required this.success,
    required this.userId,
    required this.isWorker,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      success: json['success'] as bool,
      userId: json['user']['_id'] as String,
      isWorker: json['is_worker'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => _$AuthResponseModelToJson(this);

  @override
  List<Object?> get props => [success, userId, isWorker];

  // Helper getters to determine user type and status
  bool get isNewUser => !isWorker;
  String get userType => isWorker ? 'worker' : 'user';

  AuthResponseModel copyWith({
    bool? success,
    String? userId,
    bool? isWorker,
  }) {
    return AuthResponseModel(
      success: success ?? this.success,
      userId: userId ?? this.userId,
      isWorker: isWorker ?? this.isWorker,
    );
  }
}