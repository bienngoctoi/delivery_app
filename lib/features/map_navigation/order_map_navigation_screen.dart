import 'dart:async';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/data/enum/order_status.dart';
import 'package:delivery_app/data/helper/coordinates.dart';
import 'package:delivery_app/data/helper/position_extension.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/shared/widgets/svg_widget.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vietmap_flutter_navigation/models/direction_route.dart';
import 'package:vietmap_flutter_navigation/vietmap_flutter_navigation.dart';

class OrderMapNavigationScreen extends StatelessWidget {
  const OrderMapNavigationScreen({
    super.key,
    required this.order,
  });

  final DetailOrderModel order;

  @override
  Widget build(BuildContext context) {
    final pickup = parseCoordinates(order.pickupLat, order.pickupLng);
    final dropoff = parseCoordinates(order.dropoffLat, order.dropoffLng);
    if (pickup == null || dropoff == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Đường đi')),
        body: const Center(child: Text('Tọa độ đơn hàng không hợp lệ.')),
      );
    }
    return _OrderNavigation(
      key: ValueKey((order.id, pickup, dropoff)),
      order: order,
      start: LatLng(pickup.latitude, pickup.longitude),
      end: LatLng(dropoff.latitude, dropoff.longitude),
    );
  }
}

class _OrderNavigation extends StatefulWidget {
  const _OrderNavigation({
    super.key,
    required this.order,
    required this.start,
    required this.end,
  });

  final DetailOrderModel order;
  final LatLng start;
  final LatLng end;

  @override
  State<_OrderNavigation> createState() => _OrderNavigationState();
}

class _OrderNavigationState extends State<_OrderNavigation> {
  MapNavigationViewController? _controller;
  final int _markerSize = 80;
  final double _cameraZoom = 18;
  late final StreamSubscription<Position> _subscription;
  LatLng get _start => widget.start;
  LatLng get _end => widget.end;
  final _routeProgress = ValueNotifier<RouteProgressEvent?>(null);
  String? get endAddress => _order.orderStatus == OrderStatus.headingToPickup
      ? _order.pickupAddress
      : _order.dropoffAddress;

  late final List<NavigationMarker> _markers = [
    NavigationMarker(
      imagePath: 'assets/images/start_marker.png',
      latLng: _start,
      height: _markerSize,
      width: _markerSize,
    ),
    NavigationMarker(
      imagePath: 'assets/images/end_marker.png',
      latLng: _end,
      height: _markerSize,
      width: _markerSize,
    ),
  ];

  DetailOrderModel get _order => widget.order;
  MoveStatus _moveStatus = MoveStatus.stopped;
  DirectionRoute? _route;

  set moveStatus(MoveStatus value) {
    if (!mounted || _moveStatus == value) return;
    setState(() => _moveStatus = value);
    if (value == MoveStatus.arrived) _showArrivedBottomSheet();
  }

  @override
  void initState() {
    super.initState();
    _subscription = Geolocator.getPositionStream().listen(
      _positionListener,
      onError: _onLocationError,
    );
    _moveCameraToLocation();
  }

