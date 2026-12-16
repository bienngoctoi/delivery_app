// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:delivery_app/data/enum/order_status.dart';
import 'package:delivery_app/data/helper/json_number.dart';
import 'package:delivery_app/data/models/user_order_model.dart';
import 'package:equatable/equatable.dart';

class DetailOrderModel extends Equatable {
  final int id;
  final int? userId;
  final int? driverId;
  final String? pickupName;
  final String? pickupPhone;
  final String? pickupAddress;
  final String? pickupLat;
  final String? pickupLng;
  final String? dropoffName;
  final String? dropoffPhone;
  final String? dropoffAddress;
  final String? dropoffLat;
  final String? dropoffLng;
  final String? itemType;
  final String? itemDescription;
  final String? status;
  final dynamic distanceKm;
  final int? estimatedFee;
  final int? actualFee;
  final String? acceptedAt;
  final String? pickupTime;
  final String? deliveredTime;
  final String? cancelReason;
  final String? note;
  final String? createdAt;
  final String? updatedAt;
  final String? orderCode;
  final String? durationMinutes;
  final dynamic deliveryVehicleTypeCode;
  final String? batchId;
  final String? weightRange;
  final dynamic length;
  final dynamic width;
  final dynamic height;
  final dynamic weight;
  final UserOrderModel? userOrderModel;
  final OrderStatus orderStatus;

  DetailOrderModel({
    required this.id,
    required this.userId,
    this.driverId,
    this.pickupName,
    this.pickupPhone,
    this.pickupAddress,
    this.pickupLat,
    this.pickupLng,
    this.dropoffName,
    this.dropoffPhone,
    this.dropoffAddress,
    this.dropoffLat,
    this.dropoffLng,
    this.itemType,
    this.itemDescription,
    this.status,
    this.distanceKm,
    this.estimatedFee,
    this.actualFee,
    this.acceptedAt,
    this.pickupTime,
    this.deliveredTime,
    this.cancelReason,
    this.note,
    this.createdAt,
    this.updatedAt,
    this.orderCode,
    this.durationMinutes,
    this.deliveryVehicleTypeCode,
    this.batchId,
    this.weightRange,
    this.length,
    this.width,
    this.height,
    this.weight,
    this.userOrderModel,
    OrderStatus? orderStatus,
  }) : orderStatus = orderStatus ?? OrderStatus.fromJsonValue(status ?? '');

  factory DetailOrderModel.fromJson(Map<String, dynamic> json) {
    return DetailOrderModel(
        id: json['id'],
        userId: json['user_id'],
        driverId: json['driver_id'],
        pickupName: json['pickup_name'],
        pickupPhone: json['pickup_phone'],
        pickupAddress: json['pickup_address'],
        pickupLat: numberAsText(json['pickup_lat']),
        pickupLng: numberAsText(json['pickup_lng']),
        dropoffName: json['dropoff_name'],
        dropoffPhone: json['dropoff_phone'],
        dropoffAddress: json['dropoff_address'],
        dropoffLat: numberAsText(json['dropoff_lat']),
        dropoffLng: numberAsText(json['dropoff_lng']),
        itemType: json['item_type'],
        itemDescription: json['item_description'],
        status: json['status'],
        distanceKm: json['distance_km'],
        estimatedFee: json['estimated_fee'],
        actualFee: json['actual_fee'],
        acceptedAt: json['accepted_at'],
        pickupTime: json['pickup_time'],
        deliveredTime: json['delivered_time'],
        cancelReason: json['cancel_reason'],
        note: json['note'],
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
        orderCode: json['order_code'],
        durationMinutes: numberAsText(json['duration_minutes']),
        deliveryVehicleTypeCode: json['delivery_vehicle_type_code'],
        batchId: json['batch_id'],
        weightRange: json['weight_range'],
        length: json['length'],
        width: json['width'],
        height: json['height'],
        weight: json['weight'],
        userOrderModel: json['user'] != null
            ? UserOrderModel.fromJson(json['user'])
            : null);
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        driverId,
        pickupName,
        pickupPhone,
        pickupAddress,
        pickupLat,
        pickupLng,
        dropoffName,
        dropoffPhone,
        dropoffAddress,
        dropoffLat,
        dropoffLng,
        itemType,
        itemDescription,
        status,
        orderStatus,
        distanceKm,
        estimatedFee,
        actualFee,
        acceptedAt,
        pickupTime,
        deliveredTime,
        cancelReason,
        note,
        createdAt,
        updatedAt,
        orderCode,
        durationMinutes,
        deliveryVehicleTypeCode,
        batchId,
        weightRange,
        length,
        width,
        height,
        weight,
        userOrderModel
      ];

  DetailOrderModel copyWith({
    int? userId,
    int? driverId,
    String? pickupName,
    String? pickupPhone,
    String? pickupAddress,
    String? pickupLat,
    String? pickupLng,
    String? dropoffName,
    String? dropoffPhone,
    String? dropoffAddress,
    String? dropoffLat,
    String? dropoffLng,
    String? itemType,
    String? itemDescription,
    String? status,
    dynamic distanceKm,
    int? estimatedFee,
    int? actualFee,
    String? acceptedAt,
    String? pickupTime,
    String? deliveredTime,
    String? cancelReason,
    String? note,
    String? createdAt,
    String? updatedAt,
    String? orderCode,
    String? durationMinutes,
    dynamic deliveryVehicleTypeCode,
    String? batchId,
    String? weightRange,
    dynamic length,
    dynamic width,
    dynamic height,
    dynamic weight,
    UserOrderModel? userOrderModel,
    OrderStatus? orderStatus,
  }) {
    return DetailOrderModel(
      id: id,
      userId: userId ?? this.userId,
      driverId: driverId ?? this.driverId,
      pickupName: pickupName ?? this.pickupName,
      pickupPhone: pickupPhone ?? this.pickupPhone,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropoffName: dropoffName ?? this.dropoffName,
      dropoffPhone: dropoffPhone ?? this.dropoffPhone,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      itemType: itemType ?? this.itemType,
      itemDescription: itemDescription ?? this.itemDescription,
      status: status ?? this.status,
      distanceKm: distanceKm ?? this.distanceKm,
      estimatedFee: estimatedFee ?? this.estimatedFee,
      actualFee: actualFee ?? this.actualFee,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      pickupTime: pickupTime ?? this.pickupTime,
      deliveredTime: deliveredTime ?? this.deliveredTime,
      cancelReason: cancelReason ?? this.cancelReason,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      orderCode: orderCode ?? this.orderCode,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      deliveryVehicleTypeCode:
          deliveryVehicleTypeCode ?? this.deliveryVehicleTypeCode,
      batchId: batchId ?? this.batchId,
      weightRange: weightRange ?? this.weightRange,
      length: length ?? this.length,
      width: width ?? this.width,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      userOrderModel: userOrderModel ?? this.userOrderModel,
      orderStatus: orderStatus ?? (status == null ? this.orderStatus : null),
    );
  }
}
