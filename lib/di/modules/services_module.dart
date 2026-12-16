import 'package:delivery_app/app/app_config.dart';
import 'package:delivery_app/core/services/pusher_service.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:get_it/get_it.dart';

void registerServicesModule(GetIt locator) {
  locator
    ..registerLazySingleton<PusherService>(() => PusherService())
    ..registerLazySingleton<SocketService>(
      () => SocketService(serverUrl: AppConfig().urlSocket),
    );
}
