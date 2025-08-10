import 'dart:developer';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/enum/batch_status.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/image_package/image_package_route.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class BatchStatusButton extends StatelessWidget {
  const BatchStatusButton({
    super.key,
    required this.batch,
  });

  final DetailBatchModel batch;

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accessToken) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final socketService = GetIt.I<SocketService>();
    final cubit = context.read<UpdateBatchOrderCubit>();
    final status = batch.batchStatus;
    final batchId = batch.batchId;

    final isOwner = batch.driverId != null &&
        batch.driverId ==
            context.read<ProfileCubit>().state.currentUser?.data?.pkId;

    return FutureBuilder<String>(
      future: _getToken(),
      builder: (context, snapshot) {
        final token = snapshot.data ?? '';

        return Column(
          children: [
            if (status == BatchStatus.waitingDriver && batch.driverId == null)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: token.isEmpty
                      ? null
                      : () async {
                          await cubit.acceptBatchOrder(batchId);
                          socketService.acceptOrder(
                              batchId: batchId, token: token);
                        },
                  child: Text(
                    'NHẬN ĐƠN',
                    style: SharedTextTheme.bold14.copyWith(color: colorWhite),
                  ),
                ),
              ),
            if (isOwner) ...[
              if (status == BatchStatus.accepted)
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        child: Text(
                          'BẮT ĐẦU NHẬN ĐƠN',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                        onPressed: () async {
                          await cubit.headingToPickupBatch(batchId);
                          socketService.headingToPickup(
                              userId: (batch.userId ?? 0).toString(),
                              batchId: batchId,
                              token: token);
                          _goToMapNavigationScreen(context, batch);
                        },
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style:
                            FilledButton.styleFrom(backgroundColor: Colors.red),
                        child: Text(
                          'HỦY',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                        onPressed: () async {
                          await cubit.cancelBatchOrder(batchId);
                          socketService.cancelOrder(
                              batchId: batchId, token: token);
                        },
                      ),
                    ),
                  ],
                ),
              if (status == BatchStatus.headingToPickup)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style:
                            FilledButton.styleFrom(backgroundColor: Colors.red),
                        child: Text(
                          'HỦY',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                        onPressed: () async {
                          await cubit.cancelBatchOrder(batchId);
                          socketService.cancelOrder(
                              batchId: batchId, token: token);
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: FilledButton(
                        child: Text(
                          'ĐÃ NHẬN ĐƠN',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                        onPressed: () async {
                          context.pushNamed(ImagePackageRoute.routeName,
                              extra: batch);
                          // await cubit.pickupBatchOrder(batchId);
                          // socketService.pickupBatchOrder(
                          //     batchId: batchId,
                          //     userId: "${batch.userId ?? 0}",
                          //     token: token);
                        },
                      ),
                    ),
                  ],
                ),
              // Nếu cần hoàn thành và hủy đơn
              // Row(
              //   children: [
              //     if (status == BatchStatus.inProgress)
              //       Expanded(
              //         child: FilledButton(
              //           style: FilledButton.styleFrom(backgroundColor: Colors.green),
              //           child: Text(
              //             'HOÀN THÀNH',
              //             style: SharedTextTheme.bold14.copyWith(color: colorWhite),
              //           ),
              //           onPressed: () {
              //             cubit.completeBatchOrder(batchId);
              //           },
              //         ),
              //       ),
              //     if (status.canCancelByDriver)
              //       Expanded(
              //         child: FilledButton(
              //           style: FilledButton.styleFrom(backgroundColor: Colors.red),
              //           child: Text(
              //             'HỦY',
              //             style: SharedTextTheme.bold14.copyWith(color: colorWhite),
              //           ),
              //           onPressed: () {
              //             cubit.cancelBatchOrder(batchId);
              //           },
              //         ),
              //       ),
              //   ],
              // ),
            ],
          ],
        );
      },
    );
  }

  void _goToMapNavigationScreen(
      BuildContext context, DetailBatchModel batch) async {
    final double? lat = double.tryParse(batch.pickupLat ?? '');
    final double? lng = double.tryParse(batch.pickupLng ?? '');

    if (lat == null || lng == null) {
      log("⚠️ Không có tọa độ pickup để điều hướng");
      return;
    }

    final Uri googleMapsUri = Uri.parse(
        "https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving");

    if (await canLaunchUrl(googleMapsUri)) {
      await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
    } else {
      final Uri appleMapsUri =
          Uri.parse("http://maps.apple.com/?daddr=$lat,$lng&dirflg=d");
      if (await canLaunchUrl(appleMapsUri)) {
        await launchUrl(appleMapsUri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint("⚠️ Không thể mở ứng dụng bản đồ.");
      }
    }
  }
}
