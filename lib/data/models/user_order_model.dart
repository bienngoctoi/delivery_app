import 'package:equatable/equatable.dart';

class UserOrderModel extends Equatable {
  final int pkId;
  final String? cName;
  final String? cEmail;
  final String? cPhone;
  final String? cAddress;
  final String? cEmailVerifiedAt;
  final String? cPhoneVerifiedAt;
  final String? cAvatar;
  final String? cRememberToken;
  final String? cCreatedAt;
  final String? cUpdatedAt;
  final dynamic cStatus;

  const UserOrderModel({
    required this.pkId,
    this.cName,
    this.cEmail,
    this.cPhone,
    this.cAddress,
    this.cEmailVerifiedAt,
    this.cPhoneVerifiedAt,
    this.cAvatar,
    this.cRememberToken,
    this.cCreatedAt,
    this.cUpdatedAt,
    this.cStatus,
  });

  factory UserOrderModel.fromJson(Map<String, dynamic> json) {
    return UserOrderModel(
      pkId: json['pk_id'],
      cName: json['c_name'],
      cEmail: json['c_email'],
      cPhone: json['c_phone'],
      cAddress: json['c_address'],
      cEmailVerifiedAt: json['c_email_verified_at'],
      cPhoneVerifiedAt: json['c_phone_verified_at'],
      cAvatar: json['c_avatar'],
      cRememberToken: json['c_remember_token'],
      cCreatedAt: json['c_created_at'],
      cUpdatedAt: json['c_updated_at'],
      cStatus: json['c_status'],
    );
  }

  @override
  List<Object?> get props => [
        pkId,
        cName,
        cEmail,
        cPhone,
        cAddress,
        cEmailVerifiedAt,
        cPhoneVerifiedAt,
        cAvatar,
        cRememberToken,
        cCreatedAt,
        cUpdatedAt,
        cStatus
      ];
}
