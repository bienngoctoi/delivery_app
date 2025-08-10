import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/data/repositories/repository.dart';

class PhoneForgotPassCubit extends BaseCubit<PhoneForgotPassState> {
  PhoneForgotPassCubit(this.repository) : super(const PhoneForgotPassState());

  final Repository repository;

  void resetState() => emit(const PhoneForgotPassState());

  Future<void> forgotPass({required String phone}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final response = await repository
          .forgotPassword(body: {"phone": phone, "otp_channel": "zalo"});
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
            success: true));
        return;
      }
      emit(state.copyWith(
          isLoading: false,
          msg: response.message,
          code: response.code,
          success: false));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false, success: false));
    }
  }
}

class PhoneForgotPassState extends BaseState {
  const PhoneForgotPassState(
      {bool isLoading = false, String? msg, int? code, bool? success})
      : super(code: code, isLoading: isLoading, msg: msg, success: success);

  @override
  PhoneForgotPassState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return PhoneForgotPassState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
