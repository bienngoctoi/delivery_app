import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActionRouteCubit extends BaseCubit<ActionRouteState> {
  ActionRouteCubit(this.repository) : super(const ActionRouteState());

  final Repository repository;

  void resetState() => emit(const ActionRouteState());

  Future<void> pickUp({required int orderId}) async {
    try {
      emit(state.copyWith(picking: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await repository.pickupOrder(
          token: "$bearer $token",
          id: orderId,
          body: {
            "note": "Driver picked up the package, will be delivered soon"
          });
      if (response?.code == 200) {
        emit(state.copyWith(
            picking: false,
            msg: response?.message,
            code: response?.code,
            pickSuccess: true));
        return;
      }
      emit(state.copyWith(
          picking: false,
          msg: response?.message,
          code: response?.code,
          pickSuccess: false));
    } catch (e) {
      emit(state.copyWith(
          msg: e.toString(), picking: false, pickSuccess: false));
    }
  }

  Future<void> startDelivery({required int orderId}) async {
    try {
      emit(state.copyWith(starting: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await repository.startDelivery(
          token: "$bearer $token",
          id: orderId,
          body: {"note": "Driver started to deliver the package"});
      if (response?.code == 200) {
        emit(state.copyWith(
            starting: false,
            msg: response?.message,
            code: response?.code,
            startSuccess: true));
        return;
      }
      emit(state.copyWith(
          starting: false,
          msg: response?.message,
          code: response?.code,
          startSuccess: false));
    } catch (e) {
      emit(state.copyWith(
          msg: e.toString(), starting: false, startSuccess: false));
    }
  }
}

class ActionRouteState extends BaseState {
  const ActionRouteState(
      {bool isLoading = false,
      String? msg,
      int? code,
      bool? success,
      this.picking = false,
      this.pickSuccess,
      this.starting = false,
      this.startSuccess})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);
  final bool picking;
  final bool? pickSuccess;
  final bool starting;
  final bool? startSuccess;

  @override
  ActionRouteState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      bool? pickSuccess,
      bool? startSuccess,
      bool? picking,
      bool? starting}) {
    return ActionRouteState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        pickSuccess: pickSuccess ?? this.pickSuccess,
        startSuccess: startSuccess ?? this.startSuccess,
        picking: picking ?? this.picking,
        starting: starting ?? this.starting);
  }

  @override
  List<Object?> get props => [
        isLoading,
        msg,
        code,
        success,
        pickSuccess,
        startSuccess,
        picking,
        starting
      ];
}
