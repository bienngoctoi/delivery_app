abstract class VerifyPhoneState {}

class VerifyPhoneInitial extends VerifyPhoneState {}

class LoadVerifyPhoneState extends VerifyPhoneState {}

class SuccessVerifyPhoneState extends VerifyPhoneState {
  final String msg;
  SuccessVerifyPhoneState({required this.msg});
}

class FailedVerifyPhoneState extends VerifyPhoneState {
  final String msg;
  FailedVerifyPhoneState({required this.msg});
}

class ResendOTPState extends VerifyPhoneState {}

class SuccessResendOTPState extends VerifyPhoneState {}

class FailedResendOTPState extends VerifyPhoneState {
  final String msg;
  FailedResendOTPState({required this.msg});
}
