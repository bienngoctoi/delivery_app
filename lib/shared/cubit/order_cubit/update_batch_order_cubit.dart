import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/data/models/common_success_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateBatchOrderCubit extends Cubit<UpdateBatchOrderState> {
  UpdateBatchOrderCubit({required this.repository})
      : super(UpdateBatchOrderState());

  final Repository repository;

  Future<UpdateBatchOrderState>
      _updateCallback<T extends UpdateBatchOrderState>(
    Future<CommonSuccessModel?> Function(String bearerToken) updateFunc,
    T Function(BaseResponseData data) responseFactory,
  ) async {
    try {
      emit(UpdateBatchOrderState(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await updateFunc('$bearer $token');
      if (response == null) throw Exception("Không tìm thấy dữ liệu");
      var state = responseFactory(response);
      emit(state);
      return state;
    } catch (e) {
      var state = UpdateBatchOrderState(
        error: e,
        isLoading: false,
      );
      emit(state);
      return state;
    }
  }

  Future<UpdateBatchOrderState> headingToPickupBatch(dynamic batchId) async {
    return _updateCallback(
      (token) => repository.headingToPickupBatch(
        token: token,
        id: batchId,
        body: {},
      ),
      (r) => UpdateBatchState.fromResponse(
        r,
        batchId: batchId,
      ),
    );
  }

  Future<UpdateBatchOrderState> pickupBatchOrder(dynamic batchId) async {
    return _updateCallback(
      (token) => repository.pickupBatchOrder(
        token: token,
        id: batchId,
        body: {},
      ),
      (r) => UpdateBatchState.fromResponse(
        r,
        batchId: batchId,
      ),
    );
  }

  Future<UpdateBatchOrderState> cancelBatchOrder(dynamic batchId) async {
    return _updateCallback(
      (token) => repository.cancelBatchOrder(
        token: token,
        id: batchId,
        body: {},
      ),
      (r) => UpdateBatchState.fromResponse(
        r,
        batchId: batchId,
      ),
    );
  }

  Future<UpdateBatchOrderState> completeBatchOrder(dynamic batchId) async {
    return _updateCallback(
      (token) => repository.completeBatchOrder(
        token: token,
        id: batchId,
        body: {},
      ),
      (r) => UpdateBatchState.fromResponse(
        r,
        batchId: batchId,
      ),
    );
  }

  Future<UpdateBatchOrderState> startDelivery(int orderId) async {
    return _updateCallback(
      (token) => repository.startDelivery(
        token: token,
        id: orderId,
        body: {"note": "Driver starts delivering order $orderId"},
      ),
      (r) => UpdateOrderState.fromResponse(
        r,
        orderId: orderId,
      ),
    );
  }

  Future<UpdateBatchOrderState> completeOrder(int orderId) async {
    return _updateCallback(
      (token) => repository.completeOrder(
        token: token,
        id: orderId,
        body: {"note": "Order with id: $orderId completed"},
      ),
      (r) => UpdateOrderState.fromResponse(
        r,
        orderId: orderId,
      ),
    );
  }

  Future<UpdateBatchOrderState> failDelivery(int orderId,
      {String? note}) async {
    return _updateCallback(
      (token) => repository.failDelivery(
        token: token,
        id: orderId,
        body: {"note": note ?? 'Failed'},
      ),
      (r) => UpdateOrderState.fromResponse(
        r,
        orderId: orderId,
      ),
    );
  }

  Future<UpdateBatchOrderState> acceptBatchOrder(dynamic batchId) async {
    return _updateCallback(
      (token) => repository.acceptBatchOrder(
        token: token,
        body: {
          'batch_id': batchId,
        },
      ),
      (r) => UpdateBatchState.fromResponse(
        r,
        batchId: batchId,
      ),
    );
  }
}
