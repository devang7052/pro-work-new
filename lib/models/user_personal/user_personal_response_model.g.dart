// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_personal_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPersonalData _$UserPersonalDataFromJson(Map<String, dynamic> json) =>
    UserPersonalData(
      id: json['_id'] as String,
      name: json['Name'] as String,
      email: json['Email'] as String,
      isPersonal: json['isPersonal'] as bool,
      userObjectId: json['UserObjectID'] as String,
    );

Map<String, dynamic> _$UserPersonalDataToJson(UserPersonalData instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'Name': instance.name,
      'Email': instance.email,
      'isPersonal': instance.isPersonal,
      'UserObjectID': instance.userObjectId,
    };

UserPersonalResponseModel _$UserPersonalResponseModelFromJson(
  Map<String, dynamic> json,
) => UserPersonalResponseModel(
  success: json['success'] as bool,
  data:
      json['data'] == null
          ? null
          : UserPersonalData.fromJson(json['data'] as Map<String, dynamic>),
  message: json['message'] as String?,
);

Map<String, dynamic> _$UserPersonalResponseModelToJson(
  UserPersonalResponseModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'data': instance.data,
  'message': instance.message,
};
