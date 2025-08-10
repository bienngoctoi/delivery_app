import 'dart:developer';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/helper/formatter.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class DetailOrderScreen extends StatefulWidget {
  const DetailOrderScreen({super.key, required this.orderHdr});
  final DetailOrderModel orderHdr;

  @override
  State<DetailOrderScreen> createState() => _DetailOrderScreenState();
}

class _DetailOrderScreenState extends State<DetailOrderScreen> {
  VietmapController? _mapController;
  late final LatLng pickupLocation;
  late final LatLng dropoffLocation;
  bool _markersVisible = false;
  List<LatLng> routePoints = [];
  Line? _polylineId;
  @override
  void initState() {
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

  Future<void> callPhoneNumber(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      log('⚠️ Không thể mở trình gọi điện với số $phoneNumber');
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
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.25,
                child: Stack(
                  children: [
                    VietmapGL(
                      trackCameraPosition: true,
                      styleString:
                          'https://maps.vietmap.vn/api/maps/raster/styles.json?apikey=$VIETMAP_API_KEY',
                      initialCameraPosition: CameraPosition(
                        target: _getCenterPoint(),
                        zoom: _calculateZoomLevel(),
                      ),
                      onMapCreated: (VietmapController controller) {
                        _fitCameraToBounds(pickupLocation, dropoffLocation);
                        setState(() {
                          _mapController = controller;
                        });
                        _fitCameraToBounds(pickupLocation, dropoffLocation);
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
                    widget.orderHdr.orderCode ?? "",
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
                        widget.orderHdr.pickupName ?? "",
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
                            callPhoneNumber(widget.orderHdr.pickupPhone ?? ""),
                        child: Text(
                          widget.orderHdr.pickupPhone ?? "",
                          style:
                              SharedTextTheme.semibold14.copyWith(color: black),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    widget.orderHdr.pickupAddress ?? "",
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
                        widget.orderHdr.dropoffName ?? "",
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
                            callPhoneNumber(widget.orderHdr.dropoffPhone ?? ""),
                        child: Text(
                          widget.orderHdr.dropoffPhone ?? "",
                          style:
                              SharedTextTheme.semibold14.copyWith(color: black),
                        ),
                      )
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    widget.orderHdr.dropoffAddress ?? "",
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
                      value: widget.orderHdr.itemType ?? "-"),
                  contentWidget(
                      title: "Ghi chú",
                      value: widget.orderHdr.itemDescription ?? "-"),
                  contentWidget(
                      title: "Khối lượng hàng",
                      value: "${widget.orderHdr.weight ?? "-"} Kg"),
                  contentWidget(
                      title: "Chiều rộng hàng",
                      value: "${widget.orderHdr.width ?? "-"} cm"),
                  contentWidget(
                      title: "Chiều cao hàng",
                      value: "${widget.orderHdr.height ?? "-"} cm"),
                  const Divider(color: Colors.grey, thickness: 1),
                  contentWidget(
                      title: "Giá tiền",
                      value: widget.orderHdr.estimatedFee?.toCurrencyFormat()),
                  contentWidget(
                      title: "Tổng tiền",
                      value: widget.orderHdr.actualFee?.toCurrencyFormat()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget contentWidget({required String title, required dynamic value}) {
    return Row(
      children: [
        Text(title, style: SharedTextTheme.medium14),
        Expanded(
            child: Text(value,
                style: SharedTextTheme.bold14, textAlign: TextAlign.right)),
      ],
    );
  }
}
