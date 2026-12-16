import 'dart:async';

import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/common_success_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/features/driver_order/driver_order_route.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/dialog/order_socket_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Fake implements Repository {
  late Future<CommonSuccessModel> Function() accept;
  int calls = 0;
  final acceptedIds = <Object?>[];

  @override
  Future<CommonSuccessModel> acceptBatchOrder({
    required String token,
    required Map<String, dynamic> body,
  }) {
    calls++;
    acceptedIds.add(body['batch_id']);
    return accept();
  }
}

void main() {
  late _Repository repository;
  late UpdateBatchOrderCubit cubit;

  setUp(() {
    SharedPreferences.setMockInitialValues({accessToken: 'test-token'});
    repository = _Repository();
    cubit = UpdateBatchOrderCubit(repository: repository);
    GetIt.I.registerSingleton(cubit);
  });

  tearDown(() async {
    await cubit.close();
    await GetIt.I.reset();
  });

  Future<void> showOrder(
    WidgetTester tester,
    Map<String, dynamic> data,
    ValueChanged<bool?> onResult,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (context, _) {
          ScreenUtil.init(context, designSize: const Size(360, 690));
          return Scaffold(
            body: TextButton(
              onPressed: () async => onResult(
                await showNewOrderDialog(context, data),
              ),
              child: const Text('Open order'),
            ),
          );
        },
      ),
      GoRoute(
        path: '/orders',
        name: DriverOrderRoute.routeName,
        builder: (_, __) => const Scaffold(body: Text('Accepted orders')),
      ),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Open order'));
    await tester.pumpAndSettle();
  }

  testWidgets('accepts once through REST and navigates only after success',
      (tester) async {
    final pending = Completer<CommonSuccessModel>();
    repository.accept = () => pending.future;
    bool? result;
    await showOrder(
      tester,
      {
        'order': {'batch_id': 'batch-1', 'orders': []}
      },
      (value) => result = value,
    );

    final acceptButton = find.widgetWithText(TextButton, 'Nhận hàng');
    await tester.ensureVisible(acceptButton);
    await tester.tap(acceptButton);
    await tester.tap(acceptButton);
    await tester.pump();
    expect(repository.calls, 1);
    expect(repository.acceptedIds, ['batch-1']);
    expect(find.text('Accepted orders'), findsNothing);
    expect(tester.widget<TextButton>(acceptButton).onPressed, isNull);

    pending.complete(CommonSuccessModel(code: 200, message: 'OK'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Accepted orders'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps a failed acceptance open and allows retry',
      (tester) async {
    repository.accept =
        () async => CommonSuccessModel(code: 409, message: 'Đơn đã có tài xế');
    bool? result;
    await showOrder(
      tester,
      {
        'order': {'batch_id': 12, 'orders': 'invalid'},
        'distanceGoogleMap': []
      },
      (value) => result = value,
    );
    var globalFeedbackCount = 0;
    final subscription = cubit.stream.listen((_) => globalFeedbackCount++);
    addTearDown(subscription.cancel);

    final acceptButton = find.widgetWithText(TextButton, 'Nhận hàng');
    await tester.ensureVisible(acceptButton);
    await tester.tap(acceptButton);
    await tester.pumpAndSettle();
    expect(repository.calls, 1);
    expect(repository.acceptedIds, ['12']);
    expect(find.text('Đơn đã có tài xế'), findsOneWidget);
    expect(find.text('Accepted orders'), findsNothing);
    expect(result, isNull);
    expect(globalFeedbackCount, 0);

    repository.accept = () async => CommonSuccessModel(code: 200);
    await tester.ensureVisible(acceptButton);
    await tester.tap(acceptButton);
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
    expect(result, isTrue);
    expect(find.text('Accepted orders'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('malformed payload disables acceptance and can be dismissed',
      (tester) async {
    bool? result;
    await showOrder(
      tester,
      {
        'order': ['invalid'],
        'distanceGoogleMap': 'invalid'
      },
      (value) => result = value,
    );
    expect(find.text('Không tìm thấy mã đơn hàng.'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Nhận hàng'))
          .onPressed,
      isNull,
    );
    final rejectButton = find.widgetWithText(TextButton, 'Từ chối');
    await tester.ensureVisible(rejectButton);
    await tester.tap(rejectButton);
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(repository.calls, 0);
    expect(tester.takeException(), isNull);
  });
}
