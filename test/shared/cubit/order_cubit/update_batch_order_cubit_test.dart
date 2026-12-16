import 'dart:async';

import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/common_success_model.dart';
import 'package:delivery_app/data/repositories/repository.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Fake implements Repository {
  late Future<CommonSuccessModel> Function() accept;
  int calls = 0;

  @override
  Future<CommonSuccessModel> acceptBatchOrder({
    required String token,
    required Map<String, dynamic> body,
  }) {
    calls++;
    return accept();
  }
}

void main() {
  late _Repository repository;
  late UpdateBatchOrderCubit cubit;

  setUp(() {
    SharedPreferences.setMockInitialValues({accessToken: 'session-a'});
    repository = _Repository();
    cubit = UpdateBatchOrderCubit(repository: repository);
    addTearDown(cubit.close);
  });

  test('does not send order acceptance with an empty session token', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accessToken, '  ');

    final result = await cubit.acceptBatchOrder('batch-1');
    expect(result.isSuccess, isFalse);
    expect(repository.calls, 0);
    expect(cubit.state.isLoading, isFalse);
  });

  test('a response from the logged out session cannot publish success',
      () async {
    final started = Completer<void>();
    final pending = Completer<CommonSuccessModel>();
    repository.accept = () {
      started.complete();
      return pending.future;
    };
    final states = <UpdateBatchOrderState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    final accepting = cubit.acceptBatchOrder('batch-1');
    await started.future;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(accessToken);
    pending.complete(CommonSuccessModel(code: 200));

    expect((await accepting).isSuccess, isFalse);
    expect(states, hasLength(1));
    expect(states.single.isLoading, isTrue);
    expect(repository.calls, 1);
  });

  test('an error from an old session does not appear in the new session',
      () async {
    final started = Completer<void>();
    final pending = Completer<CommonSuccessModel>();
    repository.accept = () {
      started.complete();
      return pending.future;
    };
    final states = <UpdateBatchOrderState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    final accepting = cubit.acceptBatchOrder('batch-1');
    await started.future;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(accessToken, 'session-b');
    pending.completeError(StateError('old session failed'));

    final result = await accepting;
    expect(result.isSuccess, isFalse);
    expect(result.error.toString(), isNot(contains('old session failed')));
    expect(states, hasLength(1));
  });
}
