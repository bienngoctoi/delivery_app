import 'package:equatable/equatable.dart';

class SignUpResponseModel extends Equatable {
  final String msg;
  final int code;
  // final SignUpData? data;

  const SignUpResponseModel({
    required this.msg,
    required this.code,
    // this.data,
  });

  factory SignUpResponseModel.fromJson(Map<String, dynamic> json) {
    return SignUpResponseModel(
      msg: json['message'],
      code: json['code'],
      // data: json['data'] != null ? SignUpData.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [msg, code];
}

class SignUpData extends Equatable {
  final UserSignUpModel? user;

  const SignUpData({
    this.user,
  });

  factory SignUpData.fromJson(Map<String, dynamic> json) {
    return SignUpData(
      user: UserSignUpModel.fromJson(json['user']),
    );
  }

  @override
  List<Object?> get props => [user];
}

class UserSignUpModel extends Equatable {
  final int? id;
  final String? status;
  final String? phone;
  final String? createdAt;

  const UserSignUpModel({this.id, this.status, this.phone, this.createdAt});

  factory UserSignUpModel.fromJson(Map<String, dynamic> json) {
    return UserSignUpModel(
      id: json['id'],
      status: json['status'],
      phone: json['phone'],
      createdAt: json['created_at'],
    );
  }

  @override
  List<Object?> get props => [id, status, phone, createdAt];
}
