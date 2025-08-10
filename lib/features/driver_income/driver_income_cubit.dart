import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/income_driver_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverIncomeCubit extends BaseCubit<DriverIncomeState> {
  DriverIncomeCubit(this.repository) : super(const DriverIncomeState());

  final Repository repository;

  void resetState() => emit(const DriverIncomeState());

  Future<void> getDriverIncome(
      {String? paidAtBetween, String? simplePaidAt}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.getDriverIncome(
        token: "$bearer $token",
        type: "all",
        perpage: 10,
        sort: "id,desc",
        paidAtBetween: paidAtBetween,
        simplePaidAt: simplePaidAt,
      );
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
            model: response,
            success: true));
        return;
      }
      emit(state.copyWith(
          isLoading: false,
          msg: response.message,
          code: response.code,
          success: false));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }
}

class DriverIncomeState extends BaseState {
  const DriverIncomeState(
      {super.isLoading, super.msg, super.code, super.success, this.model});
  final IncomeDriverModel? model;

  @override
  DriverIncomeState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      IncomeDriverModel? model}) {
    return DriverIncomeState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        model: model ?? this.model);
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success, model];
}
