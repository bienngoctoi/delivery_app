import 'dart:async';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/action_route/action_route_cubit.dart';
import 'package:delivery_app/features/deposit/deposit_cubit.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_cubit.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_cubit.dart';
import 'package:delivery_app/features/driver_detail_order/driver_detail_order_cubit.dart';
import 'package:delivery_app/features/driver_income/driver_income_cubit.dart';
import 'package:delivery_app/features/driver_order/driver_order_cubit.dart';
import 'package:delivery_app/features/driver_wallet/driver_wallet_cubit.dart';
import 'package:delivery_app/features/edit_profile/edit_profile_cubit.dart';
import 'package:delivery_app/features/home_menu/home_cubit.dart';
import 'package:delivery_app/features/image_package/image_package_cubit.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_cubit.dart';
import 'package:delivery_app/features/reset_password/reset_password_cubit.dart';
import 'package:delivery_app/features/setting_service/setting_service_cubit.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_bloc.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_bloc.dart';
import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_cubit.dart';
import 'package:delivery_app/features/transfer_deposit/transfer_deposit_cubit.dart';
import 'package:delivery_app/features/upload_kyc/upload_kyc_cubit.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:delivery_app/app.dart';
import 'package:delivery_app/app/app_config.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/repositories/repository_impl.dart';
import 'package:delivery_app/data/sources/base_api.dart';
import 'package:delivery_app/features/login/login_cubit.dart';
import 'package:delivery_app/features/main/main_cubit.dart';
import 'package:delivery_app/features/sign_up/sign_up_cubit.dart';
import 'package:delivery_app/features/splash/splash_cubit.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';

void main() {
  runZonedGuarded(() async {
    await initializeComponents(Env.development);
    WidgetsFlutterBinding.ensureInitialized();
    AwesomeNotifications().initialize(
        null,
        [
          NotificationChannel(
            channelKey: 'general',
            channelName: 'Transacttion Notification',
            channelDescription: 'Thông báo khi giao dịch được cập nhật',
            defaultColor: Colors.orange,
            ledColor: Colors.white,
            playSound: true,
            importance: NotificationImportance.High,
          ),
        ],
        debug: true);
    runApp(const App(flavor: Env.development));
  }, (error, stack) {});
}

Future<void> initializeComponents(Env env) async {
  final baseApi = BaseApi(Dio()
    ..options.baseUrl = AppConfig.baseUrl(env)
    ..options.connectTimeout = const Duration(seconds: 10)
    ..options.receiveTimeout = const Duration(seconds: 20)
    ..options.sendTimeout = const Duration(seconds: 10));

  final repo = RepositoryImpl(baseApi);

  GetIt.instance
    ..registerSingleton<Repository>(repo)
    ..registerFactory(() => SplashCubit())
    ..registerLazySingleton(() => LoginCubit(repo))
    ..registerLazySingleton(() => ProfileCubit(repo))
    ..registerLazySingleton(() => SignUpCubit(repo))
    ..registerLazySingleton(() => SignUpBloc(repo))
    ..registerLazySingleton(() => VerifyPhoneCubit(repo))
    ..registerLazySingleton(() => VerifyPhoneBloc(repo))
    ..registerLazySingleton(() => HomeCubit(repo))
    ..registerLazySingleton(() => EditProfileCubit(repo))
    ..registerLazySingleton(() => OrdersCubit(repo))
    ..registerLazySingleton(() => DriverOrderCubit(repo))
    ..registerLazySingleton(() => UpdateBatchOrderCubit(repository: repo))
    ..registerLazySingleton(() => UploadKycCubit(repo))
    ..registerLazySingleton(() => PhoneForgotPassCubit(repo))
    ..registerLazySingleton(() => VerifyForgotCubit(repo))
    ..registerLazySingleton(() => ResetPasswordCubit(repo))
    ..registerLazySingleton(() => DriverDetailOrderCubit(repo))
    ..registerLazySingleton(() => ActionRouteCubit(repo))
    ..registerLazySingleton(() => DriverWalletCubit(repo))
    ..registerLazySingleton(() => DetailBatchCubit(repo))
    ..registerLazySingleton(() => DepositCubit(repo))
    ..registerLazySingleton(() => DepositQrcodeCubit(repo))
    ..registerLazySingleton(() => TransferDepositCubit(repo))
    ..registerLazySingleton(() => SettingServiceCubit(repo))
    ..registerLazySingleton(() => ImagePackageCubit(repo))
    ..registerLazySingleton(() => DriverIncomeCubit(repo))
    ..registerSingleton<PusherService>(PusherService())
    ..registerLazySingleton(() => MainCubit(repo));
}
