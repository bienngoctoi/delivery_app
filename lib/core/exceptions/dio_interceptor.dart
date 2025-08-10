import 'dart:developer';
import 'package:dio/dio.dart';

class DioInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Log thông tin về token nếu có trong headers
    if (options.headers.containsKey('Authorization')) {
      log("Token: ${options.headers['Authorization']}");
    }

    // Log thông tin request
    log("REQUEST[${options.method}] => PATH: ${options.path}");
    log("Full URL: ${options.uri}"); // URL đầy đủ bao gồm cả query parameters
    log("Query Parameters: ${options.queryParameters}");
    log("Request Headers: ${options.headers}");
    log("Request Data: ${options.data}");

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Log thông tin response
    log("RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}");
    log("Response Data: ${response.data}");

    super.onResponse(response, handler);
  }

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    log("ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}");
    log("Error Message: ${err.message}");

    super.onError(err, handler);
  }
}
