import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/data/repositories/repository.dart';

class VerifyPhoneCubit extends BaseCubit<VerifyPhoneState> {
  VerifyPhoneCubit(this.repository) : super(const VerifyPhoneState());
  final Repository repository;

  void resetState() => emit(const VerifyPhoneState());

  Future<void> verifyOtp({required String otp, required String phone}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final response = await repository
          .verifyOtp(body: {"otp": otp, "phone": phone, "otp_channel": "zalo"});
      if (response.code != 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
            success: false));
        return;
      }
      emit(state.copyWith(
          isLoading: false,
          msg: response.message,
          code: response.code,
          success: true));
    } catch (e) {
      emit(state.copyWith(isLoading: false, msg: e.toString()));
    }
  }

  Future<void> resendOtpPhone({required String phone}) async {
    try {
      emit(state.copyWith(resending: true));
      final response = await repository
          .resendOtpPhone(body: {"phone": phone, "otp_channel": "zalo"});
      if (response?.code != 200) {
        emit(state.copyWith(
            resending: false,
            msg: response?.msg,
            code: response?.code,
            sendSuccess: false));
        return;
      }
      emit(state.copyWith(
          resending: false,
          msg: response?.msg,
          code: response?.code,
          sendSuccess: true));
    } catch (e) {
      emit(state.copyWith(resending: false, msg: e.toString()));
    }
  }
}

class VerifyPhoneState extends BaseState {
  const VerifyPhoneState(
      {bool isLoading = false,
      String? msg,
      int? code,
      this.resending = false,
      bool? success,
      this.sendSuccess})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);

  final bool resending;
  final bool? sendSuccess;

  @override
  VerifyPhoneState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? resending,
      bool? success,
      bool? sendSuccess}) {
    return VerifyPhoneState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      resending: resending ?? this.resending,
      success: success ?? this.success,
      sendSuccess: sendSuccess ?? this.sendSuccess,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, resending, success];
}
