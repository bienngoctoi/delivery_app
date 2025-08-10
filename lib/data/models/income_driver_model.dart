import 'package:equatable/equatable.dart';

class IncomeDriverModel extends Equatable {
  final bool? status;
  final int? code;
  final String? message;
  final List<IncomeDriverData>? data;

  const IncomeDriverModel({
    this.status,
    this.code,
    this.message,
    this.data,
  });

  factory IncomeDriverModel.fromJson(Map<String, dynamic> json) {
    return IncomeDriverModel(
      status: json['status'],
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? List<IncomeDriverData>.from(
              json['data'].map((e) => IncomeDriverData.fromJson(e)),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'code': code,
        'message': message,
        'data': data,
      };

  @override
  List<Object?> get props => [status, code, message, data];
}

class IncomeDriverData extends Equatable {
  final int? id;
  final int? driverId;
  final String? batchId;
  final String? totalFee;
  final String? platformFee;
  final String? driverNetIncome;
  final String? paidAt;

  const IncomeDriverData({
    this.id,
    this.driverId,
    this.batchId,
    this.totalFee,
    this.platformFee,
    this.driverNetIncome,
    this.paidAt,
  });

  factory IncomeDriverData.fromJson(Map<String, dynamic> json) {
    return IncomeDriverData(
      id: json['id'],
      driverId: json['driver_id'],
      batchId: json['batch_id'],
      totalFee: json['total_fee'],
      platformFee: json['platform_fee'],
      driverNetIncome: json['driver_net_income'],
      paidAt: json['paid_at'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'driver_id': driverId,
        'batch_id': batchId,
        'total_fee': totalFee,
        'platform_fee': platformFee,
        'driver_net_income': driverNetIncome,
        'paid_at': paidAt,
      };

  @override
  List<Object?> get props {
    return [
      id,
      driverId,
      batchId,
      totalFee,
      platformFee,
      driverNetIncome,
      paidAt,
    ];
  }
}
