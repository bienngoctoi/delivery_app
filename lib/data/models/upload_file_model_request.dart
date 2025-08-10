import 'package:equatable/equatable.dart';

class UploadFileModelRequest extends Equatable {
  final String? message;
  final UploadFileData? data;
  final int? code;

  const UploadFileModelRequest({
    this.message,
    this.data,
    this.code,
  });

  factory UploadFileModelRequest.fromJson(Map<String, dynamic> json) {
    return UploadFileModelRequest(
      message: json['message'],
      data: json['data'] != null ? UploadFileData.fromJson(json['data']) : null,
      code: json['code'],
    );
  }

  @override
  List<Object?> get props => [message, data, code];
}

class UploadFileData extends Equatable {
  final String? fileUrl;

  const UploadFileData({
    this.fileUrl,
  });

  factory UploadFileData.fromJson(Map<String, dynamic> json) {
    return UploadFileData(
      fileUrl: json['file_url'],
    );
  }

  @override
  List<Object?> get props => [fileUrl];
}
