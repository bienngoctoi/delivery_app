import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/enum/batch_status.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_cubit.dart';
import 'package:delivery_app/features/detail_order/detail_order_route.dart';
import 'package:delivery_app/features/driver_order/widget/batch_status_button.dart';
import 'package:delivery_app/features/driver_order/widget/order_status_button.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailBatchScreen extends StatefulWidget {
  const DetailBatchScreen({
    super.key,
    required this.batchHdr,
  });
  final DetailBatchModel batchHdr;

  @override
  State<DetailBatchScreen> createState() => _DetailBatchScreenState();
}

class _DetailBatchScreenState extends State<DetailBatchScreen> {
  final DetailBatchCubit cubit = GetIt.instance.get<DetailBatchCubit>();
  final scrollController = ScrollController();
  late DetailBatchModel detailBatch;

  @override
  void initState() {
    super.initState();
    _getDetailBatch();
    detailBatch = widget.batchHdr;
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _getDetailBatch() {
    cubit.resetState();
    cubit.getDetailBatch(
      batchId: widget.batchHdr.batchId,
      fallBackData: widget.batchHdr,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UpdateBatchOrderCubit, UpdateBatchOrderState>(
      listener: (context, state) {
        if ((state is UpdateOrderState || state is UpdateBatchState) &&
            state.isSuccess) {
          _getDetailBatch();
        }
      },
      child: BlocBuilder<DetailBatchCubit, DetailBatchState>(
          bloc: cubit,
          builder: (context, state) {
            detailBatch = state.detailBatch?.data ?? detailBatch;
            return TopLayout.loading(
              showLoading: state.isLoading,
              child: Scaffold(
                backgroundColor: violet100,
                appBar: const PrimaryAppBar(title: "Chi tiết tuyến"),
                body: Column(
                  children: [
                    introWidget(detailBatch),
                    SizedBox(height: 16.h),
                    Expanded(
                      child: ListView.builder(
                          controller: scrollController,
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: detailBatch.orders.length,
                          itemBuilder: (context, index) {
                            var order = detailBatch.orders[index];
                            return OrderItem(
                              orderItem: order,
                              index: index,
                              onTap: (order) {
                                context.pushNamed(
                                  DetailOrderRoute.routeName,
                                  extra: order,
                                );
                                // switch (order.orderStatus) {
                                //   case OrderStatus.delivering:
                                //   case OrderStatus.headingToPickup:
                                //     return context.pushNamed(
                                //       OrderMapNavigationRoute.routeName,
                                //       extra: order,
                                //     );
                                //   default:
                                //     context.pushNamed(
                                //       DetailOrderRoute.routeName,
                                //       extra: order,
                                //     );
                                // }
                              },
                              bottom: OrderStatusButton(
                                order: order,
                              ),
                            );
                          }),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      color: Colors.white,
                      child: BatchStatusButton(batch: detailBatch),
                    ),
                  ],
                ),
              ),
            );
          }),
    );
  }

  Widget introWidget(DetailBatchModel batch) {
    return Container(
        padding: EdgeInsets.all(8.sp),
        color: violet800,
        child: Container(
          padding: EdgeInsets.all(4.sp),
          decoration: BoxDecoration(
            color: colorWhite,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(children: [
                Text("Mã tuyến: ",
                    style: SharedTextTheme.bold12.copyWith(color: grey700)),
                SizedBox(width: 2.w),
                Expanded(
                    child: Text(
                  batch.batchId,
                  style: SharedTextTheme.bold12.copyWith(color: black),
                  textAlign: TextAlign.right,
                )),
              ]),
              Row(children: [
                Text("Khoảng cách: ",
                    style: SharedTextTheme.bold12.copyWith(color: grey700)),
                SizedBox(width: 2.w),
                Expanded(
                    child: Text(
                  (batch.totalDistance ?? "").toDistanceInMetterFormat(),
                  style: SharedTextTheme.bold12.copyWith(color: black),
                  textAlign: TextAlign.right,
                )),
              ]),
              Row(children: [
                Text("Giá của tuyến: ",
                    style: SharedTextTheme.bold12.copyWith(color: grey700)),
                SizedBox(width: 2.w),
                Expanded(
                    child: Text(
                  (batch.actualFee ?? "0.0").toCurrencyFormat(),
                  style: SharedTextTheme.bold12.copyWith(color: black),
                  textAlign: TextAlign.right,
                )),
              ]),
              Row(children: [
                Text("Trạng thái: ",
                    style: SharedTextTheme.bold12.copyWith(color: grey700)),
                SizedBox(width: 2.w),
                Expanded(
                    child: Text(
                  batch.batchStatus.label +
                      (batch.batchStatus == BatchStatus.unknown
                          ? '|${batch.status}'
                          : ''),
                  style: SharedTextTheme.bold12.copyWith(color: black),
                  textAlign: TextAlign.right,
                )),
              ]),
            ],
          ),
        ));
  }
}

class OrderItem extends StatelessWidget {
  const OrderItem({
    super.key,
    required this.orderItem,
    required this.onTap,
    required this.index,
    required this.bottom,
  });
  final DetailOrderModel orderItem;
  final Function(DetailOrderModel) onTap;
  final int index;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(orderItem),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(8.sp),
        decoration: BoxDecoration(
            color: colorWhite,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: yellow400),
                  child: Text("${index + 1}"),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(orderItem.orderCode ?? "-",
                      style: SharedTextTheme.bold14.copyWith(color: black)),
                ),
                SizedBox(width: 5.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                      color: yellow400, borderRadius: BorderRadius.circular(8)),
                  child: Text(orderItem.orderStatus.label,
                      style: SharedTextTheme.medium12.copyWith(color: white1)),
                )
              ],
            ),
            const Divider(color: grey500, thickness: 0.5),
            SizedBox(height: 5.h),
            Text("Điểm nhận/đón: ", style: SharedTextTheme.medium14),
            Text(orderItem.pickupAddress ?? "-", style: SharedTextTheme.bold14),
            SizedBox(height: 5.h),
            Text("Điểm giao/trả: ", style: SharedTextTheme.medium14),
            Text(orderItem.dropoffAddress ?? "-",
                style: SharedTextTheme.bold14),
            SizedBox(height: 5.h),
            Text("Loại hàng: ", style: SharedTextTheme.medium14),
            Text(orderItem.itemDescription ?? "-",
                style: SharedTextTheme.bold14),
            if (orderItem.note != null && orderItem.note!.isNotEmpty) ...[
              SizedBox(height: 5.h),
              Text("Ghi chú: ", style: SharedTextTheme.medium14),
              Text(orderItem.note ?? "-", style: SharedTextTheme.bold14),
            ],
            Divider(
                color: grey300, thickness: 0.5, indent: 10.w, endIndent: 10.w),
            contentWidget(
                title: "Giá COD",
                value: orderItem.actualFee?.toCurrencyFormat()),
            bottom,
          ],
        ),
      ),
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

Future openGoogleMapsDirections(
  double startLat,
  double startLng,
  double endLat,
  double endLng,
) async {
  final url =
      'https://www.google.com/maps/dir/?api=1&origin=$startLat,$startLng&destination=$endLat,$endLng&travelmode=driving';
  if (await canLaunchUrl(Uri.parse(url))) {
    return launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not launch $url';
  }
}
