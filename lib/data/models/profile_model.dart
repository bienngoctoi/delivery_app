import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  final String msg;
  final int code;
  final ProfileDriverData? data;

  const ProfileModel({
    required this.msg,
    required this.code,
    this.data,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      msg: json['message'],
      code: json['code'],
      data: json['data'] != null ? ProfileDriverData.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [msg, code, data];
}

class ProfileDriverData extends Equatable {
  final int? pkId;
  final String? cFullName;
  final String? cPhone;
  final String? cPhoneVerifiedAt;
  final String? cEmail;
  final String? cAddress;
  final String? cAvatar;
  final String? cStatus;
  final String? cActivityStatus;
  final dynamic cVehicleType;
  final dynamic cLicensePlate;
  final String? cKycStatus;
  final String? cCreatedAt;
  final String? cUpdatedAt;
  final String? latitude;
  final String? longitude;
  final String? cReferralCode;
  final int? cCanAcceptBulkOrder;

  const ProfileDriverData({
    this.pkId,
    this.cFullName,
    this.cPhone,
    this.cPhoneVerifiedAt,
    this.cEmail,
    this.cAddress,
    this.cAvatar,
    this.cStatus,
    this.cActivityStatus,
    this.cVehicleType,
    this.cLicensePlate,
    this.cKycStatus,
    this.cCreatedAt,
    this.cUpdatedAt,
    this.latitude,
    this.longitude,
    this.cReferralCode,
    this.cCanAcceptBulkOrder,
  });

  factory ProfileDriverData.fromJson(Map<String, dynamic> json) {
    return ProfileDriverData(
      pkId: json['pk_id'],
      cFullName: json['c_full_name'],
      cPhone: json['c_phone'],
      cPhoneVerifiedAt: json['c_phone_verified_at'],
      cEmail: json['c_email'],
      cAddress: json['c_address'],
      cAvatar: json['c_avatar'],
      cStatus: json['c_status'],
      cActivityStatus: json['c_activity_status'],
      cVehicleType: json['c_vehicle_type'],
      cLicensePlate: json['c_license_plate'],
      cKycStatus: json['c_kyc_status'],
      cCreatedAt: json['c_created_at'],
      cUpdatedAt: json['c_updated_at'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      cReferralCode: json['c_referral_code'],
      cCanAcceptBulkOrder: json['c_can_accept_bulk_order'],
    );
  }

  @override
  List<Object?> get props => [
        pkId,
        cFullName,
        cPhone,
        cPhoneVerifiedAt,
        cEmail,
        cAddress,
        cAvatar,
        cStatus,
        cActivityStatus,
        cVehicleType,
        cLicensePlate,
        cKycStatus,
        cCreatedAt,
        cUpdatedAt,
        latitude,
        longitude,
        cReferralCode,
        cCanAcceptBulkOrder,
      ];
}
