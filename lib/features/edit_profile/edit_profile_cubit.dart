import 'dart:io';

import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfileCubit extends BaseCubit<EditProfileState> {
  EditProfileCubit(this.repository) : super(const EditProfileState());
  final Repository repository;
  void resetState() => emit(const EditProfileState());

  Future<void> updateProfile({
    String? fullName,
    String? email,
    String? address,
    File? avatarFile,
  }) async {
    try {
      emit(state.copyWith(isLoading: true));

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(accessToken);
      if (token == null) throw Exception("Token is missing");

      final response = await repository.updateProfile(
        token: "$bearer $token",
        fullName: fullName,
        email: email,
        address: address,
        avatarFile: avatarFile,
      );

      emit(state.copyWith(
        isLoading: false,
        msg: response?.message,
        code: response?.code,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        msg: e.toString(),
      ));
    }
  }
}

class EditProfileState extends BaseState {
  const EditProfileState({
    bool isLoading = false,
    String? msg,
    int? code,
  }) : super(isLoading: isLoading, msg: msg, code: code);

  @override
  EditProfileState copyWith(
      {bool? isLoading, String? msg, int? code, bool? success}) {
    return EditProfileState(
      isLoading: isLoading ?? this.isLoading,
      msg: msg ?? this.msg,
      code: code ?? this.code,
    );
  }

  @override
  List<Object?> get props => [isLoading, msg, code];
}
