import 'dart:io';

import 'package:delivery_app/data/models/balance_wallet_model_response.dart';
import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:delivery_app/data/models/common_success_model.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/data/models/detail_batch_model_response.dart';
import 'package:delivery_app/data/models/driver_service_model_response.dart';
import 'package:delivery_app/data/models/driver_transaction_model_response.dart';
import 'package:delivery_app/data/models/generate_qr_model_response.dart';
import 'package:delivery_app/data/models/income_driver_model.dart';
import 'package:delivery_app/data/models/login_response_model.dart';
import 'package:delivery_app/data/models/logout_model.dart';
import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/data/models/resend_otp_phone_model.dart';
import 'package:delivery_app/data/models/sign_up_response_model.dart';
import 'package:delivery_app/data/models/upload_file_model_request.dart';
import 'package:delivery_app/data/models/vehicle_model.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';

abstract class Repository {
  Future<LoginResponseModel> login({
    required Map<String, dynamic> body,
  });

  Future<LogoutModel> logout({required String token});

  Future<ProfileModel?> getUserProfile({
    required String token,
  });

  Future<CommonSuccessModel?> updateProfile({
    required String token,
    String? fullName,
    String? email,
    String? address,
    File? avatarFile,
  });

  Future<SignUpResponseModel> signUp({
    required String fullName,
    required String phone,
    required String email,
    String? address,
    required File avatar,
    required String password,
    required String vehicleType,
    required String licensePlate,
    String? referralCode,
  });

  Future<CommonSuccessModel> verifyOtp({required Map<String, dynamic> body});

  Future<ResendOtpPhoneModel?> resendOtpPhone({
    required Map<String, String> body,
  });

  Future<CommonSuccessModel> sendOtpMail({required Map<String, dynamic> body});

  Future<CommonSuccessModel> uploadKyc({
    required String token,
    required String doc0Type,
    required File doc0File,
    required String doc1Type,
    required File doc1File,
    required String doc2Type,
    required File doc2File,
    required String doc3Type,
    required File doc3File,
    required String doc4Type,
    required File doc4File,
  });

  Future<CommonSuccessModel> forgotPassword(
      {required Map<String, dynamic> body});

  Future<CommonSuccessModel> verifyForgotPassword(
      {required Map<String, dynamic> body});

  Future<CommonSuccessModel> resetPassword(
      {required Map<String, dynamic> body});

  Future<CommonSuccessModel> updateActivityStatus({
    required String token,
    required Map<String, dynamic> body,
  });

  Future<UploadFileModelRequest?> uploadFile({
    required File file,
    required String directory,
    required String customName,
  });

  //orders
  Future<ListOrderModelResponse?> getOrders({
    required String token,
    required int page,
    required int perPage,
  });

  Future<PagingResponseData<DetailBatchModel>> getAvailableOrders({
    required String token,
    required int page,
    required int limit,
  });

  Future<CommonSuccessModel?> acceptOrder(
      {required String token,
      required int id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel> acceptBatchOrder({
    required String token,
    required Map<String, dynamic> body,
  });

  Future<CommonSuccessModel?> cancelOrder(
      {required String token,
      required int id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> pickupOrder(
      {required String token,
      required int id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> headingToPickupBatch(
      {required String token,
      required dynamic id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> pickupBatchOrder(
      {required String token,
      required dynamic id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> cancelBatchOrder(
      {required String token,
      required dynamic id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> completeBatchOrder(
      {required String token,
      required dynamic id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> startDelivery(
      {required String token,
      required int id,
      required Map<String, dynamic> body});

  Future<CommonSuccessModel?> completeOrder(
      {required String token,
      required int id,
      required Map<String, dynamic> body});
  Future<CommonSuccessModel?> failDelivery(
      {required String token,
      required int id,
      required Map<String, dynamic> body});

  Future<DetailBatchModelResponse> getBatchDetail({
    required String token,
    required Map<String, dynamic> body,
  });

  //driver orders
  Future<ListOrderModelResponse> getDriverOrders({
    required String token,
    required int page,
    required int perPage,
    required String status,
  });

  Future<CommonSuccessModel> uploadImagePackage({
    required String token,
    required File image,
    required String latitude,
    required String longitude,
    required String table,
    required int id,
  });

  //list vehicle
  Future<List<VehicleModel>> getVehicles();

  //set operation radius
  Future<CommonSuccessModel> setOperationRadius({
    required String token,
    required Map<String, dynamic> body,
  });

  //balance wallet
  Future<BalanceWalletModelResponse> getBalanceWallet({
    required String token,
  });

  Future<DriverTransactionModelResponse> getDriverTransactions({
    required String token,
    required Map<String, dynamic> body,
  });

  Future<CommonSuccessModel> transferToDeposit(
      {required String token, required Map<String, dynamic> body});

  Future<GenerateQrModelResponse> generateQr({
    required String token,
    required Map<String, dynamic> body,
  });

/*************  ✨ Windsurf Command ⭐  *************/
  /// Simulate VietQR transaction
  ///
  /// Simulate VietQR transaction to deposit money into wallet

/*******  22bb58a7-6636-41e7-a715-6b563f5cf4d9  *******/
  Future<CommonSuccessModel> simulateVietQrTransaction({
    required String token,
    required Map<String, dynamic> body,
  });

  //driver income
  Future<IncomeDriverModel> getDriverIncome({
    required String token,
    String? type,
    int? perpage,
    String? sort,
    String? paidAtBetween,
    String? simplePaidAt,
  });

  Future<DriverServiceModelResponse> getDriverService({
    required String token,
  });

  Future<CommonSuccessModel> updateService({
    required String token,
    required int serviceId,
  });
}
