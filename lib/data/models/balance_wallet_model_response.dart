import 'package:equatable/equatable.dart';

class BalanceWalletModelResponse extends Equatable {
  const BalanceWalletModelResponse({this.message, this.code, this.data});
  final String? message;
  final int? code;
  final List<BalanceWalletModel>? data;

  factory BalanceWalletModelResponse.fromJson(Map<String, dynamic> json) {
    return BalanceWalletModelResponse(
      message: json['message'],
      code: json['code'],
      data: json['data'] != null
          ? List<BalanceWalletModel>.from(
              json['data'].map((x) => BalanceWalletModel.fromJson(x)))
          : null,
    );
  }

  @override
  List<Object?> get props => [message, code, data];
}

class BalanceWalletModel extends Equatable {
  final int? id;
  final int? driverId;
  final String? type;
  final int? balance;
  final String? createdAt;
  final String? updatedAt;

  const BalanceWalletModel({
    this.id,
    this.driverId,
    this.type,
    this.balance,
    this.createdAt,
    this.updatedAt,
  });

  factory BalanceWalletModel.fromJson(Map<String, dynamic> json) {
    return BalanceWalletModel(
      id: json['id'],
      driverId: json['driver_id'],
      type: json['type'],
      balance: json['balance'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  @override
  List<Object?> get props => [
        id,
        driverId,
        type,
        balance,
        createdAt,
        updatedAt,
      ];
}
