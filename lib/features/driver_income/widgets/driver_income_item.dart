import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/formatter.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/income_driver_model.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/consts.dart';
import 'package:flutter/material.dart';

class DriverIncomeItem extends StatelessWidget {
  const DriverIncomeItem({super.key, required this.data, required this.index});
  final int index;
  final IncomeDriverData data;

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: grey300,
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: yellow400),
                child: Text("${index + 1}"),
              ),
              SizedBox(width: 8.w),
              Text("Mã tuyến: ",
                  style: SharedTextTheme.bold14.copyWith(color: grey700)),
              Expanded(
                child: Text(
                  data.batchId ?? "-",
                  style: SharedTextTheme.bold14.copyWith(color: black),
                ),
              ),
            ]),
            SizedBox(height: 8.h),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Text((data.paidAt ?? "-").toDeviceDateTimeFormat(),
                    style: SharedTextTheme.bold14.copyWith(color: grey700)),
              ),
              Expanded(
                child: Text(
                  (data.driverNetIncome ?? "0").toCurrencyFormat(),
                  style: SharedTextTheme.superBold16.copyWith(color: black),
                  textAlign: TextAlign.right,
                ),
              ),
            ]),
            SizedBox(height: 8.h),
          ],
        ));
  }
}
