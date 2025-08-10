import 'package:equatable/equatable.dart';

class LoginResponseModel extends Equatable {
  final String msg;
  final int code;
  final LoginData? data;

  const LoginResponseModel({
    required this.msg,
    required this.code,
    this.data,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      msg: json['message'],
      code: json['code'],
      data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [msg, code, data];
}

class LoginData extends Equatable {
  final Driver driver;
  final String token;
  final int expiresIn;

  const LoginData({
    required this.driver,
    required this.token,
    required this.expiresIn,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      driver: Driver.fromJson(json['driver']),
      token: json['token'],
      expiresIn: json['expires_in'],
    );
  }

  @override
  List<Object?> get props => [driver, token, expiresIn];
}

class Driver extends Equatable {
  final int? pkId;
  final String? cFullName;
  final String? cPhone;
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

  const Driver({
    this.pkId,
    this.cFullName,
    this.cPhone,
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
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      pkId: json['pk_id'],
      cFullName: json['c_full_name'],
      cPhone: json['c_phone'],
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
    );
  }

  @override
  List<Object?> get props => [
        pkId,
        cFullName,
        cPhone,
        cEmail,
        cAddress,
        cAvatar,
        cStatus,
        cActivityStatus,
        cVehicleType,
        cLicensePlate,
        cKycStatus,
        cCreatedAt,
        cUpdatedAt
      ];
}
