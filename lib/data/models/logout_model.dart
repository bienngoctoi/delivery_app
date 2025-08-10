import 'package:equatable/equatable.dart';

class LogoutModel extends Equatable {
  final String msg;
  final int code;

  const LogoutModel({required this.msg, required this.code});

  factory LogoutModel.fromJson(Map<String, dynamic> json) {
    return LogoutModel(msg: json['message'], code: json['code']);
  }

  @override
  List<Object?> get props => [msg, code];
}
