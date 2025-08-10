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
import 'package:delivery_app/data/repositories/repositories.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/data/sources/base_api.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';

class RepositoryImpl extends BaseRepository implements Repository {
  RepositoryImpl(
    this.baseApi,
  );

  final BaseApi baseApi;

  //authentication
  @override
  Future<LoginResponseModel> login({
    required Map<String, dynamic> body,
  }) {
    return request<LoginResponseModel>(
      () => baseApi.login(body: body),
    );
  }

  @override
  Future<LogoutModel> logout({required String token}) {
    return request<LogoutModel>(() => baseApi.logout(token: token));
  }

  @override
  Future<ProfileModel?> getUserProfile({
    required String token,
  }) async {
    return request<ProfileModel>(
      () => baseApi.getUserProfile(
        token: token,
      ),
    );
  }

  @override
  Future<CommonSuccessModel?> updateProfile({
    required String token,
    String? fullName,
    String? email,
    String? address,
    File? avatarFile,
  }) async {
    // MultipartFile? avatarMultipart;

    // if (avatarFile != null) {
    //   avatarMultipart = await MultipartFile.fromFile(
    //     avatarFile.path,
    //     filename: avatarFile.path.split('/').last,
    //   );
    // }

    return request<CommonSuccessModel>(
      () => baseApi.updateProfile(
        token: token,
        fullName: fullName,
        email: email,
        address: address,
        avatar: avatarFile,
      ),
    );
  }

