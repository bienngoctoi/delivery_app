import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/features/driver_order/driver_order_route.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

Future<bool?> showNewOrderDialog(
  BuildContext context,
  Map<String, dynamic> data, {
  void Function(BuildContext dialogContext)? onDialogCreated,
}) async {
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      onDialogCreated?.call(dialogContext);
      return _NewOrderDialog(
        data: data,
        cubit: GetIt.I<UpdateBatchOrderCubit>(),
      );
    },
  );
  if (accepted == true && context.mounted) {
    context.goNamed(DriverOrderRoute.routeName);
  }
  return accepted;
}

class _NewOrderDialog extends StatefulWidget {
  const _NewOrderDialog({required this.data, required this.cubit});

  final Map<String, dynamic> data;
  final UpdateBatchOrderCubit cubit;

  @override
  State<_NewOrderDialog> createState() => _NewOrderDialogState();
}

class _NewOrderDialogState extends State<_NewOrderDialog> {
  bool _isSubmitting = false;
  String? _error;

  Map<String, dynamic> get _order {
    final order = _asMap(widget.data['order']);
    return order.isEmpty ? widget.data : order;
  }

  String get _batchId {
    final value = _order['batch_id'] ?? widget.data['batch_id'];
    return value is String || value is num ? value.toString().trim() : '';
  }

  Future<void> _acceptOrder() async {
    if (_isSubmitting || _batchId.isEmpty) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    var accepted = false;
    try {
      final result = await widget.cubit.acceptBatchOrder(
        _batchId,
        showGlobalFeedback: false,
      );
      if (!mounted) return;
      if (result.isSuccess) {
        accepted = true;
        Navigator.of(context).pop(true);
      } else {
        _error = result.error?.toString() ?? 'Nhận đơn thất bại';
      }
    } catch (error) {
      if (!mounted) return;
      _error = error.toString();
    } finally {
      if (mounted && !accepted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final orders = order['orders'];
    final pickup = orders is List && orders.isNotEmpty
        ? _asMap(orders.first)
        : <String, dynamic>{};
    final distance = _asMap(widget.data['distanceGoogleMap']);

    return PopScope(
      canPop: !_isSubmitting,
      child: AlertDialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          '📦 Đơn hàng mới',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Mã đơn:', _batchId),
              _buildInfoRow('Loại đơn:', order['delivery_vehicle_type_code']),
              _buildInfoRow('Người gửi:', pickup['pickup_name']),
              _buildInfoRow('Điện thoại:', pickup['pickup_phone']),
              const SizedBox(height: 8),
              const Text(
                'Địa chỉ lấy hàng:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                pickup['pickup_address']?.toString() ?? 'Không có',
                style: const TextStyle(fontSize: 16),
              ),
              SizedBox(height: 4.h),
              _buildInfoRow('Khoảng cách đến lấy hàng:', distance['distance']),
              SizedBox(height: 4.h),
              _buildInfoRow(
                  'Thời gian lấy hàng ước lượng:', distance['duration']),
              const SizedBox(height: 8),
              const Text(
                'Địa chỉ giao hàng:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                pickup['dropoff_address']?.toString() ?? 'Không có',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              _buildInfoRow('Phí chuyến đi:',
                  Formatter.formatCurrency(order['actual_fee'])),
              _buildInfoRow('Loại xe:', order['delivery_vehicle']),
              if (_error != null || _batchId.isEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  _error ?? 'Không tìm thấy mã đơn hàng.',
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppButton.customOutlined(
                      'Từ chối',
                      buttonSize: const Size(double.infinity, 32),
                      textColor: red500,
                      textStyle: SharedTextTheme.regular14,
                      borderColor: red500,
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: AppButton.primaryButton(
                      'Nhận hàng',
                      buttonSize: const Size(double.infinity, 32),
                      onPressed: _isSubmitting || _batchId.isEmpty
                          ? null
                          : _acceptOrder,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is! Map) return {};
  return {
    for (final entry in value.entries)
      if (entry.key is String) entry.key as String: entry.value,
  };
}

Widget _buildInfoRow(String label, dynamic value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 3,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 2,
          child: Text(
            value?.toString() ?? '',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}
