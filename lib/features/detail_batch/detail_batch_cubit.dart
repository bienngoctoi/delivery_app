import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/data/models/detail_batch_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailBatchCubit extends BaseCubit<DetailBatchState> {
  DetailBatchCubit(this.repository) : super(const DetailBatchState());

  final Repository repository;

  void resetState() => emit(const DetailBatchState());

  Future<void> getDetailBatch({
    required String batchId,
    DetailBatchModel? fallBackData,
  }) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      var response = await repository
          .getBatchDetail(token: "$bearer $token", body: {"batch_id": batchId});
      if (response.code == 200 || fallBackData != null) {
        if (!response.isScuccess) {
          response = BaseResponseData(
            code: 200,
            data: fallBackData!,
            message: null,
          );
        }
        emit(
          state.copyWith(
            detailBatch: response,
            isLoading: false,
            code: response.code,
            msg: response.message,
            success: true,
          ),
        );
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

class DetailBatchState extends BaseState {
  const DetailBatchState(
      {bool isLoading = false,
      String? msg,
      int? code,
      bool? success,
      this.detailBatch})
      : super(isLoading: isLoading, msg: msg, code: code, success: success);

  final DetailBatchModelResponse? detailBatch;

  @override
  DetailBatchState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      DetailBatchModelResponse? detailBatch}) {
    return DetailBatchState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
      detailBatch: detailBatch ?? this.detailBatch,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success, detailBatch];
}
