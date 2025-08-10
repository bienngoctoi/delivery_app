import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/generate_qr_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DepositCubit extends BaseCubit<DepositState> {
  DepositCubit(this.repository) : super(const DepositState());

  final Repository repository;

  void resetState() => emit(const DepositState());

  Future<void> generateQr(
      {required int amount, required String description}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await repository.generateQr(
          token: "$bearer $token",
          body: {"amount": amount, "description": description});

      if (response.code == 200) {
        emit(state.copyWith(
            qrModel: response,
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
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }
}

class DepositState extends BaseState {
  const DepositState(
      {bool isLoading = false,
      String? msg,
      int? code,
      bool? success,
      this.qrModel})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);

  final GenerateQrModelResponse? qrModel;

  @override
  DepositState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      GenerateQrModelResponse? qrModel}) {
    return DepositState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        qrModel: qrModel ?? this.qrModel);
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success, qrModel];
}
