import 'dart:async';

import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/list_order_model_response.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/driver_order/driver_order_cubit.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Fake implements Repository {
  late Future<ListOrderModelResponse> Function() load;

  @override
  Future<ListOrderModelResponse> getDriverOrders({
    required String token,
    required int page,
    required int perPage,
    required String status,
  }) => load();

  @override
  Future<ListOrderModelResponse> getAvailableOrders({
    required String token,
    required int page,
    required int limit,
  }) => load();
}

void main() {
  final response = ListOrderModelResponse(code: 200, message: 'OK', page: null);
  final failed = ListOrderModelResponse(code: 422, message: 'Invalid', page: null);
  late _Repository repository;
  late OrdersCubit orders;
  late DriverOrderCubit driver;

  setUp(() {
    SharedPreferences.setMockInitialValues({accessToken: 'test'});
    repository = _Repository();
    orders = OrdersCubit(repository);
    driver = DriverOrderCubit(repository);
    addTearDown(orders.close);
    addTearDown(driver.close);
  });

  Future<ListOrderModelResponse?> loadDriver(String status) =>
      driver.getDriverOrder(page: 1, perPage: 10, status: status);

  test('available orders reject a failed page after a successful page', () async {
    repository.load = () async => response;
    final loading = orders.getOrders(page: 1, perPage: 10);
    expect(orders.state.isLoading, isTrue);
    expect(await loading, same(response));
    expect(orders.state.success, isTrue);
    expect(orders.state.listOrders, same(response));

    repository.load = () async => failed;
    await orders.getOrders(page: 2, perPage: 10);
    expect(orders.state.success, isFalse);
    expect(orders.state.isLoading, isFalse);
    expect(orders.state.code, 422);
    expect(orders.state.listOrders, isNull);
  });

  test('driver orders never return stale data after an error', () async {
    repository.load = () async => response;
    expect(await loadDriver('proces'), same(response));
    expect(driver.state.model, same(response));
    repository.load = () async => failed;
    await loadDriver('cancel');
    expect(driver.state.success, isFalse);
    expect(driver.state.code, 422);
    expect(driver.state.model, isNull);

    repository.load = () async => throw ServiceException('Expired', null, 401);
    expect(await loadDriver('success'), isNull);
    expect(driver.state.isLoading, isFalse);
    expect(driver.state.code, 401);
    expect(driver.state.msg, 'Expired');
  });

  test('an old request cannot overwrite the latest driver tab', () async {
    final started = Completer<void>();
    final pending = Completer<ListOrderModelResponse>();
    repository.load = () {
      started.complete();
      return pending.future;
    };
    final oldTab = loadDriver('proces');
    await started.future;
    repository.load = () async => response;
    await loadDriver('success');
    pending.complete(failed);
    expect(await oldTab, isNull);
    expect(driver.state.model, same(response));
    expect(driver.state.success, isTrue);
  });

  test('reset ignores an in-flight available orders error', () async {
    final started = Completer<void>();
    final pending = Completer<ListOrderModelResponse>();
    repository.load = () {
      started.complete();
      return pending.future;
    };
    final loading = orders.getOrders(page: 1, perPage: 10);
    await started.future;
    orders.resetState();
    pending.completeError(ServiceException.internalServerError());
    expect(await loading, isNull);
    expect(orders.state, const OrdersState());
  });
}
