import 'package:delivery_app/features/edit_profile/edit_profile_cubit.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/features/home_menu/home_cubit.dart';
import 'package:delivery_app/features/setting_service/setting_service_cubit.dart';
import 'package:delivery_app/features/upload_kyc/upload_kyc_cubit.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:get_it/get_it.dart';

void registerProfileModule(GetIt locator) {
  locator
    ..registerLazySingleton(() => ProfileCubit(locator()))
    ..registerLazySingleton(() => EditProfileCubit(locator()))
    ..registerLazySingleton(() => HomeCubit(
          locator(),
          onLoggedOut: () => locator<SocketService>().disconnect(),
        ))
    ..registerLazySingleton(() => UploadKycCubit(locator()))
    ..registerLazySingleton(() => SettingServiceCubit(locator()));
}
