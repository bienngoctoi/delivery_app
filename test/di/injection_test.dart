import 'package:delivery_app/core/environment.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/data/sources/base_api.dart';
import 'package:delivery_app/di/injection.dart';
import 'package:delivery_app/features/login/login_cubit.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:delivery_app/features/splash/splash_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  const environments = <Env, String>{
    Env.development: 'http://103.216.119.162:8002',
    Env.qc: 'https://qc.vn',
    Env.staging: 'https://staging.vn',
    Env.production: 'https://api.deligo.vn',
  };
  const socketUrls = <Env, String>{
    Env.development: 'http://103.216.119.162:3033',
    Env.qc: 'http://103.216.119.162:3034',
    Env.staging: 'http://103.216.119.162:3035',
    Env.production: 'http://103.216.119.162:3036',
  };

  for (final entry in environments.entries) {
    test('configures dependencies for ${entry.key.name}', () async {
      final locator = GetIt.asNewInstance();
      addTearDown(locator.reset);

      configureDependencies(environment: entry.key, locator: locator);

      expect(locator<Dio>().options.baseUrl, entry.value);
      expect(locator.isRegistered<BaseApi>(), isTrue);
      expect(locator.isRegistered<Repository>(), isTrue);
      expect(locator.isRegistered<SocketService>(), isTrue);
      final socket = locator<SocketService>();
      expect(socket.serverUrl, socketUrls[entry.key]);
      expect(locator<SocketService>(), same(socket));
      expect(socket.status, SocketConnectionStatus.idle);
      expect(locator.isRegistered<LoginCubit>(), isTrue);
      expect(locator.isRegistered<OrdersCubit>(), isTrue);
      expect(locator.isRegistered<SplashCubit>(), isTrue);
    });
  }
}
