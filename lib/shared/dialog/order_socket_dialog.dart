import 'package:audioplayers/audioplayers.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/features/driver_order/driver_order_route.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:get_it/get_it.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

void showNewOrderDialog(BuildContext context, Map<String, dynamic> data) {
  final order = data['order'] ?? {};
  final pickup = (order['orders'] as List).isNotEmpty ? order['orders'][0] : {};
  final distance = data['distanceGoogleMap'] ?? {};
  final AudioPlayer audioPlayer = AudioPlayer();
  final cubit = GetIt.I<UpdateBatchOrderCubit>();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '📦 Đơn hàng mới',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Mã đơn:', order['batch_id']),
            _buildInfoRow('Loại đơn:', order['delivery_vehicle_type_code']),
            _buildInfoRow('Người gửi:', pickup['pickup_name']),
            _buildInfoRow('Điện thoại:', pickup['pickup_phone']),
            const SizedBox(height: 8),
            const Text(
              'Địa chỉ lấy hàng:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              pickup['pickup_address'] ?? 'Không có',
              style: const TextStyle(fontSize: 16),
            ),
            SizedBox(height: 4.h),
            _buildInfoRow('Khoảng cách đến lấy hàng:', distance["distance"]),
            SizedBox(height: 4.h),
            _buildInfoRow(
                "Thời gian lấy hàng ước lượng:", distance["duration"]),
            const SizedBox(height: 8),
            const Text(
              'Địa chỉ giao hàng:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              pickup['dropoff_address'] ?? 'Không có',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Phí chuyến đi:',
              (order['actual_fee']).toString().toCurrencyFormat(),
            ),
            _buildInfoRow('Loại xe:', order['delivery_vehicle']),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton.customOutlined(
                    "Từ chối",
                    buttonSize: const Size(double.infinity, 32),
                    textColor: red500,
                    textStyle: SharedTextTheme.regular14,
                    borderColor: red500,
                    onPressed: () async {
                      await audioPlayer.stop();
                      Navigator.of(context).pop(false);
                    },
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: AppButton.primaryButton(
                    "Nhận hàng",
                    buttonSize: const Size(double.infinity, 32),
                    onPressed: () async {
                      await audioPlayer.stop();
                      final socketService = GetIt.I<SocketService>();

                      final prefs = await SharedPreferences.getInstance();
                      final token = prefs.getString(accessToken) ?? '';

                      if (order['batch_id'] != null && token.isNotEmpty) {
                        /// Lắng nghe sự kiện orderAccepted
                        socketService.onOrderAccepted = (response) {
                          final success = response['success'] ?? false;
                          if (success == true) {
                            Navigator.of(context).pop(true);
                            context.goNamed(DriverOrderRoute.routeName);
                          } else {
                            Navigator.of(context).pop();
                            _showErrorDialog(context,
                                response['message'] ?? 'Nhận đơn thất bại');
                          }
                        };

                        /// Gửi yêu cầu nhận đơn
                        socketService.acceptOrder(
                          batchId: order['batch_id'].toString(),
                          token: token,
                        );
                        await cubit
                            .acceptBatchOrder(order['batch_id'].toString());
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

void _showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Lỗi"),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Đóng"),
        )
      ],
    ),
  );
}

Widget _buildInfoRow(String label, dynamic value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value?.toString() ?? '',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}
