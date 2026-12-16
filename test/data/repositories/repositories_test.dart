import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:delivery_app/data/repositories/repositories.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends BaseRepository {}

DioException _failedResponse(int statusCode, Object? data) {
  final options = RequestOptions(path: '/test');
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
    ),
  );
}

void main() {
  final repository = _Repository();

  test('returns the original result without printing response data', () async {
    final response = {'message': 'ok'};
    await expectLater(() async {
      final result = await repository.request(() async => response);
      expect(result, same(response));
    }, prints(isEmpty));
  });

  test('allows null only for nullable requests', () async {
    expect(await repository.requestNullable(() async => null), isNull);
    await expectLater(
      repository.request<String>(() async => null),
      throwsA(isA<ServiceException>()
          .having((e) => e.error, 'error', 'resultNull')),
    );
  });

  test('passes known errors through unchanged', () async {
    for (final error in [
      NoInternetException(),
      UnAuthorizeException(),
      ServiceException.serverMaintenanceError(),
    ]) {
      await expectLater(
        repository.request(() async => throw error),
        throwsA(same(error)),
      );
    }
  });

  test('preserves a server error and its cause', () async {
    final error = _failedResponse(400, {'code': 422, 'message': 'Invalid'});
    await expectLater(
      repository.request(() async => throw error),
      throwsA(isA<ServiceException>()
          .having((e) => e.statusCode, 'statusCode', 422)
          .having((e) => e.message, 'message', 'Invalid')
          .having((e) => e.error, 'error', same(error))),
    );
  });

  test('keeps validation messages when the body has no code', () async {
    final error = _failedResponse(422, {
      'message': [' Name required ', '', null, 'Phone required'],
    });
    await expectLater(
      repository.request(() async => throw error),
      throwsA(isA<ServiceException>()
          .having((e) => e.statusCode, 'statusCode', 422)
          .having(
              (e) => e.message, 'message', 'Name required, Phone required')),
    );
  });

  test('falls back to HTTP status for malformed or empty responses', () async {
    for (final body in [
      null,
      '<html>upstream error</html>',
      {'code': {}, 'message': '  '},
      {
        'error': {},
        'message': [null, {}]
      },
    ]) {
      await expectLater(
        repository.request(() async => throw _failedResponse(503, body)),
        throwsA(isA<ServiceException>()
            .having((e) => e.statusCode, 'statusCode', 503)
            .having((e) => e.message, 'message', 'Lỗi máy chủ')),
      );
    }
  });
}
