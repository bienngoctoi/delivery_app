import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeCubit extends BaseCubit<HomeState> {
  HomeCubit(this.repository, {void Function()? onLoggedOut})
      : _onLoggedOut = onLoggedOut,
        super(const HomeState());

  final Repository repository;
  final void Function()? _onLoggedOut;

  void resetState() => emit(const HomeState());

  Future<void> setOperationRadius(
      {required double latitude,
      required double longitude,
      required String address}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      final response =
          await repository.setOperationRadius(token: "$bearer $token", body: {
        "center_latitude": latitude,
        "center_longitude": longitude,
        "radius_km": 10,
        "center_address": address
      });
      if (response.code == 200) {
        emit(state.copyWith(
          isLoading: false,
          code: response.code,
        ));
        return;
      }
      emit(state.copyWith(
        isLoading: false,
        code: response.code,
      ));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }

  Future<void> updateActivityStatus({required String status}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      final response = await repository.updateActivityStatus(
          token: "$bearer $token", body: {"activity_status": status});
      if (response.code == 200) {
        emit(state.copyWith(
          isLoading: false,
          success: true,
          code: response.code,
        ));
        return;
      }
      emit(state.copyWith(
        isLoading: false,
        success: false,
        code: response.code,
      ));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }

  Future<void> logout() async {
    try {
      emit(state.copyWith(isLogout: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      final response = await repository.logout(token: "$bearer $token");
      if (response.code == 200) {
        await prefs.remove(accessToken);
        _onLoggedOut?.call();
        emit(state.copyWith(
            isLogout: false,
            msg: response.msg,
            code: response.code,
            logoutSuccess: true));
        return;
      } else {
        emit(state.copyWith(
            isLogout: false,
            msg: response.msg,
            code: response.code,
            logoutSuccess: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, msg: e.toString()));
    }
  }
}

class HomeState extends BaseState {
  const HomeState(
      {bool isLoading = false,
      String? msg,
      int? code,
      bool? success,
      this.isLogout = false,
      this.logoutSuccess = false})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);
  final bool isLogout;
  final bool? logoutSuccess;
  @override
  HomeState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      bool? isLogout,
      bool? logoutSuccess}) {
    return HomeState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        isLogout: isLogout ?? this.isLogout,
        logoutSuccess: logoutSuccess ?? this.logoutSuccess);
  }

  @override
  List<Object?> get props =>
      [isLoading, msg, code, isLogout, logoutSuccess, success];
}
