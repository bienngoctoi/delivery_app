import 'package:delivery_app/core/cubit/cubit.dart';

class SplashCubit extends BaseCubit<SplashState> {
  SplashCubit() : super(const SplashState());

  void onInit() async {
    try {
      await Future.delayed(const Duration(seconds: 1));

      emit(state.copyWith(
        code: 200,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        msg: e.toString(),
      ));
    }
  }
}

class SplashState extends BaseState {
  const SplashState({super.isLoading, super.msg, super.code});

  @override
  SplashState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return SplashState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
    );
  }

  List<Object?> get props => [isLoading, msg, code];
}