  @override
  void dispose() {
    _subscription.cancel();
    _controller?.finishNavigation();
    _controller?.onDispose();
    _controller = null;
    _routeProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (_order.orderStatus) {
          OrderStatus.pickedUp => 'Đã nhận đơn',
          OrderStatus.delivering => 'Đang giao hàng',
          OrderStatus.headingToPickup => 'Đang lấy đơn',
          _ => '',
        }),
      ),
      floatingActionButton: _moveStatus == MoveStatus.moving
          ? null
          : FloatingActionButton(
              shape: const CircleBorder(),
              backgroundColor: Colors.white,
              onPressed: _moveCameraToLocation,
              child: const Icon(
                Icons.my_location,
                color: SharedColors.blue600,
              ),
            ),
      body: Stack(
        children: [
          NavigationView(
            mapOptions: MapOptions(
              apiKey: vietmapApiKey,
              initialLatitude: _end.latitude,
              initialLongitude: _end.longitude,
              mapStyle:
                  "https://maps.vietmap.vn/api/maps/light/styles.json?apikey=$vietmapApiKey",
              simulateRoute: true,
              bannerInstructionsEnabled: true,
              voiceInstructionsEnabled: true,
            ),
            onMapRendered: _onMapRendered,
            onMarkerClicked: _onMarkerClicked,
            onMapReady: _onMapReady,
            onMapCreated: _onMapCreated,
            onRouteProgressChange: _onRouteProgressChanged,
            onRouteBuilt: (r) {
              if (!mounted) return;
              setState(() {
                _route = r;
              });
            },
            onNavigationRunning: () {
              moveStatus = MoveStatus.moving;
            },
            onArrival: () {
              moveStatus = MoveStatus.arrived;
            },
            onNavigationCancelled: () {
              moveStatus = MoveStatus.stopped;
            },
          ),
          if (_moveStatus == MoveStatus.moving)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ValueListenableBuilder(
                valueListenable: _routeProgress,
                builder: (context, event, __) {
                  return BannerInstructionView(
                    routeProgressEvent: event,
                    instructionIcon: _buildInstructionIcon(event),
                  );
                },
              ),
            )
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  void _onLocationError(Object error) {
    debugPrint('Lỗi khi lấy vị trí: $error');
  }

  Future<LatLng?> _getCurrentLatLng() async {
    try {
      return (await Geolocator.getCurrentPosition()).toLatLng();
    } catch (error) {
      _onLocationError(error);
      return null;
    }
  }

  void _moveCameraToLocation([Position? p]) async {
    if (_moveStatus == MoveStatus.moving) return _controller?.recenter();
    final currentPosition = p?.toLatLng() ?? await _getCurrentLatLng();
    if (!mounted ||
        currentPosition == null ||
        _moveStatus == MoveStatus.moving) {
      return;
    }
    _controller?.animateCamera(
      latLng: currentPosition,
      zoom: _cameraZoom,
      tilt: 45,
    );
  }

  Future _buildRoute({bool autoStart = false}) async {
    var start = _start;
    var end = _end;
    final isPickup = _order.orderStatus == OrderStatus.headingToPickup;
    if (_order.orderStatus == OrderStatus.delivering || isPickup) {
      final location = await _getCurrentLatLng();
      if (!mounted || location == null) return;
      start = location;
      if (isPickup) end = _start;
    }
    if (autoStart) {
      return _controller?.buildAndStartNavigation(
        waypoints: [start, end],
        profile: DrivingProfile.drivingTraffic,
      );
    }
    return _controller?.buildRoute(
      waypoints: [start, end],
      profile: DrivingProfile.drivingTraffic,
    );
  }

  void _onMarkerClicked(int? markerIndex) {
    if (mounted &&
        markerIndex != null &&
        markerIndex >= 0 &&
        markerIndex < _markers.length) {
      _controller?.animateCamera(
        latLng: _markers[markerIndex].latLng,
        zoom: _cameraZoom,
      );
    }
  }

  void _onRouteProgressChanged(RouteProgressEvent event) {
    if (mounted) _routeProgress.value = event;
  }

  void _onMapReady() {
    _controller?.addImageMarkers(_markers);
  }

  void _onMapCreated(MapNavigationViewController controller) {
    if (!mounted) {
      controller.onDispose();
      return;
    }
    _controller = controller;
  }

  void _onMapRendered() {
    if (mounted) _buildRoute();
  }

  void _positionListener(Position event) {
    if (!mounted || _moveStatus == MoveStatus.moving) return;
    _moveCameraToLocation(event);
  }

  Widget _buildBottomBar() {
    return Container(
        width: double.infinity,
        color: Colors.white,
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.all(16),
        child: switch (_moveStatus) {
          MoveStatus.stopped => _buildStoppedNavigationBar(),
          MoveStatus.moving => _buildMovingNavigationBar(),
          _ => _buildFinishedNavigationBar(),
        });
  }

  Widget _buildFinishedNavigationBar() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.green,
            child: Icon(
              Icons.done,
              size: 48,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Hoàn thành chuyến đi',
            style: SharedTextTheme.bold24,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                size: 32,
                color: Colors.red,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  endAddress ?? '',
                  style: SharedTextTheme.bold18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                maximumSize: const Size.fromHeight(48),
                textStyle: SharedTextTheme.bold16.copyWith(height: 1),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Đồng ý'),
            ),
          ),
        ],
      );

  Widget _buildMovingNavigationBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder(
          valueListenable: _routeProgress,
          builder: (context, event, recenterButton) {
            return BottomActionView(
              recenterButton: recenterButton!,
              controller: _controller,
              routeProgressEvent: event,
              onStopNavigationCallback: () {
                moveStatus = MoveStatus.stopped;
              },
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                maximumSize: const Size.fromHeight(48),
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                textStyle: SharedTextTheme.medium16.copyWith(
                  color: Colors.black45,
                  height: 1,
                ),
                foregroundColor: Colors.black45,
              ),
              onPressed: () {
                _controller?.recenter();
              },
              child: const Text('Về giữa'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStoppedNavigationBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                _buildRoute(autoStart: false);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                maximumSize: const Size.fromHeight(48),
                textStyle: SharedTextTheme.medium16.copyWith(height: 1),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                elevation: 0,
              ),
              icon: const Icon(Icons.near_me),
              label: const Text('Bắt đầu'),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                maximumSize: const Size.fromHeight(48),
                textStyle: SharedTextTheme.medium16.copyWith(height: 1),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              onPressed: () {
                _buildRoute();
              },
              icon: const Icon(Icons.map),
              label: const Text('Đường đi'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.location_on,
              size: 32,
              color: Colors.red,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                endAddress ?? '',
                style: SharedTextTheme.bold18,
              ),
            ),
          ],
        ),
        if (_route != null) ...[
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: const Icon(Icons.drive_eta),
            title: const Text('Khoảng cách: '),
            titleTextStyle: SharedTextTheme.bold16,
            subtitleTextStyle:
                SharedTextTheme.medium16.copyWith(color: Colors.black),
            subtitle: Text(
              _calculateTotalDistance(_route?.distance).toString(),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            leading: const Icon(Icons.time_to_leave),
            title: const Text('Thời gian: '),
            titleTextStyle: SharedTextTheme.bold16,
            subtitleTextStyle:
                SharedTextTheme.medium16.copyWith(color: Colors.black),
            subtitle: Text(
              _calculateEstimatedArrivalTime(
                _route?.duration == null ? null : _route!.duration!.toInt(),
              ).toString(),
            ),
          ),
        ]
      ],
    );
  }

  Future<void> _showArrivedBottomSheet() {
    _controller?.clearRoute();
    _moveCameraToLocation();
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return const SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Center(
                child: Text('Bạn đã hoàn thành chuyến di'),
              ),
              Icon(
                Icons.done,
                size: 40,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstructionIcon(RouteProgressEvent? event) {
    if (event == null) return const SizedBox.shrink();
    final (modifier, type) = (event.currentModifier, event.currentModifierType);
    if (modifier != null && type != null) {
      List<String> data = [
        type.replaceAll(' ', '_'),
        modifier.replaceAll(' ', '_')
      ];
      String path = 'assets/icons/navigation_symbol/${data.join('_')}.svg';
      return SvgWidget.asset(path, color: Colors.white);
    }
    return const SizedBox.shrink();
  }

  String _calculateTotalDistance(num? distance) {
    var data = distance ?? 0;
    if (data < 1000) return '${data.round()} mét';
    return '${(data / 1000).toStringAsFixed(2)} Km';
  }

  String _calculateEstimatedArrivalTime(int? seconds) {
    var data = seconds ?? 0;
    if (data < 60) return '${data.round()} giây';
    if (data < 3600) return '${(data / 60).round()} phút';
    if (data < 86400) {
      var hour = (data / 3600).floor();

      var minute = ((data - hour * 3600) / 60).round();
      return '${hour < 10 ? '0$hour' : hour} giờ, ${minute < 10 ? '0$minute' : minute} phút';
    }
    var day = (data / 86400).floor();
    var hour = ((data - day * 86400) / 3600).floor();

    var minute = ((data - hour * 3600 - day * 86400) / 60).round();
    return '$day ngày, ${hour < 10 ? '0$hour' : hour} giờ, ${minute < 10 ? '0$minute' : minute} phút';
  }
}

enum MoveStatus {
  moving,
  stopped,
  arrived,
}
