import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/data/repositories/repository.dart';

class VerifyForgotCubit extends BaseCubit<VerifyForgotState> {
  VerifyForgotCubit(this.repository) : super(const VerifyForgotState());

  final Repository repository;

  void resetState() => emit(const VerifyForgotState());

  Future<void> verifyForgotPass(
      {required String otp, required String phone}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final response = await repository.verifyForgotPassword(body: {
        "otp": otp,
        "phone": phone,
      });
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
      emit(state.copyWith(msg: e.toString(), success: false, isLoading: false));
    }
  }
}

class VerifyForgotState extends BaseState {
  const VerifyForgotState(
      {bool isLoading = false, String? msg, int? code, bool? success})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);

  @override
  VerifyForgotState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return VerifyForgotState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
