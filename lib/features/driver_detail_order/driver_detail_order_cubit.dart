import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/detail_order_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverDetailOrderCubit extends BaseCubit<DriverDetailOrderState> {
  DriverDetailOrderCubit(this.repository)
      : super(const DriverDetailOrderState());

  final Repository repository;

  void resetState() => emit(const DriverDetailOrderState());

  Future<void> getDetailBatch({required String batchId}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await repository
          .getBatchDetail(token: "$bearer $token", body: {"batch_id": batchId});
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            code: response.code,
            msg: response.message,
            success: true));
        return;
      }
      emit(state.copyWith(
          isLoading: false,
          msg: response.message,
          code: response.code,
          success: false));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false, success: false));
    }
  }
}

class DriverDetailOrderState extends BaseState {
  const DriverDetailOrderState({
    bool isLoading = false,
    String? msg,
    int? code,
    bool? success,
    this.detailOrder,
    this.picking = false,
    this.pickSuccess,
    this.starting = false,
    this.startSuccess,
  }) : super(isLoading: isLoading, msg: msg, code: code, success: success);

  final DetailOrderModelResponse? detailOrder;
  final bool picking;
  final bool? pickSuccess;
  final bool starting;
  final bool? startSuccess;

  @override
  DriverDetailOrderState copyWith({
    bool? isLoading,
    String? msg,
    int? code,
    bool? success,
    DetailOrderModelResponse? detailOrder,
    bool? pickSuccess,
    bool? picking,
    bool? startSuccess,
    bool? starting,
  }) {
    return DriverDetailOrderState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
      detailOrder: detailOrder ?? this.detailOrder,
      pickSuccess: pickSuccess ?? this.pickSuccess,
      picking: picking ?? this.picking,
      startSuccess: startSuccess ?? this.startSuccess,
      starting: starting ?? this.starting,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        msg,
        code,
        success,
        detailOrder,
        pickSuccess,
        picking,
        startSuccess,
        starting
      ];
}
