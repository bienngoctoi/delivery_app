import 'dart:io';

import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImagePackageCubit extends BaseCubit<ImagePackageState> {
  ImagePackageCubit(this.repository) : super(const ImagePackageState());

  final Repository repository;

  void resetState() => emit(const ImagePackageState());

  Future<void> uploadImage(
      {required File image,
      required int id,
      required String latitude,
      required String longitude,
      required String table}) async {
    try {
      emit(state.copyWith(isLoading: true));
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");
      var response = await repository.uploadImagePackage(
        token: "$bearer $token",
        image: image,
        latitude: latitude,
        longitude: longitude,
        table: table, // "order_batches || orders"
        id: id,
      );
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
          code: response.code,
          msg: response.message,
          success: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, msg: e.toString(), success: false));
    }
  }
}

class ImagePackageState extends BaseState {
  const ImagePackageState(
      {super.isLoading, super.msg, super.code, super.success});

  @override
  ImagePackageState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return ImagePackageState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
