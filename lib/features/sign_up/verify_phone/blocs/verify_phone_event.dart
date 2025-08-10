abstract class VerifyPhoneEvent {}

class VerifyOTPEvent extends VerifyPhoneEvent {
  final String otp;
  final String phone;
  VerifyOTPEvent({required this.otp, required this.phone});
}

class ResendOtpPhoneEvent extends VerifyPhoneEvent {
  final String phone;
  ResendOtpPhoneEvent({required this.phone});
}
