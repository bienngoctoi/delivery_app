import 'dart:io';

import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/data/models/upload_file_model_request.dart';
import 'package:delivery_app/data/models/vehicle_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';

class SignUpCubit extends BaseCubit<SignUpState> {
  SignUpCubit(this.repository) : super(const SignUpState());
  final Repository repository;

  File? image;
  String? imageUrl;

  void resetState() {
    image = null;
    imageUrl = null;
    emit(const SignUpState());
  }

  Future<void> getVehicles() async {
    try {
      emit(state.copyWith(vehicleLoading: true));
      final response = await repository.getVehicles();
      emit(state.copyWith(
        vehicleList: response,
        vehicleLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(msg: e.toString(), vehicleLoading: false));
    }
  }

  Future<void> upLoadImage() async {
    final file = image;
    if (file == null) {
      emit(state.copyWith(
        uploadImage: false,
        uploadImageSuccess: false,
        msg: 'Vui lòng chọn ảnh trước khi tải lên',
      ));
      return;
    }
    final name = file.uri.pathSegments.last;
    final dot = name.lastIndexOf('.');
    final fileName = dot > 0 ? name.substring(0, dot) : name;
    try {
      emit(state.copyWith(uploadImage: true));
      final response = await repository.uploadFile(
          file: file, directory: 'AvatarDriver', customName: fileName);
      emit(state.copyWith(
          uploadImage: false,
          uploadImageSuccess: true,
          uploadModel: response,
          code: response?.code,
          msg: response?.message));
      imageUrl = response?.data?.fileUrl;
    } catch (e) {
      emit(state.copyWith(
          msg: e.toString(), uploadImage: false, uploadImageSuccess: false));
    }
  }

  Future<void> fullSignUp({
    required String fullName,
    required String phone,
    required String email,
    String? address,
    required File avatar,
    required String password,
    required String vehicleType,
    required String licensePlate,
    String? referralCode,
  }) async {
    try {
      emit(state.copyWith(isLoading: true));

      final signUpResponse = await repository.signUp(
          fullName: fullName,
          phone: phone,
          email: email,
          address: address,
          avatar: avatar,
          password: password,
          vehicleType: vehicleType,
          licensePlate: licensePlate,
          referralCode: referralCode);

      if (signUpResponse.code != 200) {
        emit(state.copyWith(
          isLoading: false,
          success: false,
          msg: signUpResponse.msg,
          code: signUpResponse.code,
        ));
        return;
      }

      emit(state.copyWith(
        isLoading: false,
        success: true,
        msg: signUpResponse.msg,
        code: signUpResponse.code,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        success: false,
        msg: e.toString(),
      ));
    }
  }

  Future<void> sendMailOtp({required String email}) async {
    try {
      emit(state.copyWith(sendingMailOtp: true));
      final response = await repository.sendOtpMail(body: {"email": email});
      emit(state.copyWith(
          sendingMailOtp: false,
          sendMailOtpSuccess: true,
          code: response.code,
          msg: response.message));
    } catch (e) {
      emit(state.copyWith(
          sendingMailOtp: false, sendMailOtpSuccess: false, msg: e.toString()));
    }
  }
}

class SignUpState extends BaseState {
  const SignUpState(
      {super.isLoading,
      super.msg,
      super.code,
      super.success,
      this.sendingMailOtp = false,
      this.sendMailOtpSuccess,
      this.uploadImage = false,
      this.uploadImageSuccess,
      this.uploadModel,
      this.vehicleLoading = false,
      this.vehicleList});

  final bool sendingMailOtp;
  final bool? sendMailOtpSuccess;
  final bool uploadImage;
  final bool? uploadImageSuccess;
  final UploadFileModelRequest? uploadModel;
  final bool vehicleLoading;
  final List<VehicleModel>? vehicleList;

  @override
  SignUpState copyWith(
      {bool? isLoading,
      String? msg,
      int? code,
      bool? success,
      bool? sendingMailOtp,
      bool? sendMailOtpSuccess,
      bool? uploadImage,
      bool? uploadImageSuccess,
      UploadFileModelRequest? uploadModel,
      bool? vehicleLoading,
      List<VehicleModel>? vehicleList}) {
    return SignUpState(
        isLoading: isLoading ?? this.isLoading,
        msg: msg ?? this.msg,
        code: code ?? this.code,
        success: success ?? this.success,
        sendingMailOtp: sendingMailOtp ?? this.sendingMailOtp,
        sendMailOtpSuccess: sendMailOtpSuccess ?? this.sendMailOtpSuccess,
        uploadImage: uploadImage ?? this.uploadImage,
        uploadImageSuccess: uploadImageSuccess ?? this.uploadImageSuccess,
        uploadModel: uploadModel ?? this.uploadModel,
        vehicleLoading: vehicleLoading ?? this.vehicleLoading,
        vehicleList: vehicleList ?? this.vehicleList);
  }

  @override
  List<Object?> get props => [
        isLoading,
        msg,
        code,
        success,
        sendingMailOtp,
        sendMailOtpSuccess,
        uploadImage,
        uploadImageSuccess,
        uploadModel,
        vehicleLoading,
        vehicleList
      ];
}
