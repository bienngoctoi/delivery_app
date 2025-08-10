import 'package:delivery_app/core/cubit/cubit.dart';

class MainState extends BaseState {
  const MainState(
      {bool isLoading = false,
      String? msg,
      int? code,
      this.isLogout = false,
      this.logoutSuccess = false})
      : super(isLoading: isLoading, msg: msg, code: code);
  final bool isLogout;
  final bool? logoutSuccess;
  @override
  MainState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      bool? isLogout,
      bool? logoutSuccess}) {
    return MainState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        isLogout: isLogout ?? this.isLogout,
        logoutSuccess: logoutSuccess ?? this.logoutSuccess);
  }

  @override
  List<Object?> get props => [isLoading, msg, code, isLogout, logoutSuccess];
}
