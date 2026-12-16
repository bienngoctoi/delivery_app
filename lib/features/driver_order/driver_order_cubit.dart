import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/list_order_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DriverOrderCubit extends BaseCubit<DriverOrderState> {
  DriverOrderCubit(this.repository) : super(const DriverOrderState());

  final Repository repository;

  int _requestId = 0;

  void resetState() {
    _requestId++;
    emit(const DriverOrderState());
  }

  Future<ListOrderModelResponse?> getDriverOrder({
    required int page,
    required int perPage,
    required String status,
  }) async {
    final requestId = ++_requestId;
    emit(const DriverOrderState(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isClosed || requestId != _requestId) return null;
      final token = prefs.getString(accessToken);
      if (token == null || token.isEmpty) throw Exception('Token is missing');
      final response = await repository.getDriverOrders(
        token: "$bearer $token",
        page: page,
        perPage: perPage,
        status: status,
      );
      if (isClosed || requestId != _requestId) return null;
      emit(DriverOrderState(
        model: response.isScuccess ? response : null,
        code: response.code,
        msg: response.message,
        success: response.isScuccess,
      ));
      return response;
    } catch (error) {
      if (isClosed || requestId != _requestId) return null;
      emit(DriverOrderState(
        msg: error.toString(),
        code: error is ServiceException ? error.statusCode : null,
        success: false,
      ));
      return null;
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
