// import 'dart:convert';

import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:dio/dio.dart';

abstract class BaseRepository {
  Future<T> request<T>(Future Function() call) async {
    final result = await requestNullable(call);
    if (result != null) {
      print(
          '\n\n\n\n.........................................................................');
      print('Reponses --------------- $result ----------------');
      print(
          '\n\n\n\n.........................................................................');
      return result;
    }
    throw ServiceException.resultNull();
  }

  Future requestNullable(Future Function() call) async {
    try {
      // final hasInternet = await NetworkUtil.instance.hasInternet();
      // if (!hasInternet) throw NoInternetException();
      return await call();
    } on NoInternetException {
      rethrow;
    } on UnAuthorizeException {
      rethrow;
    } on DioException catch (error) {
      handleDioErrorResponse(error);
      return null;
    } catch (e) {
      throw ServiceException.unknow('Lỗi không xác định');
    }
  }

  void handleDioErrorResponse(DioException error) {
    // final statusCode = error.response?.statusCode;
    final response = error.response?.data;

    int statusCode = error.response?.statusCode ?? 9999;
    String? errorMessage;
    Object originError = error;

    if (response case {'code': int code, 'message': String message}) {
      statusCode = code;
      errorMessage = message;
    }

    errorMessage ??= switch (statusCode) {
      401 => 'Xác thực thất bại',
      500 || 502 || 503 => 'Lỗi máy chủ',
      _ => 'Đã có lỗi xảy ra, vui lòng thử lại !',
    };

    throw ServiceException(
      errorMessage,
      originError,
      statusCode,
    );

    // final responseString = response is String
    //     ? response
    //     : (response != null ? jsonEncode(response) : null);

    // if (statusCode == 401) {
    //   throw ServiceException(
    //     errorModel?.message ?? 'Unauthorized',
    //     responseString,
    //     statusCode,
    //   );
    // }

    // if ([500, 502, 503].contains(statusCode)) {
    //   throw ServiceException(
    //     errorModel?.message ?? 'Server Error',
    //     responseString,
    //     statusCode,
    //   );
    // }

    // if (errorModel != null) {
    //   throw ServiceException(
    //     errorModel.message,
    //     responseString,
    //     errorModel.statusCode ?? statusCode,
    //   );
    // }

    // if (response is String) {
    //   throw ServiceException(response, response, statusCode);
    // }

    // throw ServiceException.unknow();
  }
}
