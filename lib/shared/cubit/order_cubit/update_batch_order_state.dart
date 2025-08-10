import 'package:delivery_app/data/models/base_response_data.dart';

class UpdateBatchOrderState {
  final bool isLoading;
  final dynamic data;
  final Object? error;

  UpdateBatchOrderState({
    this.isLoading = true,
    this.data,
    this.error,
  });

  bool get hasError => error != null;
  bool get isSuccess => !isLoading && error == null;

  factory UpdateBatchOrderState.fromResponse(BaseResponseData r) {
    return UpdateBatchOrderState(
      data: r.data,
      error: r.error,
      isLoading: false,
    );
  }
}

class UpdateBatchState extends UpdateBatchOrderState {
  final String batchId;
  final BaseResponseData? response;

  UpdateBatchState({
    required this.batchId,
    this.response,
  }) : super(
          isLoading: response == null,
          error: response?.code == 200
              ? null
              : (response?.message ?? 'Đã có lỗi xảy ra'),
        );

  factory UpdateBatchState.fromResponse(
    BaseResponseData r, {
    required String batchId,
  }) {
    return UpdateBatchState(
      batchId: batchId,
      response: r,
    );
  }
}

class UpdateOrderState extends UpdateBatchOrderState {
  final int orderId;
  final BaseResponseData? response;

  UpdateOrderState({
    required this.orderId,
    this.response,
  }) : super(
          isLoading: response == null,
          error: response?.code == 200
              ? null
              : (response?.message ?? 'Đã có lỗi xảy ra'),
        );

  factory UpdateOrderState.fromResponse(
    BaseResponseData r, {
    required int orderId,
  }) {
    return UpdateOrderState(
      orderId: orderId,
      response: r,
    );
  }
}
