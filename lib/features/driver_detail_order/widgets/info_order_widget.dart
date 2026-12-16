import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:flutter/cupertino.dart';

class InfoOrderWidget extends StatelessWidget {
  const InfoOrderWidget({super.key, required this.detailOrder});
  final DetailOrderModel detailOrder;
  @override
  Widget build(BuildContext context) {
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
                Text("Mã chuyến xe: ", style: SharedTextTheme.medium16),
                Expanded(
                  child: Text(
                    detailOrder.orderCode ?? "",
                    style: SharedTextTheme.bold16.copyWith(color: black),
                  ),
                ),
              ],
            ),
            // Text("${detailOrder.distanceKm ?? 0.0} Km • 2 Điểm dừng",
            //     style: SharedTextTheme.bold16.copyWith(color: black)),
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
                        detailOrder.pickupName ?? "",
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
                      Text(
                        detailOrder.pickupPhone ?? "",
                        style:
                            SharedTextTheme.semibold14.copyWith(color: black),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    detailOrder.pickupAddress ?? "",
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
                        detailOrder.dropoffName ?? "",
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
                      Text(
                        detailOrder.dropoffPhone ?? "",
                        style:
                            SharedTextTheme.semibold14.copyWith(color: black),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    detailOrder.dropoffAddress ?? "",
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
                      title: "Loại đơn", value: detailOrder.itemType ?? "-"),
                  contentWidget(
                      title: "Mô tả",
                      value: detailOrder.itemDescription ?? "-"),
                  contentWidget(
                      title: "Khối lượng hàng",
                      value: "${detailOrder.weight ?? "-"} Kg"),
                  contentWidget(
                      title: "Chiều rộng hàng",
                      value: "${detailOrder.width ?? "-"} cm"),
                  contentWidget(
                      title: "Chiều cao hàng",
                      value: "${detailOrder.height ?? "-"} cm"),
                  const Divider(color: Colors.grey, thickness: 1),
                  contentWidget(
                    title: "Giá tiền",
                    value: detailOrder.estimatedFee?.toCurrencyFormat(),
                  ),
                  contentWidget(
                    title: "Tổng tiền",
                    value: detailOrder.actualFee?.toCurrencyFormat(),
                  ),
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
