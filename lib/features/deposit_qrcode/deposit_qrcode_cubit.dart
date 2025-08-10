import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DepositQrcodeCubit extends BaseCubit<DepositQrcodeState> {
  DepositQrcodeCubit(this.repository) : super(const DepositQrcodeState());

  final Repository repository;

  void resetState() => emit(const DepositQrcodeState());

  Future<void> simulateVietQrTransaction(
      {required String bankAccount,
      required String content,
      required int amount,
      required String bankCode}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await repository
          .simulateVietQrTransaction(token: "$bearer $token", body: {
        "bankAccount": bankAccount,
        "content": content,
        "amount": amount,
        "bankCode": bankCode,
        "transType": "C"
      });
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
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }
}

class DepositQrcodeState extends BaseState {
  const DepositQrcodeState(
      {bool isLoading = false, String? msg, int? code, bool? success})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);

  @override
  DepositQrcodeState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return DepositQrcodeState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
