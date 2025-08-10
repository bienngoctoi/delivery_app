enum BatchStatus {
  unknown,
  created,
  waitingDriver,// Đợi tài xế
  delivering, // Đang giao
  completed, // Hoàn thành
  cancelled, // Hủy
  headingToPickup,  // Đang lấy hàng
  accepted, // Đã nhận
  pickedUp; // Đã lấy hàng

  bool get canCancelByDriver => switch (this) {
        BatchStatus.accepted ||
        BatchStatus.delivering ||
        BatchStatus.headingToPickup ||
        BatchStatus.pickedUp =>
          true,
        _ => false,
      };

  factory BatchStatus.fromJsonValue(String value) {
    return switch (value) {
      'created' => BatchStatus.created,
      'waiting_driver' => BatchStatus.waitingDriver,
      'delivering' => BatchStatus.delivering,
      'completed' => BatchStatus.completed,
      'cancelled' => BatchStatus.cancelled,
      'heading_to_pickup' => BatchStatus.headingToPickup,
      'picked_up' => BatchStatus.pickedUp,
      'accepted' => BatchStatus.accepted,
      _ => unknown,
    };
  }

  String get label => switch (this) {
        BatchStatus.created => 'Đã tạo',
        BatchStatus.waitingDriver => 'Đợi tài xế',
        BatchStatus.delivering => 'Đang giao',
        BatchStatus.completed => 'Hoàn thành',
        BatchStatus.cancelled => 'Đã hủy',
        BatchStatus.headingToPickup => 'Đang lấy hàng',
        BatchStatus.accepted => 'Đã nhận đơn',
        BatchStatus.pickedUp => 'Đã lấy hàng',
        BatchStatus.unknown => 'Không xác định',
      };
}
