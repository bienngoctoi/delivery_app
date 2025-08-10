import 'package:equatable/equatable.dart';

class DriverServiceModelResponse extends Equatable {
  final int? code;
  final String? message;
  final List<DriverServiceModel>? data;

  const DriverServiceModelResponse({
    this.code,
    this.message,
    this.data,
  });

  factory DriverServiceModelResponse.fromJson(Map<String, dynamic> json) {
    return DriverServiceModelResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? List<DriverServiceModel>.from(
              json['data'].map(
                (e) => DriverServiceModel.fromJson(e),
              ),
            )
          : null,
    );
  }

  @override
  List<Object?> get props => [code, message, data];
}

class DriverServiceModel extends Equatable {
  final int? serviceId;
  final int? enabled;
  final String? serviceCode;
  final String? serviceName;

  const DriverServiceModel({
    this.serviceId,
    this.enabled,
    this.serviceCode,
    this.serviceName,
  });

  factory DriverServiceModel.fromJson(Map<String, dynamic> json) {
    return DriverServiceModel(
      serviceId: json['service_id'],
      enabled: json['enabled'],
      serviceCode: json['service_code'],
      serviceName: json['service_name'],
    );
  }

  @override
  List<Object?> get props => [serviceId, enabled, serviceCode, serviceName];
}