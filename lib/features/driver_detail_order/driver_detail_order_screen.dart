import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/driver_detail_order/driver_detail_order_cubit.dart';
import 'package:delivery_app/features/driver_detail_order/widgets/info_order_widget.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class DriverDetailOrderScreen extends StatefulWidget {
  const DriverDetailOrderScreen({super.key, required this.orderHdr});
  final DetailOrderModel orderHdr;
  @override
  State<DriverDetailOrderScreen> createState() =>
      _DriverDetailOrderScreenState();
}

class _DriverDetailOrderScreenState extends State<DriverDetailOrderScreen> {
  final cubit = GetIt.instance.get<DriverDetailOrderCubit>();
  VietmapController? _mapController;
  late LatLng pickupLocation;
  late LatLng dropoffLocation;
  bool _markersVisible = false;
  List<LatLng> routePoints = [];
  Line? _polylineId;
  @override
  void initState() {
    cubit.resetState();
    cubit.getDetailBatch(batchId: widget.orderHdr.batchId ?? "");
    super.initState();
    pickupLocation = LatLng(
      double.tryParse(widget.orderHdr.pickupLat ?? '') ?? 0.0,
      double.tryParse(widget.orderHdr.pickupLng ?? '') ?? 0.0,
    );
    dropoffLocation = LatLng(
      double.tryParse(widget.orderHdr.dropoffLat ?? '') ?? 0.0,
      double.tryParse(widget.orderHdr.dropoffLng ?? '') ?? 0.0,
    );

    _mapController?.addPolyline(PolylineOptions(geometry: [
      LatLng(double.parse(widget.orderHdr.pickupLat ?? ""),
          double.parse(widget.orderHdr.pickupLng ?? "")),
      LatLng(double.parse(widget.orderHdr.dropoffLat ?? ""),
          double.parse(widget.orderHdr.dropoffLng ?? ""))
    ], polylineColor: yellow500, polylineWidth: 3));
  }

  @override
  void dispose() {
    super.dispose();
  }

  LatLng _getCenterPoint() {
    return LatLng(
      (pickupLocation.latitude + dropoffLocation.latitude) / 2,
      (pickupLocation.longitude + dropoffLocation.longitude) / 2,
    );
  }

  double _calculateZoomLevel() {
    final latDiff = (pickupLocation.latitude - dropoffLocation.latitude).abs();
    final lngDiff =
        (pickupLocation.longitude - dropoffLocation.longitude).abs();

    if (latDiff > 0.1 || lngDiff > 0.1) {
      return 8;
    } else if (latDiff > 0.05 || lngDiff > 0.05) {
      return 10;
    } else {
      return 12;
    }
  }

  Future<void> _fitCameraToBounds(LatLng p1, LatLng p2) async {
    final southWest = LatLng(
      p1.latitude < p2.latitude ? p1.latitude : p2.latitude,
      p1.longitude < p2.longitude ? p1.longitude : p2.longitude,
    );
    final northEast = LatLng(
      p1.latitude > p2.latitude ? p1.latitude : p2.latitude,
      p1.longitude > p2.longitude ? p1.longitude : p2.longitude,
    );

    await _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(southwest: southWest, northeast: northEast),
        left: 50,
        top: 50,
        right: 50,
        bottom: 100,
      ),
    );

    setState(() {
      _markersVisible = true;
    });
    _drawRoute();
  }

  void _drawRoute() async {
    if (_mapController == null) return;

    if (_polylineId != null) {
      _mapController!.removePolyline(_polylineId!);
    }

    List<LatLng> routePoints = [pickupLocation, dropoffLocation];

    _polylineId = await _mapController!.addPolyline(
      PolylineOptions(
        geometry: routePoints,
        polylineColor: blue500,
        polylineWidth: 5,
        polylineOpacity: 0.8,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverDetailOrderCubit, DriverDetailOrderState>(
        bloc: cubit,
        listener: (context, state) async {
          // if (state.picking || state.starting) {
          //   showLoadingDialog(context, null, null);
          // }
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context);
          }
          // if (state.code == 200 && state.pickSuccess == true) {
          //   hideLoadingDialog(context);

          //   await cubit.getDetailOrder(batchId: widget.orderHdr.batchId ?? "");
          //   return;
          // }
          // if (state.code == 200 && state.startSuccess == true) {
          //   hideLoadingDialog(context);
          //   await cubit.getDetailOrder(batchId: widget.orderHdr.batchId ?? "");
          //   return;
          // }
          // if (state.pickSuccess == false || state.startSuccess == false) {
          //   hideLoadingDialog(context);
          //   await AwesomeDialog(
          //     context: context,
          //     dialogType: DialogType.error,
          //     animType: AnimType.rightSlide,
          //     title: state.msg,
          //     btnCancelOnPress: () {},
          //     btnCancelText: "ĐÓNG",
          //   ).show();
          // }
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
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.25,
                      child: Stack(
                        children: [
                          VietmapGL(
                            trackCameraPosition: true,
                            myLocationEnabled: true,
                            myLocationRenderMode: MyLocationRenderMode.compass,
                            myLocationTrackingMode:
                                MyLocationTrackingMode.trackingCompass,
                            styleString:
                                'https://maps.vietmap.vn/api/maps/raster/styles.json?apikey=$VIETMAP_API_KEY',
                            initialCameraPosition: CameraPosition(
                              target: _getCenterPoint(),
                              zoom: _calculateZoomLevel(),
                            ),
                            onMapCreated: (VietmapController controller) {
                              _fitCameraToBounds(
                                  pickupLocation, dropoffLocation);
                              setState(() {
                                _mapController = controller;
                              });
                              _fitCameraToBounds(
                                  pickupLocation, dropoffLocation);
                            },
                          ),
                          if (_mapController != null && _markersVisible)
                            MarkerLayer(
                              mapController: _mapController!,
                              markers: [
                                Marker(
                                    width: 30,
                                    height: 30,
                                    alignment: Alignment.bottomCenter,
                                    child: const Icon(
                                      CupertinoIcons.location_solid,
                                      color: red500,
                                      size: 30,
                                    ),
                                    latLng: pickupLocation),
                                Marker(
                                    width: 30,
                                    height: 30,
                                    alignment: Alignment.bottomCenter,
                                    child: const Icon(
                                      CupertinoIcons.location_solid,
                                      color: blue500,
                                      size: 30,
                                    ),
                                    latLng: dropoffLocation)
                              ],
                            )
                        ],
                      ),
                    ),
                  ),
                  if (detailData != null)
                    SliverFillRemaining(
                      child: InfoOrderWidget(
                        detailOrder: detailData,
                      ),
                    )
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
