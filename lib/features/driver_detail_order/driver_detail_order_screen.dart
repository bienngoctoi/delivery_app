import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/driver_detail_order/driver_detail_order_cubit.dart';
import 'package:delivery_app/features/driver_detail_order/widgets/info_order_widget.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/order_route_preview.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';

class DriverDetailOrderScreen extends StatefulWidget {
  const DriverDetailOrderScreen({super.key, required this.orderHdr});
  final DetailOrderModel orderHdr;
  @override
  State<DriverDetailOrderScreen> createState() =>
      _DriverDetailOrderScreenState();
}

class _DriverDetailOrderScreenState extends State<DriverDetailOrderScreen> {
  final cubit = GetIt.instance.get<DriverDetailOrderCubit>();

  @override
  void initState() {
    super.initState();
    cubit.resetState();
    final batchId = widget.orderHdr.batchId;
    if (batchId != null && batchId.isNotEmpty) {
      cubit.getDetailBatch(batchId: batchId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverDetailOrderCubit, DriverDetailOrderState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.code == 401) {
            showSessionExpiredDialog(context);
          }
        },
        builder: (context, state) {
          var detailData = state.detailOrder?.data;
          return TopLayout.loading(
            showLoading: state.isLoading,
            child: Scaffold(
              backgroundColor: violet100,
              appBar: const PrimaryAppBar(
                title: "Chi tiết đơn hàng",
              ),
              body: CustomScrollView(
                physics: const NeverScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: OrderRoutePreview(order: widget.orderHdr, trackDriver: true),
                  ),
                  SliverFillRemaining(
                    child: InfoOrderWidget(detailOrder: detailData ?? widget.orderHdr),
                  ),
                ],
              ),
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: footer(detailData: detailData),
              ),
            ),
          );
        });
  }

  Widget footer({required DetailOrderModel? detailData}) {
    switch (detailData?.status) {
      case 'accepted':
        return Row(
          children: [
            Expanded(
              child: AppButton.primaryButton(
                "Nhận hàng",
                onPressed: () async {
                  // cubit.pickUp(orderId: detailData?.id ?? 0);
                },
                buttonSize: const Size(double.infinity, 48),
                borderRadius: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton.primaryButton(
                "Hủy đơn hàng",
                onPressed: () {},
                buttonSize: const Size(double.infinity, 48),
                borderRadius: 16,
                backgroundColor: red500,
              ),
            ),
          ],
        );
      case 'picked_up':
        return AppButton.primaryButton(
          "Bắt đầu chuyến đi",
          onPressed: () async {
            // cubit.startDelivery(orderId: detailData?.id ?? 0);
          },
          buttonSize: const Size(double.infinity, 48),
          borderRadius: 16,
          backgroundColor: blue500,
        );
      case 'delivering':
        return Row(
          children: [
            Expanded(
              child: AppButton.primaryButton(
                "Hoàn thành ",
                onPressed: () {},
                buttonSize: const Size(double.infinity, 48),
                borderRadius: 16,
                backgroundColor: green500,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: AppButton.primaryButton(
                "Thất bại",
                onPressed: () {},
                buttonSize: const Size(double.infinity, 48),
                borderRadius: 16,
                backgroundColor: red500,
              ),
            ),
          ],
        );
      default:
        return const SizedBox(); // Không hiển thị gì
    }
  }
}
