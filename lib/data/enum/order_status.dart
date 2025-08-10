enum OrderStatus {
  unknown,
  created,
  waitingDriver,
  accepted,
  pickedUp,
  delivering,
  delivered,
  cancelled,
  failedDelivery,
  headingToPickup;

  factory OrderStatus.fromJsonValue(String value) {
    return switch (value) {
      'created' => OrderStatus.created,
      'waiting_driver' => OrderStatus.waitingDriver,
      'accepted' => OrderStatus.accepted,
      'picked_up' => OrderStatus.pickedUp,
      'delivering' => OrderStatus.delivering,
      'delivered' => OrderStatus.delivered,
      'cancelled' => OrderStatus.cancelled,
      'failed_delivery' => OrderStatus.failedDelivery,
      'heading_to_pickup' => OrderStatus.headingToPickup,
      _ => unknown,
    };
  }

  String get label => switch (this) {
        OrderStatus.created => 'Mới tạo',
        OrderStatus.waitingDriver => 'Đợi tài xế',
        OrderStatus.accepted => 'Đã nhận',
        OrderStatus.pickedUp => 'Đã lấy hàng',
        OrderStatus.delivering => 'Đang giao',
        OrderStatus.delivered => 'Đã giao',
        OrderStatus.cancelled => 'Đã hủy',
        OrderStatus.failedDelivery => 'Giao thất bại',
        OrderStatus.headingToPickup => 'Đang lấy hàng',
        OrderStatus.unknown => 'Không xác định',
      };
}
