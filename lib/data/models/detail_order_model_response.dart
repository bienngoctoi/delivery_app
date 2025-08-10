import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:equatable/equatable.dart';

class DetailOrderModelResponse extends Equatable {
  final String message;
  final int code;
  final DetailOrderModel? data;
  const DetailOrderModelResponse({
    required this.message,
    required this.code,
    this.data,
  });

  factory DetailOrderModelResponse.fromJson(Map<String, dynamic> json) {
    return DetailOrderModelResponse(
        message: json['message'],
        code: json['code'],
        data: json['data'] != null
            ? DetailOrderModel.fromJson(json['data'])
            : null);
  }

  @override
  List<Object?> get props => [message, code, data];
}

// class DetailOrderModel extends Equatable {
//   final int? id;
//   final int? userId;
//   final int? driverId;
//   final String? pickupName;
//   final String? pickupPhone;
//   final String? pickupAddress;
//   final String? pickupLat;
//   final String? pickupLng;
//   final String? dropoffName;
//   final String? dropoffPhone;
//   final String? dropoffAddress;
//   final String? dropoffLat;
//   final String? dropoffLng;
//   final String? itemType;
//   final String? itemDescription;
//   final String? status;
//   final dynamic distanceKm;
//   final int? estimatedFee;
//   final int? actualFee;
//   final String? acceptedAt;
//   final String? pickupTime;
//   final String? deliveredTime;
//   final String? cancelReason;
//   final String? note;
//   final String? createdAt;
//   final String? updatedAt;
//   final String? orderCode;
//   final String? durationMinutes;
//   final dynamic deliveryVehicleTypeCode;
//   final String? batchId;
//   final String? weightRange;
//   final dynamic length;
//   final dynamic width;
//   final dynamic height;
//   final dynamic weight;
//   final UserOrderModel? userOrderModel;

//   const DetailOrderModel(
//       { this.id,
//        this.userId,
//       this.driverId,
//       this.pickupName,
//       this.pickupPhone,
//       this.pickupAddress,
//       this.pickupLat,
//       this.pickupLng,
//       this.dropoffName,
//       this.dropoffPhone,
//       this.dropoffAddress,
//       this.dropoffLat,
//       this.dropoffLng,
//       this.itemType,
//       this.itemDescription,
//       this.status,
//       this.distanceKm,
//       this.estimatedFee,
//       this.actualFee,
//       this.acceptedAt,
//       this.pickupTime,
//       this.deliveredTime,
//       this.cancelReason,
//       this.note,
//       this.createdAt,
//       this.updatedAt,
//       this.orderCode,
//       this.durationMinutes,
//       this.deliveryVehicleTypeCode,
//       this.batchId,
//       this.weightRange,
//       this.length,
//       this.width,
//       this.height,
//       this.weight,
//       this.userOrderModel});

//   factory DetailOrderModel.fromJson(Map<String, dynamic> json) {
//     return DetailOrderModel(
//         id: json['id'],
//         userId: json['user_id'],
//         driverId: json['driver_id'],
//         pickupName: json['pickup_name'],
//         pickupPhone: json['pickup_phone'],
//         pickupAddress: json['pickup_address'],
//         pickupLat: json['pickup_lat'],
//         pickupLng: json['pickup_lng'],
//         dropoffName: json['dropoff_name'],
//         dropoffPhone: json['dropoff_phone'],
//         dropoffAddress: json['dropoff_address'],
//         dropoffLat: json['dropoff_lat'],
//         dropoffLng: json['dropoff_lng'],
//         itemType: json['item_type'],
//         itemDescription: json['item_description'],
//         status: json['status'],
//         distanceKm: json['distance_km'],
//         estimatedFee: json['estimated_fee'],
//         actualFee: json['actual_fee'],
//         acceptedAt: json['accepted_at'],
//         pickupTime: json['pickup_time'],
//         deliveredTime: json['delivered_time'],
//         cancelReason: json['cancel_reason'],
//         note: json['note'],
//         createdAt: json['created_at'],
//         updatedAt: json['updated_at'],
//         orderCode: json['order_code'],
//         durationMinutes: json['duration_minutes'],
//         deliveryVehicleTypeCode: json['delivery_vehicle_type_code'],
//         batchId: json['batch_id'],
//         weightRange: json['weight_range'],
//         length: json['length'],
//         width: json['width'],
//         height: json['height'],
//         weight: json['weight'],
//         userOrderModel: json['user'] != null
//             ? UserOrderModel.fromJson(json['user'])
//             : null);
//   }

//   @override
//   List<Object?> get props => [
//         id,
//         userId,
//         driverId,
//         pickupName,
//         pickupPhone,
//         pickupAddress,
//         pickupLat,
//         pickupLng,
//         dropoffName,
//         dropoffPhone,
//         dropoffAddress,
//         dropoffLat,
//         dropoffLng,
//         itemType,
//         itemDescription,
//         status,
//         distanceKm,
//         estimatedFee,
//         actualFee,
//         acceptedAt,
//         pickupTime,
//         deliveredTime,
//         cancelReason,
//         note,
//         createdAt,
//         updatedAt,
//         orderCode,
//         durationMinutes,
//         deliveryVehicleTypeCode,
//         batchId,
//         weightRange,
//         length,
//         width,
//         height,
//         weight,
//         userOrderModel
//       ];
// }
