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
    final message = switch (map['message']) {
      String text => text.trim(),
      List messages => messages
          .whereType<String>()
          .map((text) => text.trim())
          .where((text) => text.isNotEmpty)
          .join(', '),
      _ => '',
    };
    final error = map['error'];
    return ErrorModel(
      statusCode: switch (map['code']) {
        int code => code,
        String code => int.tryParse(code),
        _ => null,
      },
      error: error is String ? error : null,
      message: message.isEmpty ? null : message,
    );
  }
}
