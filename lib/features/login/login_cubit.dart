import 'package:shared_preferences/shared_preferences.dart';
import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';

class LoginCubit extends BaseCubit<LoginState> {
  LoginCubit(this.repository) : super(const LoginState());
  final Repository repository;

  void resetState() => emit(const LoginState());

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (state.isLoading) return;
    emit(const LoginState(isLoading: true));

    try {
      final response = await repository.login(body: {
        "phone": username,
        "password": password,
      });

      if (response.code == 200 && response.data?.token.isNotEmpty == true) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString(accessToken, response.data!.token);
        await prefs.setInt("$userId", response.data?.driver.pkId ?? 0);
        await prefs.setString(fullName, response.data?.driver.cFullName ?? '');
        await prefs.setString(phone, username);
        await prefs.setString(pass, password);

        emit(state.copyWith(
          isLoading: false,
          msg: response.msg,
          code: response.code,
          isSuccess: true,
        ));
      } else {
        emit(state.copyWith(
          isLoading: false,
          msg: response.msg,
          code: response.code == 200 ? null : response.code,
          isSuccess: false,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        msg: 'Đã có lỗi xảy ra: ${e.toString()}',
        isSuccess: false,
      ));
    }
  }
}

class LoginState extends BaseState {
  const LoginState({
    this.isSuccess = false,
    bool isLoading = false,
    String? msg,
    int? code,
  }) : super(isLoading: isLoading, msg: msg, code: code);

  final bool isSuccess;

  @override
  bool get hasError => !isLoading && !isSuccess && code != 11 && msg != null;

  @override
  LoginState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      bool? isSuccess}) {
    return LoginState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        isSuccess: isSuccess ?? this.isSuccess);
  }

  @override
  List<Object?> get props => [isLoading, msg, code, isSuccess];
}
