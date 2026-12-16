import 'package:delivery_app/data/enum/batch_status.dart';
import 'package:delivery_app/data/helper/json_number.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';

class DetailBatchModel {
  DetailBatchModel({
    this.id,
    required this.batchId,
    this.userId,
    this.driverId,
    this.totalOrders,
    this.completedOrders,
    this.failedOrders,
    this.totalDistance,
    this.totalTime,
    this.estimatedFee,
    this.actualFee,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.deliveryVehicleTypeCode,
    this.voucherCode,
    this.deliveryVehicle,
    this.pickupLat,
    this.pickupLng,
    this.pickupAddress,
    required this.orders,
  });

  final int? id;
  final String batchId;
  final int? userId;
  final int? driverId;
  final int? totalOrders;
  final int? completedOrders;
  final int? failedOrders;
  final String? totalDistance;
  final dynamic totalTime;
  final String? estimatedFee;
  final String? actualFee;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic deliveryVehicleTypeCode;
  final dynamic voucherCode;
  final dynamic deliveryVehicle;
  final String? pickupLat;
  final String? pickupLng;
  final dynamic pickupAddress;
  final List<DetailOrderModel> orders;

  BatchStatus get batchStatus => BatchStatus.fromJsonValue(status ?? '');

  factory DetailBatchModel.fromJson(Map<String, dynamic> json) {
    return DetailBatchModel(
      id: json["id"],
      batchId: json["batch_id"],
      userId: json["user_id"],
      driverId: json["driver_id"],
      totalOrders: json["total_orders"],
      completedOrders: json["completed_orders"],
      failedOrders: json["failed_orders"],
      totalDistance: numberAsText(json["total_distance"]),
      totalTime: json["total_time"],
      estimatedFee: numberAsText(json["estimated_fee"]),
      actualFee: numberAsText(json["actual_fee"]),
      status: json["status"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      deliveryVehicleTypeCode: json["delivery_vehicle_type_code"],
      voucherCode: json["voucher_code"],
      deliveryVehicle: json["delivery_vehicle"],
      pickupLat: numberAsText(json["pickup_lat"]),
      pickupLng: numberAsText(json["pickup_lng"]),
      pickupAddress: json["pickup_address"],
      orders: json["orders"] == null
          ? []
          : List<DetailOrderModel>.from(
              json["orders"]!.map((x) => DetailOrderModel.fromJson(x))),
    );
  }
}
