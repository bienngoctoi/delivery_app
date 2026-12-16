import 'package:delivery_app/core/cubit/cubit.dart';

class SplashCubit extends BaseCubit<SplashState> {
  SplashCubit() : super(const SplashState());

  Future<void> onInit() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!isClosed) emit(state.copyWith(code: 200));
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

  @override
  List<Object?> get props => [isLoading, msg, code];
}
