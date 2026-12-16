import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:delivery_app/data/models/error_model.dart';
import 'package:dio/dio.dart';

abstract class BaseRepository {
  Future<T> request<T>(Future<T?> Function() call) async {
    final result = await requestNullable<T>(call);
    if (result == null) throw ServiceException.resultNull();
    return result;
  }

  Future<T?> requestNullable<T>(Future<T?> Function() call) async {
    try {
      return await call();
    } on NoInternetException {
      rethrow;
    } on UnAuthorizeException {
      rethrow;
    } on ServiceException {
      rethrow;
    } on DioException catch (error, stackTrace) {
      Error.throwWithStackTrace(_serviceException(error), stackTrace);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ServiceException('Lỗi không xác định', error, 9999),
        stackTrace,
      );
    }
  }

  ServiceException _serviceException(DioException error) {
    final response = error.response;
    final data = response?.data;
    final body =
        data is Map<String, dynamic> ? ErrorModel.fromJson(data) : null;
    final statusCode = body?.statusCode ?? response?.statusCode ?? 9999;
    final message = body?.message ??
        switch (statusCode) {
          401 => 'Xác thực thất bại',
          500 || 502 || 503 => 'Lỗi máy chủ',
          _ => 'Đã có lỗi xảy ra, vui lòng thử lại!',
        };
    return ServiceException(message, error, statusCode);
  }
}
