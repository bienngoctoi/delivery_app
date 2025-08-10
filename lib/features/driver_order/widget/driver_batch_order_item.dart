import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/enum/batch_status.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/driver_order/widget/batch_status_button.dart';
import 'package:delivery_app/shared/consts/colors.dart';

class DriverBatchOrderItem extends StatelessWidget {
  const DriverBatchOrderItem({
    super.key,
    required this.index,
    required this.order,
    required this.onTap,
  });
  final int index;
  final DetailBatchModel order;
  final Function(DetailBatchModel) onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => onTap(order),
      child: Container(
          margin: EdgeInsets.only(top: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: yellow400),
                    child: Text("${index + 1}"),
                  ),
                  SizedBox(width: 10.w),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
                    decoration: BoxDecoration(
                        color: yellow400,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(
                        order.batchStatus.label +
                            (order.batchStatus == BatchStatus.unknown
                                ? '|${order.status}'
                                : ''),
                        style:
                            SharedTextTheme.medium14.copyWith(color: white1)),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              Text("📦 ${order.batchId}",
                  style: SharedTextTheme.bold14.copyWith(color: black)),
              SizedBox(width: 5.w),
              const Divider(color: grey500, thickness: 0.5),
              SizedBox(height: 5.h),
              contentWidget(
                  title: "Loại dịch vụ:", value: order.deliveryVehicleTypeCode),
              const Divider(color: grey300, thickness: 0.5),
              contentWidget(
                  title: "Số lượng đơn:", value: "${order.totalOrders ?? 0}"),
              SizedBox(height: 5.h),
              contentWidget(
                  title: "Quảng đường:",
                  value: order.totalDistance?.toDistanceInMetterFormat()),
              SizedBox(height: 5.h),
              if (order.orders.isNotEmpty) ...[
                Text("Điểm nhận/đón:", style: SharedTextTheme.medium14),
                Text(order.orders.first.pickupAddress ?? "-",
                    style: SharedTextTheme.bold14),
                SizedBox(height: 5.h),
              ],
              if (order.orders.isNotEmpty) ...[
                Text("Điểm giao/trả:", style: SharedTextTheme.medium14),
                Text(order.orders.first.dropoffAddress ?? "-",
                    style: SharedTextTheme.bold14),
              ],
              const Divider(color: grey300, thickness: 0.5),
              SizedBox(height: 5.h),
              // contentWidget(
              //     title: "Giá tiền:",
              //     value: order.estimatedFee?.toCurrencyFormat()),
              contentWidget(
                  title: "Tổng tiền:",
                  value: order.actualFee?.toCurrencyFormat()),
              const Divider(color: grey500, thickness: 0.5),
              BatchStatusButton(batch: order),
            ],
          )),
    );
  }

  Widget contentWidget({required String title, required dynamic value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: SharedTextTheme.medium14),
        SizedBox(width: 5.w),
        Expanded(
            child: Text(value,
                style: SharedTextTheme.bold14, textAlign: TextAlign.right)),
      ],
    );
  }
}
