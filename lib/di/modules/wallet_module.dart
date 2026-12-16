import 'package:delivery_app/features/deposit/deposit_cubit.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_cubit.dart';
import 'package:delivery_app/features/driver_income/driver_income_cubit.dart';
import 'package:delivery_app/features/driver_wallet/driver_wallet_cubit.dart';
import 'package:delivery_app/features/transfer_deposit/transfer_deposit_cubit.dart';
import 'package:get_it/get_it.dart';

void registerWalletModule(GetIt locator) {
  locator
    ..registerLazySingleton(() => DriverWalletCubit(locator()))
    ..registerLazySingleton(() => DriverIncomeCubit(locator()))
    ..registerLazySingleton(() => DepositCubit(locator()))
    ..registerLazySingleton(() => DepositQrcodeCubit(locator()))
    ..registerLazySingleton(() => TransferDepositCubit(locator()));
}
