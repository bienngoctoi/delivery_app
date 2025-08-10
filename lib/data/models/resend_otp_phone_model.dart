import 'package:equatable/equatable.dart';

class ResendOtpPhoneModel extends Equatable {
  final String msg;
  final int code;
  // final ResendOtpData? data;

  const ResendOtpPhoneModel({
    required this.msg,
    required this.code,
    // this.data,
  });

  factory ResendOtpPhoneModel.fromJson(Map<String, dynamic> json) {
    return ResendOtpPhoneModel(
      msg: json['message'],
      code: json['code'],
      // data: json['data'] != null ? ResendOtpData.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [msg, code];
}

class ResendOtpData extends Equatable {
  final String? phone;
  final String? otpExpiresAt;

  const ResendOtpData({
    this.phone,
    this.otpExpiresAt,
  });

  factory ResendOtpData.fromJson(Map<String, dynamic> json) {
    return ResendOtpData(
      phone: json['phone'],
      otpExpiresAt: json['otp_expires_at'],
    );
  }

  @override
  List<Object?> get props => [phone, otpExpiresAt];
}
