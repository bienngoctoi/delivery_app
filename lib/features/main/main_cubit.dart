import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/main/main_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainCubit extends BaseCubit<MainState> {
  MainCubit(this.repository, {void Function()? onLoggedOut})
      : _onLoggedOut = onLoggedOut,
        super(const MainState());

  final Repository repository;
  final void Function()? _onLoggedOut;

  void resetState() => emit(const MainState());

  // Future<void> loadVehicles() async {
  //   emit(state.copyWith(isLoading: true));
  //   await Future.delayed(const Duration(seconds: 1));

  //   final mockData = [
  //     VehicleModel(name: 'Xe tải A', type: 'Truck', plate: '51A-12345'),
  //     VehicleModel(name: 'Xe bán tải B', type: 'Pickup', plate: '29C-67890'),
  //     VehicleModel(name: 'Xe container C', type: 'Container', plate: '43D-22222'),
  //   ];

  //   emit(state.copyWith(isLoading: false, vehicles: mockData));
  // }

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
