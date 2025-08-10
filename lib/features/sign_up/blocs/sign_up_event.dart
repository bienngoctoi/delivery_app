import 'dart:io';

abstract class SignUpEvent {}

class GetVehicleEvent extends SignUpEvent {}

class SendSignUpEvent extends SignUpEvent {
  final String fullName;
  final String phone;
  final String email;
  String? address;
  final File avatar;
  final String password;
  final String vehicleType;
  final String licensePlate;
  String? referralCode;

  SendSignUpEvent({
    required this.fullName,
    required this.phone,
    required this.email,
    this.address,
    required this.avatar,
    required this.password,
    required this.vehicleType,
    required this.licensePlate,
    String? referralCode,
  });
}
