import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverOrderCubit extends BaseCubit<DriverOrderState> {
  DriverOrderCubit(this.repository) : super(const DriverOrderState());

  final Repository repository;

  void resetState() => emit(const DriverOrderState());

  Future<void> getDriverOrder({
    required int page,
    required int perPage,
    required String status,
  }) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.getDriverOrders(
        token: "$bearer $token",
        page: page,
        perPage: perPage,
        status: status,
      );
      emit(state.copyWith(
          model: response,
          isLoading: false,
          code: response.code,
          msg: response.message,
          success: true));
    } catch (e) {
      emit(state.copyWith(isLoading: false, msg: e.toString(), success: false));
    }
  }
}

class DriverOrderState extends BaseState {
  const DriverOrderState(
      {super.isLoading, super.msg, super.code, super.success, this.model});
  final ListOrderModelResponse? model;

  @override
  DriverOrderState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      ListOrderModelResponse? model}) {
    return DriverOrderState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        model: model ?? this.model);
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success, model];
}
