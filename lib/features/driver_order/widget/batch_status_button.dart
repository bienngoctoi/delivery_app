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
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class BatchStatusButton extends StatefulWidget {
  const BatchStatusButton({
    super.key,
    required this.batch,
  });

  final DetailBatchModel batch;

  @override
  State<BatchStatusButton> createState() => _BatchStatusButtonState();
}

class _BatchStatusButtonState extends State<BatchStatusButton> {
  late final Future<String> _token = _getToken();
  bool _isSubmitting = false;

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(accessToken) ?? '';
  }

  Future<bool> _submit(
    Future<UpdateBatchOrderState> Function() action,
  ) async {
    if (_isSubmitting) return false;
    setState(() => _isSubmitting = true);
    try {
      final result = await action();
      return mounted && result.isSuccess;
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final batch = widget.batch;
    final cubit = context.read<UpdateBatchOrderCubit>();
    final status = batch.batchStatus;
    final batchId = batch.batchId;
    final isOwner = batch.driverId != null &&
        batch.driverId ==
            context.read<ProfileCubit>().state.currentUser?.data?.pkId;

    return FutureBuilder<String>(
      future: _token,
      builder: (context, snapshot) {
        final token = snapshot.data ?? '';
        final canSubmit = token.isNotEmpty && !_isSubmitting;

        Future<void> cancelBatch() async {
          if (await _submit(() => cubit.cancelBatchOrder(batchId))) {
            GetIt.I<SocketService>()
                .cancelOrder(batchId: batchId, token: token);
          }
        }

        return Column(
          children: [
            if (status == BatchStatus.waitingDriver && batch.driverId == null)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: !canSubmit
                      ? null
                      : () => _submit(() => cubit.acceptBatchOrder(batchId)),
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
                        onPressed: !canSubmit
                            ? null
                            : () async {
                                final success = await _submit(
                                  () => cubit.headingToPickupBatch(batchId),
                                );
                                if (!success) return;
                                GetIt.I<SocketService>().headingToPickup(
                                  userId: (batch.userId ?? 0).toString(),
                                  batchId: batchId,
                                  token: token,
                                );
                                if (!context.mounted) return;
                                await _goToMapNavigationScreen(batch);
                              },
                        child: Text(
                          'BẮT ĐẦU NHẬN ĐƠN',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style:
                            FilledButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: canSubmit ? cancelBatch : null,
                        child: Text(
                          'HỦY',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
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
                        onPressed: canSubmit ? cancelBatch : null,
                        child: Text(
                          'HỦY',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: FilledButton(
                        onPressed: !canSubmit
                            ? null
                            : () => context.pushNamed(
                                  ImagePackageRoute.routeName,
                                  extra: batch,
                                ),
                        child: Text(
                          'ĐÃ NHẬN ĐƠN',
                          style: SharedTextTheme.bold14
                              .copyWith(color: colorWhite),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _goToMapNavigationScreen(DetailBatchModel batch) async {
    final double? lat = double.tryParse(batch.pickupLat ?? '');
    final double? lng = double.tryParse(batch.pickupLng ?? '');

    if (lat == null || lng == null) {
      log('⚠️ Không có tọa độ pickup để điều hướng');
      return;
    }

    final googleMapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );
    if (await canLaunchUrl(googleMapsUri)) {
      await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
    } else {
      final appleMapsUri = Uri.parse(
        'http://maps.apple.com/?daddr=$lat,$lng&dirflg=d',
      );
      if (await canLaunchUrl(appleMapsUri)) {
        await launchUrl(appleMapsUri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('⚠️ Không thể mở ứng dụng bản đồ.');
      }
    }
  }
}
