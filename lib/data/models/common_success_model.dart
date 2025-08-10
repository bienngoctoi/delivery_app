import 'package:delivery_app/data/models/base_response_data.dart';
import 'package:equatable/equatable.dart';

class CommonSuccessModel extends BaseResponseData with EquatableMixin {
  CommonSuccessModel({super.message, super.code}) : super(data: null);

  factory CommonSuccessModel.fromJson(Map<String, dynamic> json) {
    return CommonSuccessModel(
      message: json['message'],
      code: json['code'],
    );
  }

  @override
  List<Object?> get props => [
        message,
        code,
      ];
}
