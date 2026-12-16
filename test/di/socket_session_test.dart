import 'dart:async';

import 'package:delivery_app/core/environment.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/models/logout_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/di/injection.dart';
import 'package:delivery_app/features/home_menu/home_cubit.dart';
import 'package:delivery_app/features/main/main_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Fake implements Repository {
  final logoutTokens = <String>[];
  late Future<LogoutModel> Function() logoutResponse;

  @override
  Future<LogoutModel> logout({required String token}) {
    logoutTokens.add(token);
    return logoutResponse();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GetIt locator;
  late _Repository repository;
  late SharedPreferences preferences;
  late SocketService socket;

  setUp(() async {
    SharedPreferences.setMockInitialValues({accessToken: 'session-a'});
    preferences = await SharedPreferences.getInstance();
    locator = GetIt.asNewInstance();
    configureDependencies(environment: Env.production, locator: locator);
    addTearDown(locator.reset);
    repository = _Repository();
    // Replace the lazy repository before resolving either logout Cubit.
    await locator.unregister<Repository>();
    locator.registerSingleton<Repository>(repository);
    socket = locator<SocketService>();
    expect(socket.status, SocketConnectionStatus.idle);
  });

  for (final usesHomeCubit in [true, false]) {
    final endpoint = usesHomeCubit ? 'home' : 'main';

    test('successful $endpoint logout removes token and ends socket session',
        () async {
      repository.logoutResponse =
          () async => const LogoutModel(msg: 'OK', code: 200);
      if (usesHomeCubit) {
        final cubit = locator<HomeCubit>();
        addTearDown(cubit.close);
        expect(cubit.repository, same(repository));
        await cubit.logout();
        expect(cubit.state.logoutSuccess, isTrue);
        expect(cubit.state.isLogout, isFalse);
      } else {
        final cubit = locator<MainCubit>();
        addTearDown(cubit.close);
        expect(cubit.repository, same(repository));
        await cubit.logout();
        expect(cubit.state.logoutSuccess, isTrue);
        expect(cubit.state.isLogout, isFalse);
      }

      expect(repository.logoutTokens, ['Bearer session-a']);
      expect(preferences.getString(accessToken), isNull);
      expect(socket.status, SocketConnectionStatus.disconnected);
      expect(locator<SocketService>(), same(socket));
      await socket.retry();
      expect(socket.status, SocketConnectionStatus.disconnected);
    });

    test('failed $endpoint logout keeps token and socket session', () async {
      repository.logoutResponse =
          () async => const LogoutModel(msg: 'Try again', code: 503);
      if (usesHomeCubit) {
        final cubit = locator<HomeCubit>();
        addTearDown(cubit.close);
        await cubit.logout();
        expect(cubit.state.logoutSuccess, isFalse);
        expect(cubit.state.isLogout, isFalse);
        expect(cubit.state.code, 503);
      } else {
        final cubit = locator<MainCubit>();
        addTearDown(cubit.close);
        await cubit.logout();
        expect(cubit.state.logoutSuccess, isFalse);
        expect(cubit.state.isLogout, isFalse);
        expect(cubit.state.code, 503);
      }

      expect(repository.logoutTokens, ['Bearer session-a']);
      expect(preferences.getString(accessToken), 'session-a');
      expect(socket.status, SocketConnectionStatus.idle);
    });

    test('$endpoint logout waits for server success before ending session',
        () async {
      final response = Completer<LogoutModel>();
      final called = Completer<void>();
      repository.logoutResponse = () {
        called.complete();
        return response.future;
      };
      final Future<void> loggingOut;
      if (usesHomeCubit) {
        final cubit = locator<HomeCubit>();
        addTearDown(cubit.close);
        loggingOut = cubit.logout();
      } else {
        final cubit = locator<MainCubit>();
        addTearDown(cubit.close);
        loggingOut = cubit.logout();
      }

      await called.future;
      expect(repository.logoutTokens, ['Bearer session-a']);
      expect(preferences.getString(accessToken), 'session-a');
      expect(socket.status, SocketConnectionStatus.idle);

      response.complete(const LogoutModel(msg: 'OK', code: 200));
      await loggingOut;
      expect(preferences.getString(accessToken), isNull);
      expect(socket.status, SocketConnectionStatus.disconnected);
    });
  }
}
