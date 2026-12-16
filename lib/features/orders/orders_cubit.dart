import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/list_order_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrdersCubit extends BaseCubit<OrdersState> {
  OrdersCubit(this.repository) : super(const OrdersState());

  final Repository repository;

  int _requestId = 0;

  void resetState() {
    _requestId++;
    emit(const OrdersState());
  }

  Future<ListOrderModelResponse?> getOrders({
    required int page,
    required int perPage,
  }) async {
    final requestId = ++_requestId;
    emit(const OrdersState(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isClosed || requestId != _requestId) return null;
      final token = prefs.getString(accessToken);
      if (token == null || token.isEmpty) throw Exception('Token is missing');

      final response = await repository.getAvailableOrders(
        token: "$bearer $token",
        page: page,
        limit: perPage,
      );

      if (isClosed || requestId != _requestId) return null;
      emit(OrdersState(
        listOrders: response.isScuccess ? response : null,
        code: response.code,
        msg: response.message,
        success: response.isScuccess,
      ));
      return response;
    } catch (error) {
      if (isClosed || requestId != _requestId) return null;
      emit(OrdersState(
        msg: error.toString(),
        code: error is ServiceException ? error.statusCode : null,
        success: false,
      ));
      return null;
    }
  }

  Future<void> acceptOrder({required int orderId}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.acceptOrder(
          token: "$bearer $token",
          id: orderId,
          body: {"note": "Tôi sẽ giao đơn hàng này"});
      if (response?.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response?.message,
            code: response?.code,
            acceptSuccess: true));
      } else {
        emit(state.copyWith(
            isLoading: false,
            msg: response?.message,
            code: response?.code,
            acceptSuccess: false));
      }
    } catch (e) {
      emit(state.copyWith(
          msg: e.toString(), isLoading: false, acceptSuccess: false));
    }
  }

  Future<void> acceptBatchOrder({required String batchId}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.acceptBatchOrder(
          token: "$bearer $token", body: {"batch_id": batchId});
      if (response.code == 200) {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
            acceptBatchSuccess: true));
      } else {
        emit(state.copyWith(
            isLoading: false,
            msg: response.message,
            code: response.code,
            acceptBatchSuccess: false));
      }
    } catch (e) {
      emit(state.copyWith(
          msg: e.toString(), isLoading: false, acceptBatchSuccess: false));
    }
  }
}

class OrdersState extends BaseState {
  const OrdersState(
      {super.isLoading,
      super.msg,
      super.code,
      super.success,
      this.listOrders,
      this.acceptSuccess,
      this.acceptBatchSuccess});
  final ListOrderModelResponse? listOrders;
  final bool? acceptSuccess;
  final bool? acceptBatchSuccess;

  @override
  OrdersState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      ListOrderModelResponse? listOrders,
      bool? acceptSuccess,
      bool? acceptBatchSuccess}) {
    return OrdersState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        listOrders: listOrders ?? this.listOrders,
        acceptSuccess: acceptSuccess ?? this.acceptSuccess,
        acceptBatchSuccess: acceptBatchSuccess ?? this.acceptBatchSuccess);
  }

  @override
  List<Object?> get props => [
        isLoading,
        msg,
        code,
        success,
        listOrders,
        acceptSuccess,
        acceptBatchSuccess
      ];
}
