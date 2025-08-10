import 'package:equatable/equatable.dart';

class GenerateQrModelResponse extends Equatable {
  final String? message;
  final int? code;
  final GenerateQrModel? data;

  const GenerateQrModelResponse({this.message, this.code, this.data});

  factory GenerateQrModelResponse.fromJson(Map<String, dynamic> json) {
    return GenerateQrModelResponse(
      message: json['message'],
      code: json['code'],
      data:
          json['data'] != null ? GenerateQrModel.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [message, code, data];
}

class GenerateQrModel extends Equatable {
  final String? bankCode;
  final String? bankName;
  final String? bankAccount;
  final String? userBankName;
  final String? amount;
  final String? content;
  final String? qrCode;
  final String? imgId;
  final int? existing;
  final String? transactionId;
  final String? transactionRefId;
  final String? qrLink;
  final dynamic terminalCode;
  final String? subTerminalCode;
  final String? serviceCode;
  final String? orderId;
  final List<dynamic>? additionalData;

  const GenerateQrModel({
    this.bankCode,
    this.bankName,
    this.bankAccount,
    this.userBankName,
    this.amount,
    this.content,
    this.qrCode,
    this.imgId,
    this.existing,
    this.transactionId,
    this.transactionRefId,
    this.qrLink,
    this.terminalCode,
    this.subTerminalCode,
    this.serviceCode,
    this.orderId,
    this.additionalData,
  });

  factory GenerateQrModel.fromJson(Map<String, dynamic> json) {
    return GenerateQrModel(
      bankCode: json['bankCode'],
      bankName: json['bankName'],
      bankAccount: json['bankAccount'],
      userBankName: json['userBankName'],
      amount: json['amount'],
      content: json['content'],
      qrCode: json['qrCode'],
      imgId: json['imgId'],
      existing: json['existing'],
      transactionId: json['transactionId'],
      transactionRefId: json['transactionRefId'],
      qrLink: json['qrLink'],
      terminalCode: json['terminalCode'],
      subTerminalCode: json['subTerminalCode'],
      serviceCode: json['serviceCode'],
      orderId: json['orderId'],
      additionalData: json['additionalData'],
    );
  }

  @override
  List<Object?> get props => [
        bankCode,
        bankName,
        bankAccount,
        userBankName,
        amount,
        content,
        qrCode,
        imgId,
        existing,
        transactionId,
        transactionRefId,
        qrLink,
        terminalCode,
        subTerminalCode,
        serviceCode,
        orderId,
        additionalData,
      ];
}
