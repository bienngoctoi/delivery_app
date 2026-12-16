import 'dart:developer';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/widgets/order_route_preview.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailOrderScreen extends StatelessWidget {
  const DetailOrderScreen({super.key, required this.orderHdr});
  final DetailOrderModel orderHdr;

  Future<void> callPhoneNumber(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      log('⚠️ Không thể mở trình gọi điện');
    }
  }

  @override
  Widget build(BuildContext context) {
    return TopLayout.loading(
      child: Scaffold(
        backgroundColor: violet100,
        appBar: const PrimaryAppBar(title: "Chi tiết đơn hàng"),
        body: CustomScrollView(
          physics: const NeverScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: OrderRoutePreview(order: orderHdr)),
            SliverFillRemaining(child: infoOrder())
          ],
        ),
      ),
    );
  }

  Widget infoOrder() {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(8))),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text("Mã đơn hàng: ", style: SharedTextTheme.medium16),
                Expanded(
                  child: Text(
                    orderHdr.orderCode ?? "",
                    style: SharedTextTheme.bold16.copyWith(color: black),
                  ),
                ),
              ],
            ),
            Container(
              margin: EdgeInsets.only(top: 5.h, bottom: 5.h),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: colorWhite,
                  border: Border.all(color: grey300, width: 1),
                  borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                    decoration: BoxDecoration(
                        color: blue800, borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.map_pin_ellipse,
                          color: colorWhite,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          "Điểm nhận/đón",
                          style: SharedTextTheme.bold14.copyWith(color: white1),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.person_fill,
                        color: yellow500,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        orderHdr.pickupName ?? "",
                        style:
                            SharedTextTheme.semibold14.copyWith(color: black),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.phone_fill,
                        color: yellow500,
                      ),
                      SizedBox(width: 5.w),
                      GestureDetector(
                        onTap: () =>
                            callPhoneNumber(orderHdr.pickupPhone ?? ""),
                        child: Text(
                          orderHdr.pickupPhone ?? "",
                          style:
                              SharedTextTheme.semibold14.copyWith(color: black),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    orderHdr.pickupAddress ?? "",
                    style: SharedTextTheme.semibold14.copyWith(color: black),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 5.h, bottom: 5.h),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: colorWhite,
                  border: Border.all(color: grey300, width: 1),
                  borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                    decoration: BoxDecoration(
                        color: Colors.orange.shade800,
                        borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.cube_box_fill,
                          color: colorWhite,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          "Điểm giao/trả",
                          style: SharedTextTheme.bold14.copyWith(color: white1),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.person_fill,
                        color: green400,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        orderHdr.dropoffName ?? "",
                        style:
                            SharedTextTheme.semibold14.copyWith(color: black),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.phone_fill,
                        color: green400,
                      ),
                      SizedBox(width: 5.w),
                      GestureDetector(
                        onTap: () =>
                            callPhoneNumber(orderHdr.dropoffPhone ?? ""),
                        child: Text(
                          orderHdr.dropoffPhone ?? "",
                          style:
                              SharedTextTheme.semibold14.copyWith(color: black),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    orderHdr.dropoffAddress ?? "",
                    style: SharedTextTheme.semibold14.copyWith(color: black),
                  )
                ],
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 5.h, bottom: 5.h),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: colorWhite,
                  border: Border.all(color: grey300, width: 1),
                  borderRadius: BorderRadius.circular(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                    decoration: BoxDecoration(
                        color: green400,
                        borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      "Thông tin vận chuyển",
                      style: SharedTextTheme.bold14.copyWith(color: white1),
                    ),
                  ),
                  contentWidget(
                      title: "Loại đơn",
                      value: orderHdr.itemType ?? "-"),
                  contentWidget(
                      title: "Ghi chú",
                      value: orderHdr.itemDescription ?? "-"),
                  contentWidget(
                      title: "Khối lượng hàng",
                      value: "${orderHdr.weight ?? "-"} Kg"),
                  contentWidget(
                      title: "Chiều rộng hàng",
                      value: "${orderHdr.width ?? "-"} cm"),
                  contentWidget(
                      title: "Chiều cao hàng",
                      value: "${orderHdr.height ?? "-"} cm"),
                  const Divider(color: Colors.grey, thickness: 1),
                  contentWidget(
                      title: "Giá tiền",
                      value: orderHdr.estimatedFee?.toCurrencyFormat()),
                  contentWidget(
                      title: "Tổng tiền",
                      value: orderHdr.actualFee?.toCurrencyFormat()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget contentWidget({required String title, required String? value}) {
    return Row(
      children: [
        Text(title, style: SharedTextTheme.medium14),
        Expanded(
            child: Text(value ?? '-',
                style: SharedTextTheme.bold14, textAlign: TextAlign.right)),
      ],
    );
  }
}
