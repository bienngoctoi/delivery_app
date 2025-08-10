import 'dart:io';

import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UploadKycCubit extends BaseCubit<UploadKycState> {
  UploadKycCubit(this.repository) : super(const UploadKycState());

  final Repository repository;

  void resetState() => emit(const UploadKycState());

  Future<void> uploadKyc({
    required File frontIdCard,
    File? backIdCard,
    File? frontDriverLicense,
    File? backDriverLicense,
    File? portraitFile,
  }) async {
    try {
      emit(state.copyWith(isLoading: true));

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      final response = await repository.uploadKyc(
        token: "$bearer $token",
        doc0Type: "front_id_card",
        doc0File: frontIdCard,
        doc1Type: "back_id_card",
        doc1File: backIdCard ?? File(""),
        doc2Type: "front_driver_license",
        doc2File: frontDriverLicense ?? File(""),
        doc3Type: "back_driver_license",
        doc3File: backDriverLicense ?? File(""),
        doc4Type: "portrait",
        doc4File: portraitFile ?? File(""),
      );

      emit(state.copyWith(
          msg: response.message, isLoading: false, code: response.code));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), isLoading: false));
    }
  }
}

class UploadKycState extends BaseState {
  const UploadKycState(
      {bool isLoading = false, String? msg, int? code, bool? success})
      : super(code: code, msg: msg, isLoading: isLoading, success: success);

  @override
  UploadKycState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return UploadKycState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code, success];
}
