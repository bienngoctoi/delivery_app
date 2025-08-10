import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransferDepositCubit extends BaseCubit<TransferDepositState> {
  TransferDepositCubit(this.repository) : super(const TransferDepositState());
  final Repository repository;

  void resetState() => emit(const TransferDepositState());

  Future<void> transferToDeposit({required int amount}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository
          .transferToDeposit(token: "$bearer $token", body: {"amount": amount});
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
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

class TransferDepositState extends BaseState {
  const TransferDepositState(
      {super.isLoading, super.msg, super.code, super.success});

  @override
  TransferDepositState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return TransferDepositState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
