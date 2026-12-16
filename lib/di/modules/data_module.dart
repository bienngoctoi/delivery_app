import 'package:delivery_app/app/app_config.dart';
import 'package:delivery_app/core/environment.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/data/repositories/repository_impl.dart';
import 'package:delivery_app/data/sources/base_api.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

void registerDataModule(GetIt locator, Env environment) {
  locator
    ..registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl(environment),
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 10),
        ),
      ),
    )
    ..registerLazySingleton<BaseApi>(() => BaseApi(locator<Dio>()))
    ..registerLazySingleton<Repository>(
      () => RepositoryImpl(locator<BaseApi>()),
    );
}
