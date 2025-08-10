import 'dart:developer';

import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/enum/order_status.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/image_complete_order/image_complete_order_route.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderStatusButton extends StatelessWidget {
  const OrderStatusButton({
    super.key,
    required this.order,
  });

  final DetailOrderModel order;

  /// Lấy token từ SharedPreferences
  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accessToken) ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UpdateBatchOrderCubit>();
    final socketService = GetIt.I<SocketService>();

    final status = order.orderStatus;
    final batchId = order.batchId;
    final orderId = order.id;
    final isOwner = order.driverId != null &&
        order.driverId ==
            context.read<ProfileCubit>().state.currentUser?.data?.pkId;

    if (!isOwner) return const SizedBox.shrink();

    return FutureBuilder<String>(
      future: _getToken(),
      builder: (context, snapshot) {
        final token = snapshot.data ?? '';

        return Column(
          children: [
            // if (status == OrderStatus.headingToPickup)
            //   Row(
            //     spacing: 8,
            //     children: [
            //       Expanded(
            //         child: _deliveryButton(context),
            //       ),
            //       Expanded(
            //         child: FilledButton(
            //           child: const Text('ĐÃ NHẬN ĐƠN'),
            //           onPressed: token.isEmpty
            //               ? null
            //               : () async {
            //                   await cubit.pickupBatchOrder(batchId);
            //                   socketService.pickupBatchOrder(
            //                     batchId: batchId ?? '',
            //                     userId: "${order.userId ?? 0}",
            //                     token: token,
            //                   );
            //                 },
            //         ),
            //       ),
            //     ],
            //   ),
            if (status == OrderStatus.pickedUp)
              FilledButton(
                child: const Text('BẮT ĐẦU GIAO'),
                onPressed: token.isEmpty
                    ? null
                    : () async {
                        if ((await cubit.startDelivery(orderId)).isSuccess &&
                            context.mounted) {
                          socketService.startDeliveringMinOrder(
                            orderId: orderId,
                            userId: "${order.userId ?? 0}",
                            token: token,
                          );
                          _goToMapNavigationScreen(
                            context,
                            order.copyWith(
                              orderStatus: OrderStatus.delivering,
                            ),
                          );
                        }
                      },
              ),
            if (status == OrderStatus.delivering)
              Column(
                children: [
                  _deliveryButton(context),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            onPressed: token.isEmpty
                                ? null
                                : () async {
                                    context.pushNamed(
                                        ImageCompleteOrderRoute.routeName,
                                        extra: order);
                                    // await cubit.completeOrder(orderId);
                                    // socketService.completeMinOrder(
                                    //   batchId: batchId ?? '',
                                    //   orderId: orderId,
                                    //   userId: "${order.userId ?? 0}",
                                    //   token: token,
                                    // );
                                  },
                            child: const Text('HOÀN THÀNH'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: token.isEmpty
                                ? null
                                : () async {
                                    await cubit.failDelivery(orderId);
                                    socketService.faileOrderDelivery(
                                        batchId: batchId ?? "", token: token);
                                  },
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('KHÔNG THÀNH CÔNG'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ]
              .map(
                (e) => SizedBox(
                  width: double.infinity,
                  child: e,
                ),
              )
              .toList(),
        );
      },
    );
  }

  SizedBox _deliveryButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: yellow500,
        ),
        onPressed: () {
          _goToMapNavigationScreen(context, order);
        },
        icon: const Text('GIAO ĐƠN'),
        label: const Icon(Icons.near_me),
      ),
    );
  }

  void _goToMapNavigationScreen(
      BuildContext context, DetailOrderModel order) async {
    final double? lat = double.tryParse(order.dropoffLat ?? '');
    final double? lng = double.tryParse(order.dropoffLng ?? '');

    if (lat == null || lng == null) {
      log("⚠️ Không có tọa độ dropoff để điều hướng");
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