  @override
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
  }) {
    return request<SignUpResponseModel>(
      () => baseApi.signUp(
        fullName: fullName,
        phone: phone,
        email: email,
        address: address,
        avatar: avatar,
        password: password,
        vehicleType: vehicleType,
        licensePlate: licensePlate,
        referralCode: referralCode,
      ),
    );
  }

  @override
  Future<CommonSuccessModel> verifyOtp({required Map<String, dynamic> body}) {
    return request<CommonSuccessModel>(
      () => baseApi.verifyOtp(body: body),
    );
  }

  @override
  Future<ResendOtpPhoneModel?> resendOtpPhone({
    required Map<String, String> body,
  }) async {
    return request<ResendOtpPhoneModel>(
      () => baseApi.resendOtpPhone(body: body),
    );
  }

  @override
  Future<CommonSuccessModel> sendOtpMail({required Map<String, dynamic> body}) {
    return request<CommonSuccessModel>(
      () => baseApi.sendOtpMail(body: body),
    );
  }

  @override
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
  }) async {
    return request<CommonSuccessModel>(
      () => baseApi.uploadKyc(
        token: token,
        doc0Type: doc0Type,
        doc0File: doc0File,
        doc1Type: doc1Type,
        doc1File: doc1File,
        doc2Type: doc2Type,
        doc2File: doc2File,
        doc3Type: doc3Type,
        doc3File: doc3File,
        doc4Type: doc4Type,
        doc4File: doc4File,
      ),
    );
  }

  @override
  Future<CommonSuccessModel> forgotPassword(
      {required Map<String, dynamic> body}) async {
    return request<CommonSuccessModel>(
      () => baseApi.forgotPassword(body: body),
    );
  }

  @override
  Future<CommonSuccessModel> verifyForgotPassword(
      {required Map<String, dynamic> body}) async {
    return request<CommonSuccessModel>(
      () => baseApi.verifyForgotPassword(body: body),
    );
  }

  @override
  Future<CommonSuccessModel> resetPassword(
      {required Map<String, dynamic> body}) async {
    return request<CommonSuccessModel>(
      () => baseApi.resetPassword(body: body),
    );
  }

  @override
  Future<CommonSuccessModel> updateActivityStatus({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel>(
      () => baseApi.updateActivityStatus(token: token, body: body),
    );
  }

  @override
  Future<UploadFileModelRequest?> uploadFile({
    required File file,
    required String directory,
    required String customName,
  }) async {
    return request<UploadFileModelRequest>(() => baseApi.uploadFile(
        file: file, directory: directory, customName: customName));
  }

  //orders
  @override
  Future<ListOrderModelResponse?> getOrders({
    required String token,
    required int page,
    required int perPage,
  }) async {
    return request<ListOrderModelResponse?>(
      () => baseApi.getOrders(
        token: token,
        page: page,
        perPage: perPage,
      ),
    );
  }

  @override
  Future<PagingResponseData<DetailBatchModel>> getAvailableOrders({
    required String token,
    required int page,
    required int limit,
  }) async {
    return request<PagingResponseData<DetailBatchModel>>(() =>
        baseApi.getAvailableOrder(token: token, page: page, limit: limit));
  }

  @override
  Future<DetailBatchModelResponse> getBatchDetail(
      {required String token, required Map<String, dynamic> body}) async {
    return request<DetailBatchModelResponse>(
        () => baseApi.getBatchDetail(token: token, body: body));
  }

  @override
  Future<CommonSuccessModel?> acceptOrder({
    required String token,
    required int id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.acceptOrder(token: token, id: id, body: body));
  }

  @override
  Future<CommonSuccessModel> acceptBatchOrder({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel>(
        () => baseApi.acceptBatchOrder(token: token, body: body));
  }

  @override
  Future<CommonSuccessModel?> cancelOrder({
    required String token,
    required int id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.cancelOrder(token: token, id: id, body: body));
  }

  @override
  Future<CommonSuccessModel?> pickupOrder({
    required String token,
    required int id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.pickupOrder(token: token, id: id, body: body));
  }

  @override
  Future<CommonSuccessModel?> headingToPickupBatch({
    required String token,
    required dynamic id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.headingToPickupBatch(token: token, batchId: id));
  }

  @override
  Future<CommonSuccessModel?> pickupBatchOrder({
    required String token,
    required dynamic id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.pickupBatchOrder(token: token, batchId: id));
  }

  @override
  Future<CommonSuccessModel?> cancelBatchOrder({
    required String token,
    required dynamic id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.cancelBatchOrder(token: token, batchId: id));
  }

  @override
  Future<CommonSuccessModel?> completeBatchOrder({
    required String token,
    required dynamic id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.completeBatchOrder(token: token, batchId: id));
  }

  @override
  Future<CommonSuccessModel?> startDelivery({
    required String token,
    required int id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.startDelivery(token: token, id: id, body: body));
  }

  @override
  Future<CommonSuccessModel?> completeOrder({
    required String token,
    required int id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.completeOrder(token: token, id: id, body: body));
  }

  @override
  Future<CommonSuccessModel?> failDelivery({
    required String token,
    required int id,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel?>(
        () => baseApi.failDelivery(token: token, id: id, body: body));
  }

  //driver orders
  @override
  Future<ListOrderModelResponse> getDriverOrders({
    required String token,
    required int page,
    required int perPage,
    required String status,
  }) async {
    return request<ListOrderModelResponse>(() => baseApi.getDriverOrders(
          token: token,
          page: page,
          perPage: perPage,
          status: status,
        ));
  }

  @override
  Future<CommonSuccessModel> uploadImagePackage({
    required String token,
    required File image,
    required String latitude,
    required String longitude,
    required String table,
    required int id,
  }) async {
    return request<CommonSuccessModel>(() => baseApi.uploadImagePackage(
          token: token,
          image: image,
          latitude: latitude,
          longitude: longitude,
          table: table,
          id: id,
        ));
  }

  //list vehicle
  @override
  Future<List<VehicleModel>> getVehicles() async {
    return request<List<VehicleModel>>(() => baseApi.getVehicles());
  }

  //operation radius
  @override
  Future<CommonSuccessModel> setOperationRadius({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel>(
        () => baseApi.setOperationRadius(token: token, body: body));
  }

  //balance wallet
  @override
  Future<BalanceWalletModelResponse> getBalanceWallet({
    required String token,
  }) async {
    return request<BalanceWalletModelResponse>(
        () => baseApi.getBalanceWallet(token: token));
  }

  @override
  Future<DriverTransactionModelResponse> getDriverTransactions({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<DriverTransactionModelResponse>(
        () => baseApi.getDriverTransactions(token: token, body: body));
  }

  @override
  Future<CommonSuccessModel> transferToDeposit({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel>(
        () => baseApi.transferToDeposit(token: token, body: body));
  }

  @override
  Future<GenerateQrModelResponse> generateQr({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<GenerateQrModelResponse>(
        () => baseApi.generateQr(token: token, body: body));
  }

  @override
  Future<CommonSuccessModel> simulateVietQrTransaction({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    return request<CommonSuccessModel>(
        () => baseApi.simulateVietQrTransaction(token: token, body: body));
  }

  //driver Income
  @override
  Future<IncomeDriverModel> getDriverIncome({
    required String token,
    String? type,
    int? perpage,
    String? sort,
    String? paidAtBetween,
    String? simplePaidAt,
  }) async {
    return request<IncomeDriverModel>(() => baseApi.getDriverIncome(
          token: token,
          type: type,
          perpage: perpage,
          sort: sort,
          paidAtBetween: paidAtBetween,
          simplePaidAt: simplePaidAt,
        ));
  }

  @override
  Future<DriverServiceModelResponse> getDriverService({
    required String token,
  }) async {
    return request<DriverServiceModelResponse>(
        () => baseApi.getDriverService(token: token));
  }

  @override
  Future<CommonSuccessModel> updateService({
    required String token,
    required int serviceId,
  }) async {
    return request<CommonSuccessModel>(
        () => baseApi.updateService(token: token, serviceId: serviceId));
  }
}
