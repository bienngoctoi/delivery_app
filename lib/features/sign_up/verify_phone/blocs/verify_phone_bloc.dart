import 'dart:async';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_event.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_state.dart';

class VerifyPhoneBloc extends Bloc<VerifyPhoneEvent, VerifyPhoneState> {
  VerifyPhoneBloc(this.repository) : super(VerifyPhoneInitial()) {
    on<VerifyOTPEvent>(verifyOTP);
    on<ResendOtpPhoneEvent>(resendOTP);
  }
  final Repository repository;

  FutureOr<void> verifyOTP(
      VerifyOTPEvent event, Emitter<VerifyPhoneState> emit) async {
    try {
      emit(LoadVerifyPhoneState());
      final response = await repository.verifyOtp(body: {
        "otp": event.otp,
        "phone": event.phone,
        "otp_channel": "zalo"
      });
      if (response.code != 200) {
        emit(FailedVerifyPhoneState(msg: response.message ?? "Có lỗi xảy ra"));
        return;
      }
      emit(SuccessVerifyPhoneState(msg: response.message ?? "Thành công"));
    } catch (e) {
      emit(FailedVerifyPhoneState(msg: e.toString()));
    }
  }

  FutureOr<void> resendOTP(
      ResendOtpPhoneEvent event, Emitter<VerifyPhoneState> emit) async {
    try {
      emit(ResendOTPState());
      final response = await repository
          .resendOtpPhone(body: {"phone": event.phone, "otp_channel": "zalo"});
      if (response!.code != 200) {
        emit(FailedResendOTPState(msg: response.msg));
        return;
      }
      emit(SuccessResendOTPState());
    } catch (e) {
      emit(FailedResendOTPState(msg: e.toString()));
    }
  }
}
