import 'package:delivery_app/features/main/main_cubit.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/features/splash/splash_cubit.dart';
import 'package:get_it/get_it.dart';

void registerAppModule(GetIt locator) {
  locator
    ..registerFactory(SplashCubit.new)
    ..registerLazySingleton(() => MainCubit(
          locator(),
          onLoggedOut: () => locator<SocketService>().disconnect(),
        ));
}
