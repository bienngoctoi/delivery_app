import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'profile_state.dart';

class ProfileCubit extends BaseCubit<ProfileState> {
  ProfileCubit(this.repository) : super(const ProfileState());

  final Repository repository;

  void resetState() => emit(const ProfileState());

  Future<void> getUserProfile() async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      final currentUser = await repository.getUserProfile(
        token: "$bearer $token",
      );

      emit(state.copyWith(
          currentUser: currentUser,
          isLoading: false,
          code: currentUser?.code,
          msg: currentUser?.msg));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        msg: e.toString(),
      ));
    }
  }

  Future<void> setOperationRadius(
      {required double latitude,
      required double longitude,
      required String address}) async {
    try {
      emit(state.copyWith(operating: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      await repository.setOperationRadius(token: "$bearer $token", body: {
        "center_latitude": latitude,
        "center_longitude": longitude,
        "radius_km": 10,
        "center_address": address
      });
      emit(state.copyWith(
        operating: false,
      ));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), operating: false));
    }
  }

  Future<void> updateActivityStatus({required String status}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      final response = await repository.updateActivityStatus(
          token: "$bearer $token", body: {"status": status});
      if (response.code == 200) {
        emit(state.copyWith(
          isLoading: false,
          onlineSuccess: true,
          code: response.code,
        ));
        return;
      }
      emit(state.copyWith(
        isLoading: false,
        onlineSuccess: false,
        msg: response.message,
        code: response.code,
      ));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }
}
