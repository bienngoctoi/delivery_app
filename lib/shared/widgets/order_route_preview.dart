import 'dart:math' as math;

import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/helper/coordinates.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class OrderRoutePreview extends StatelessWidget {
  const OrderRoutePreview({super.key, required this.order, this.trackDriver = false});

  final DetailOrderModel order;
  final bool trackDriver;

  @override
  Widget build(BuildContext context) {
    final pickup = parseCoordinates(order.pickupLat, order.pickupLng);
    final dropoff = parseCoordinates(order.dropoffLat, order.dropoffLng);
    if (pickup == null || dropoff == null) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.25,
      child: _OrderMap(
        key: ValueKey((pickup, dropoff)),
        pickup: LatLng(pickup.latitude, pickup.longitude),
        dropoff: LatLng(dropoff.latitude, dropoff.longitude),
        trackDriver: trackDriver,
      ),
    );
  }
}

class _OrderMap extends StatefulWidget {
  const _OrderMap({required super.key, required this.pickup, required this.dropoff, required this.trackDriver});

  final LatLng pickup;
  final LatLng dropoff;
  final bool trackDriver;

  @override
  State<_OrderMap> createState() => _OrderMapState();
}

class _OrderMapState extends State<_OrderMap> {
  VietmapController? _controller;
  bool _markersVisible = false;

  Future<void> _showRoute() async {
    final controller = _controller;
    if (!mounted || controller == null) return;
    final from = widget.pickup;
    final to = widget.dropoff;
    if (from != to) {
      final bounds = LatLngBounds(
        southwest: LatLng(math.min(from.latitude, to.latitude), math.min(from.longitude, to.longitude)),
        northeast: LatLng(math.max(from.latitude, to.latitude), math.max(from.longitude, to.longitude)),
      );
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, left: 50, top: 50, right: 50, bottom: 100),
      );
      if (!mounted || controller != _controller) return;
      await controller.addPolyline(PolylineOptions(
        geometry: [from, to],
        polylineColor: blue500,
        polylineWidth: 5,
        polylineOpacity: 0.8,
      ));
    }
    if (!mounted || controller != _controller) return;
    setState(() => _markersVisible = true);
  }

  Marker _marker(LatLng location, Color color) => Marker(
    width: 30,
    height: 30,
    alignment: Alignment.bottomCenter,
    latLng: location,
    child: Icon(CupertinoIcons.location_solid, color: color, size: 30),
  );

  @override
  Widget build(BuildContext context) {
    final from = widget.pickup;
    final to = widget.dropoff;
    final span = math.max((from.latitude - to.latitude).abs(), (from.longitude - to.longitude).abs());
    return Stack(
      children: [
        VietmapGL(
          trackCameraPosition: true,
          myLocationEnabled: widget.trackDriver,
          myLocationRenderMode: widget.trackDriver ? MyLocationRenderMode.compass : MyLocationRenderMode.normal,
          myLocationTrackingMode: widget.trackDriver ? MyLocationTrackingMode.trackingCompass : MyLocationTrackingMode.none,
          styleString: 'https://maps.vietmap.vn/api/maps/raster/styles.json?apikey=$vietmapApiKey',
          initialCameraPosition: CameraPosition(
            target: LatLng((from.latitude + to.latitude) / 2, (from.longitude + to.longitude) / 2),
            zoom: span > 0.1 ? 8 : span > 0.05 ? 10 : 12,
          ),
          onMapCreated: (controller) => _controller = controller,
          onStyleLoadedCallback: _showRoute,
        ),
        if (_markersVisible && _controller != null)
          MarkerLayer(
            mapController: _controller!,
            markers: [_marker(from, red500), _marker(to, blue500)],
          ),
      ],
    );
  }
}
