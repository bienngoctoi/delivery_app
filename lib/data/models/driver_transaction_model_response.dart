import 'package:equatable/equatable.dart';

class DriverTransactionModelResponse extends Equatable {
  const DriverTransactionModelResponse({this.message, this.code, this.data});
  final String? message;
  final int? code;
  final DriverTransactionModel? data;

  factory DriverTransactionModelResponse.fromJson(Map<String, dynamic> json) {
    return DriverTransactionModelResponse(
      message: json['message'],
      code: json['code'],
      data: json['data'] != null
          ? DriverTransactionModel.fromJson(json['data'])
          : null,
    );
  }

  @override
  List<Object?> get props => [message, code, data];
}

class DriverTransactionModel extends Equatable {
  final TransactionPaginationModel? transactions;

  const DriverTransactionModel({this.transactions});

  factory DriverTransactionModel.fromJson(Map<String, dynamic> json) {
    return DriverTransactionModel(
      transactions: json['transactions'] != null
          ? TransactionPaginationModel.fromJson(json['transactions'])
          : null,
    );
  }

  @override
  List<Object?> get props => [transactions];
}

class TransactionPaginationModel extends Equatable {
  final int? currentPage;
  final List<TransactionData>? data;
  final int? lastPage;
  final String? path;
  final int? perPage;
  final int? to;
  final int? total;

  const TransactionPaginationModel({
    this.currentPage,
    this.data,
    this.lastPage,
    this.path,
    this.perPage,
    this.to,
    this.total,
  });

  factory TransactionPaginationModel.fromJson(Map<String, dynamic> json) {
    return TransactionPaginationModel(
      currentPage: json['current_page'],
      data: json['data'] != null
          ? (json['data'] as List).map((e) => TransactionData.fromJson(e)).toList()
          : null,
      lastPage: json['last_page'],
      path: json['path'],
      perPage: json['per_page'],
      to: json['to'],
      total: json['total'],
    );
  }

  @override
  List<Object?> get props => [currentPage, data, lastPage, path, perPage, to, total];
}

class TransactionData extends Equatable {
  final int? id;
  final int? walletId;
  final int? driverId;
  final String? type;
  final int? amount;
  final String? status;
  final dynamic referenceId;
  final dynamic referenceType;
  final dynamic description;
  final String? createdAt;
  final String? updatedAt;

  const TransactionData({
    this.id,
    this.walletId,
    this.driverId,
    this.type,
    this.amount,
    this.status,
    this.referenceId,
    this.referenceType,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) {
    return TransactionData(
      id: json['id'],
      walletId: json['wallet_id'],
      driverId: json['driver_id'],
      type: json['type'],
      amount: json['amount'],
      status: json['status'],
      referenceId: json['reference_id'],
      referenceType: json['reference_type'],
      description: json['description'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  @override
  List<Object?> get props => [
        id,
        walletId,
        driverId,
        type,
        amount,
        status,
        referenceId,
        referenceType,
        description,
        createdAt,
        updatedAt,
      ];
}
