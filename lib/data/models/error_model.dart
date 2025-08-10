import 'package:equatable/equatable.dart';

class ErrorModel extends Equatable {
  final int? statusCode;
  final String? error;
  final String? message;

  const ErrorModel({
    this.statusCode,
    this.error,
    this.message,
  });

  @override
  List<Object?> get props => [
        statusCode,
        error,
        message,
      ];

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': statusCode,
        'error': error,
        'message': message,
      };

  factory ErrorModel.fromJson(Map<String, dynamic> map) {
    return ErrorModel(
      statusCode: map['code'], error: map['error'], message: map['message'],
      // message: map['message'] != null
      //     ? map['message'] is List
      //         ? (map['message'] as List).join(', ')
      //         : map['message']
      //     : null,
    );
  }
}
