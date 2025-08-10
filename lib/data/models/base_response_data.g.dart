// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_response_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseResponseData<T> _$BaseResponseDataFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    BaseResponseData<T>(
      code: (json['code'] as num?)?.toInt(),
      message: json['message'] as String?,
      data: _$nullableGenericFromJson(json['data'], fromJsonT),
    );

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) =>
    input == null ? null : fromJson(input);

PagingResponseData<T> _$PagingResponseDataFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    PagingResponseData<T>(
      code: (json['code'] as num?)?.toInt(),
      message: json['message'] as String?,
      page: json['data'] == null
          ? null
          : PagingItem<T>.fromJson(json['data'] as Map<String, dynamic>,
              (value) => fromJsonT(value)),
    );

PagingItem<T> _$PagingItemFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    PagingItem<T>(
      items: (json['data'] as List<dynamic>?)?.map(fromJsonT).toList(),
      currentPage: (json['current_page'] as num?)?.toInt(),
      lastPage: (json['last_page'] as num?)?.toInt(),
      perPage: (json['per_page'] as num?)?.toInt(),
    );
