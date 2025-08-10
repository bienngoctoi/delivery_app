import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/driver_service_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingServiceCubit extends BaseCubit<SettingServiceState> {
  SettingServiceCubit(this.repository) : super(const SettingServiceState());

  final Repository repository;

  void resetState() => emit(const SettingServiceState());

  Future<void> getDriverService() async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.getDriverService(token: "$bearer $token");
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            success: true,
            code: response.code,
            model: response));
        return;
      }
      emit(state.copyWith(
          isLoading: false,
          msg: response.message,
          code: response.code,
          success: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, msg: e.toString(), success: false));
    }
  }

  Future<void> updateService({required int serviceId}) async {
    try {
      emit(state.copyWith(isLoading: true, changing: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      final response = await repository.updateService(
          token: "$bearer $token", serviceId: serviceId);
      if (response.code == 200) {
        emit(state.copyWith(
            changing: false, code: response.code, changeSuccess: true));
        return;
      }
      emit(state.copyWith(
          changing: false, code: response.code, changeSuccess: false));
    } catch (e) {
      emit(state.copyWith(
          changing: false, msg: e.toString(), changeSuccess: false));
    }
  }
}

class SettingServiceState extends BaseState {
  const SettingServiceState(
      {super.isLoading,
      super.code,
      super.msg,
      super.success,
      this.model,
      this.changing = false,
      this.changeSuccess});

  final DriverServiceModelResponse? model;
  final bool changing;
  final bool? changeSuccess;

  @override
  SettingServiceState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      DriverServiceModelResponse? model,
      bool? changing,
      bool? changeSuccess}) {
    return SettingServiceState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
      model: model ?? this.model,
      changing: changing ?? this.changing,
      changeSuccess: changeSuccess ?? this.changeSuccess,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, msg, code, success, model, changing, changeSuccess];
}
