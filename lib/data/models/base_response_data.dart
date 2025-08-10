import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'base_response_data.g.dart';

@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class BaseResponseData<T> {
  final int? code;
  final String? message;
  final T? data;

  BaseResponseData({
    required this.code,
    required this.message,
    required this.data,
  });

  bool get isScuccess => code == 200;

  bool get hasError => error != null;

  Object? get error => isScuccess ? null : (message ?? 'Đã có lỗi xảy ra');

  factory BaseResponseData.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$BaseResponseDataFromJson<T>(json, fromJsonT);
}

@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class PagingResponseData<T> extends BaseResponseData<List<T>> {
  @protected
  @JsonKey(name: 'data')
  final PagingItem<T>? page;
  int? get currentPage => page?.currentPage;
  int? get lastPage => page?.lastPage;
  int? get perPage => page?.perPage;

  PagingResponseData({
    required super.code,
    required super.message,
    required this.page,
  }) : super(data: page?.items);

  factory PagingResponseData.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PagingResponseDataFromJson<T>(json, fromJsonT);
}

@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class PagingItem<T> {
  @JsonKey(name: 'data')
  final List<T>? items;

  final int? currentPage;
  final int? lastPage;
  final int? perPage;

  PagingItem({
    required this.items,
    this.currentPage,
    this.lastPage,
    this.perPage,
  });

  factory PagingItem.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PagingItemFromJson<T>(json, fromJsonT);
}

typedef JsonFactory<T> = T Function(Object? json);
