import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/data/repositories/repository.dart';

class ResetPasswordCubit extends BaseCubit<ResetPasswordState> {
  ResetPasswordCubit(this.repository) : super(const ResetPasswordState());

  final Repository repository;

  void resetState() => emit(const ResetPasswordState());

  Future<void> resetPassword(
      {required String password,
      required String passwordConfirmation,
      required String phone,
      required String otp}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final response = await repository.resetPassword(body: {
        "phone": phone,
        "otp": otp,
        "password": password,
        "password_confirmation": passwordConfirmation,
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
      emit(state.copyWith(msg: e.toString(), isLoading: false, success: false));
    }
  }
}

class ResetPasswordState extends BaseState {
  const ResetPasswordState(
      {bool isLoading = false, String? msg, int? code, bool? success})
      : super(code: code, isLoading: isLoading, msg: msg, success: success);

  @override
  ResetPasswordState copyWith({
    bool? isLoading,
    String? msg,
    int? code,
    bool? success,
  }) {
    return ResetPasswordState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
