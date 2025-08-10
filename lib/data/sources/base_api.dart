import 'dart:io';

import 'package:delivery_app/core/exceptions/dio_interceptor.dart';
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
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'base_api.g.dart';

@RestApi()
abstract class BaseApi {
  factory BaseApi(Dio dio, {String? baseUrl}) {
    dio.interceptors.add(DioInterceptor());
    return _BaseApi(dio, baseUrl: baseUrl);
  }
  //authentication
  @POST("/api/driver/auth/login")
  Future<LoginResponseModel> login({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/auth/logout")
  Future<LogoutModel> logout({
    @Header('Authorization') required String token,
  });

  @POST("/api/driver/info")
  Future<ProfileModel?> getUserProfile({
    @Header('Authorization') required String token,
  });

  @POST("/api/driver/update-info")
  @MultiPart()
  Future<CommonSuccessModel?> updateProfile({
    @Header('Authorization') required String token,
    @Part(name: 'full_name') String? fullName,
    @Part(name: 'email') String? email,
    @Part(name: 'address') String? address,
    @Part(name: 'avatar') File? avatar,
  });

  @POST("/api/driver/auth/register")
  @MultiPart()
  Future<SignUpResponseModel> signUp({
    @Part(name: "full_name") required String fullName,
    @Part(name: "phone") required String phone,
    @Part(name: "email") required String email,
    @Part(name: "address") String? address,
    @Part(name: "avatar") required File avatar,
    @Part(name: "password") required String password,
    @Part(name: "vehicle_type") required String vehicleType,
    @Part(name: "license_plate") required String licensePlate,
    @Part(name: "referral_code") String? referralCode,
  });

  @POST("/api/driver/auth/verify")
  Future<CommonSuccessModel> verifyOtp({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/auth/resend-otp")
  Future<ResendOtpPhoneModel> resendOtpPhone({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/auth/send-otp")
  Future<CommonSuccessModel> sendOtpMail({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/auth/upload-kyc")
  @MultiPart()
  Future<CommonSuccessModel> uploadKyc({
    @Header('Authorization') required String token,
    @Part(name: 'documents[0][document_type]') required String doc0Type,
    @Part(name: 'documents[0][file]') required File doc0File,
    @Part(name: 'documents[1][document_type]') required String doc1Type,
    @Part(name: 'documents[1][file]') required File doc1File,
    @Part(name: 'documents[2][document_type]') required String doc2Type,
    @Part(name: 'documents[2][file]') required File doc2File,
    @Part(name: 'documents[3][document_type]') required String doc3Type,
    @Part(name: 'documents[3][file]') required File doc3File,
    @Part(name: 'documents[4][document_type]') required String doc4Type,
    @Part(name: 'documents[4][file]') required File doc4File,
  });

  @POST("/api/driver/auth/forgot-password")
  Future<CommonSuccessModel> forgotPassword({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/auth/verify-forgot-password")
  Future<CommonSuccessModel> verifyForgotPassword({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/auth/reset-password")
  Future<CommonSuccessModel> resetPassword({
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/change-status")
  Future<CommonSuccessModel> updateActivityStatus({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  //file
  @POST("/api/user/file/upload")
  @MultiPart()
  Future<UploadFileModelRequest> uploadFile({
    @Part(name: 'file') required File file,
    @Part(name: 'directory') required String directory,
    @Part(name: 'custom_name') required String customName,
  });

  //orders
  @POST("/api/driver/orders")
  Future<PagingResponseData<DetailBatchModel>> getOrders({
    @Header('Authorization') required String token,
    @Field('page') required int page,
    @Field('limit') required int perPage,
  });

  @GET("/api/driver/orders/radius")
  Future<PagingResponseData<DetailBatchModel>> getAvailableOrder({
    @Header('Authorization') required String token,
    @Query('page') required int page,
    @Query('limit') required int limit,
  });

  @POST("/api/driver/orders/{id}/accept-order")
  Future<CommonSuccessModel> acceptOrder({
    @Header('Authorization') required String token,
    @Path() required int id,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/accept-batch-order")
  Future<CommonSuccessModel> acceptBatchOrder({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/{id}/cancel-order")
  Future<CommonSuccessModel> cancelOrder({
    @Header('Authorization') required String token,
    @Path() required int id,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/{id}/pickup-order")
  Future<CommonSuccessModel> pickupOrder({
    @Header('Authorization') required String token,
    @Path() required int id,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/pickup-batch-order")
  Future<CommonSuccessModel> pickupBatchOrder({
    @Header('Authorization') required String token,
    @Field('batch_id') required dynamic batchId,
  });

  @POST("/api/driver/orders/heading-to-pickup-batch")
  Future<CommonSuccessModel> headingToPickupBatch({
    @Header('Authorization') required String token,
    @Field('batch_id') required dynamic batchId,
  });

  @POST("/api/driver/orders/cancel-batch-order")
  Future<CommonSuccessModel> cancelBatchOrder({
    @Header('Authorization') required String token,
    @Field('batch_id') required dynamic batchId,
  });

  @POST("/api/driver/orders/complete-batch-order")
  Future<CommonSuccessModel> completeBatchOrder({
    @Header('Authorization') required String token,
    @Field('batch_id') required dynamic batchId,
  });

  @POST("/api/driver/orders/{id}/start-delivery")
  Future<CommonSuccessModel> startDelivery({
    @Header('Authorization') required String token,
    @Path() required int id,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/{id}/complete-order")
  Future<CommonSuccessModel> completeOrder({
    @Header('Authorization') required String token,
    @Path() required int id,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/{id}/fail-delivery")
  Future<CommonSuccessModel> failDelivery({
    @Header('Authorization') required String token,
    @Path() required int id,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/orders/detail")
  Future<DetailBatchModelResponse> getBatchDetail({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  //driver orders
  @POST("/api/driver/orders/my-order")
  Future<PagingResponseData<DetailBatchModel>> getDriverOrders({
    @Header('Authorization') required String token,
    @Field('status') required String status,
    @Field('page') required int page,
    @Field('limit') required int perPage,
  });

  //picture package
  @POST("/api/watermark/batch-upload")
  @MultiPart()
  Future<CommonSuccessModel> uploadImagePackage({
    @Header('Authorization') required String token,
    @Part(name: 'images[0]') required File image,
    @Part(name: 'latitude') required String latitude,
    @Part(name: 'longitude') required String longitude,
    @Part(name: 'table') required String table,
    @Part(name: 'id') required int id,
  });

  //list vehicles
  @GET("/api/user/vehicles")
  Future<List<VehicleModel>> getVehicles();

  //operation radius
  @POST("/api/driver/operation-radius/set")
  Future<CommonSuccessModel> setOperationRadius({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  //balance wallet
  @POST("/api/driver/wallet/balance")
  Future<BalanceWalletModelResponse> getBalanceWallet({
    @Header('Authorization') required String token,
  });

  @POST("/api/driver/wallet/transactions")
  Future<DriverTransactionModelResponse> getDriverTransactions({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/driver/wallet/transfer-to-deposit")
  Future<CommonSuccessModel> transferToDeposit({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/vietqr/generate-qr")
  Future<GenerateQrModelResponse> generateQr({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  @POST("/api/vietqr/simulate-vietqr-transaction")
  Future<CommonSuccessModel> simulateVietQrTransaction({
    @Header('Authorization') required String token,
    @Body() required Map<String, dynamic> body,
  });

  //driver income
  @GET("/api/driver/income-drivers")
  Future<IncomeDriverModel> getDriverIncome({
    @Header('Authorization') required String token,
    @Query("type") String? type,
    @Query("perpage") int? perpage,
    @Query("sort") String? sort,
    @Query("paid_at[between]") String? paidAtBetween,
    @Query("simple[paid_at]") String? simplePaidAt,
  });

  //driver service
  @GET("/api/driver/services")
  Future<DriverServiceModelResponse> getDriverService({
    @Header('Authorization') required String token,
  });

  @POST("/api/driver/{serviceId}/update-service")
  Future<CommonSuccessModel> updateService({
    @Header('Authorization') required String token,
    @Path() required int serviceId,
  });
}
