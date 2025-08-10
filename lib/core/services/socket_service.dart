import 'dart:async';
import 'dart:developer';
import 'package:audioplayers/audioplayers.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/shared/consts/shared_soud.dart';
import 'package:delivery_app/shared/dialog/order_socket_dialog.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  late io.Socket _socket;
  final String serverUrl;
  bool _isInitialized = false;
  bool _isConnecting = false;
  final Map<String, Map<String, dynamic>> availableOrders = {};
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _locationUpdateTimer;

  /// Callback xử lý khi orderAccepted được trả về
  Function(Map<String, dynamic>)? onOrderAccepted;

  SocketService({required this.serverUrl});

  /// Khởi tạo socket
  Future<void> initialize(
      Function(Map<dynamic, dynamic>) onOrderReceived) async {
    if (_isInitialized && _socket.connected) {
      log("⚠️ Socket already initialized and connected");
      return;
    }
    if (_isConnecting) {
      log("⚠️ Socket is connecting, wait...");
      return;
    }
    _isConnecting = true;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('accessToken');
    log("🔑 Token driver: $token");

    // Tạo socket với cấu hình reconnect
    _socket = io.io(
      serverUrl,
      <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
        'auth': {'token': token},
        'reconnection': true,
        'reconnectionAttempts': 10,
        'reconnectionDelay': 5000,
      },
    );

    /// Sự kiện connect
    _socket.onConnect((_) async {
      log('✅ Socket connected: ${_socket.id}');
      await _registerDriver(token);
      _startSendingLocationRealtime(token);
    });

    /// Sự kiện disconnect
    _socket.onDisconnect((_) {
      log('❌ Socket disconnected');
      _locationUpdateTimer?.cancel();
    });

    /// Sự kiện lỗi kết nối
    _socket.onConnectError((err) {
      log('❌ Socket connect error: $err');
    });

    _socket.onError((err) {
      log('❌ Socket error: $err');
    });

    /// Nhận đơn hàng mới
    _socket.on('newOrderAvailable', (data) async {
      log('📦 New order available: $data');
      _audioPlayer.setReleaseMode(ReleaseMode.release);
      _audioPlayer.play(AssetSource(SharedSoud.newOrder));

      AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 1,
          channelKey: 'general',
          title: 'Đơn hàng mới',
          body: "Bạn được phân bổ đơn hàng mới",
          notificationLayout: NotificationLayout.BigText,
        ),
      );

      if (navigatorKey.currentContext != null) {
        showNewOrderDialog(navigatorKey.currentContext!, data);
      }

      if (data is Map && data['status'] == 'waiting_driver') {
        final String? orderId = data['batch_id'];
        if (orderId != null) {
          availableOrders[orderId] = {
            ...data,
            'receivedAt': DateTime.now().toIso8601String(),
          };
          log('🆕 Added to availableOrders: $orderId');
          onOrderReceived(data);
        }
      } else {
        log('📦 Order received but not available (status: ${data['status']})');
      }
    });

    /// Lắng nghe kết quả accept order
    _socket.on("orderAccepted", (data) {
      log('📦 Order accepted: $data');
      if (data is Map<String, dynamic>) {
        onOrderAccepted?.call(data);
      }
    });

    _isInitialized = true;
    _isConnecting = false;
  }

  /// Đăng ký vị trí driver
  Future<void> _registerDriver(String? token) async {
    try {
      final position = await _getCurrentPosition();
      if (position == null) {
        log("⚠️ Không thể lấy vị trí hiện tại, bỏ qua đăng ký driver.");
        return;
      }

      log("📍 Latitude: ${position.latitude}, Longitude: ${position.longitude}");
      _socket.emit('registerDriver', {
        'token': token,
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
    } catch (e) {
      log("❌ Lỗi khi registerDriver: $e");
    }
  }

  /// Bắt đầu gửi vị trí realtime
  void _startSendingLocationRealtime(String? token) {
    _locationUpdateTimer?.cancel();
    _locationUpdateTimer =
        Timer.periodic(const Duration(seconds: 10), (_) async {
      try {
        final position = await _getCurrentPosition();
        if (position != null && _socket.connected) {
          _socket.emit('updateLocationRealtime', {
            'latitude': position.latitude,
            'longitude': position.longitude,
            'token': token,
          });
          log("📡 Sent realtime location: ${position.latitude}, ${position.longitude}");
        }
      } catch (e) {
        log("❌ Lỗi khi gửi vị trí realtime: $e");
      }
    });
  }

  /// Lấy vị trí hiện tại
  Future<Position?> _getCurrentPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        log('❌ Location services are disabled.');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          log('❌ Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        log('❌ Location permissions are permanently denied');
        return null;
      }

      return await Geolocator.getCurrentPosition(
        // ignore: deprecated_member_use
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      log('❌ Lỗi khi lấy vị trí: $e');
      return null;
    }
  }

  /// Emit event bất kỳ
  void emit(String event, dynamic data) {
    if (_isInitialized && _socket.connected) {
      _socket.emit(event, data);
    } else {
      log('⚠️ Socket not connected or not initialized');
    }
  }

  /// Lắng nghe sự kiện bất kỳ
  void on(String event, Function(dynamic) callback) {
    if (_isInitialized) {
      _socket.on(event, callback);
    } else {
      log('⚠️ Socket not initialized');
    }
  }

  /// Nhận đơn hàng
  void onNewOrderAvailableWithData(
      Function(Map<dynamic, dynamic>) onOrderReceived) {
    if (!_isInitialized) {
      log('⚠️ Socket not initialized, cannot listen for newOrderAvailable');
      return;
    }

    _socket.on('newOrderAvailable', (data) {
      log('📦 New order available: $data');
      if (data is Map && data['status'] == 'waiting_driver') {
        final String? orderId = data['batch_id'];
        if (orderId != null) {
          availableOrders[orderId] = {
            ...data,
            'receivedAt': DateTime.now().toIso8601String(),
          };
          log('🆕 Added to availableOrders: $orderId');
          onOrderReceived(data);
        }
      }
    });
  }

  /// Chấp nhận chuyến hàng
  void acceptOrder({required String batchId, required String token}) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('acceptOrder', {
        'batch_id': batchId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'acceptOrder': socket not connected");
    }
  }

  ///Hủy chuyến hàng
  void cancelOrder({required String batchId, required String token}) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('cancelOrder', {
        'batch_id': batchId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'cancelOrder': socket not connected");
    }
  }

  /// Đang đến nơi lấy hàng
  void headingToPickup(
      {required String batchId,
      required String userId,
      required String token}) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('headingToPickupBatch', {
        'batch_id': batchId,
        'user_id': userId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'headingToPickupBatch': socket not connected");
    }
  }

  /// Đã đến nơi lấy hàng
  void pickupBatchOrder(
      {required String batchId,
      required String userId,
      required String token}) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('pickupBatchOrder', {
        'batch_id': batchId,
        'user_id': userId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'pickupBatchOrder': socket not connected");
    }
  }

  /// Bắt đầu giao đơn hàng
  void startDeliveringMinOrder(
      {required int orderId, required String userId, required String token}) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('startDeliveringMinOrder', {
        'order_id': orderId,
        'user_id': userId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'startDeliveringMinOrder': socket not connected");
    }
  }

  /// Hoàn thành đơn hàng trong batch
  void completeMinOrder(
      {required String batchId,
      required int orderId,
      required String userId,
      required String token}) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('completeMinOrder', {
        'batch_id': batchId,
        'order_id': orderId,
        'user_id': userId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'completeMinOrder': socket not connected");
    }
  }

  ///Giao đơn hàng trong batch thất bại
  void faileOrderDelivery({
    required String batchId,
    required String token,
  }) {
    if (_isInitialized && _socket.connected) {
      emitWithLog('failedDelivery', {
        'batch_id': batchId,
        'token': token,
      });
    } else {
      log("⚠️ Cannot emit 'failedDelivery': socket not connected");
    }
  }

  /// Ngắt kết nối
  void disconnect() {
    if (_isInitialized) {
      _socket.disconnect();
      _locationUpdateTimer?.cancel();
      log("⚠️ Socket manually disconnected");
      _isInitialized = false;
    }
  }

  bool get isConnected => _isInitialized && _socket.connected;

  /// Dispose
  void dispose() {
    if (_isInitialized) {
      _socket.dispose();
      _locationUpdateTimer?.cancel();
      log("🗑 Socket disposed");
      _isInitialized = false;
    }
  }

  void emitWithLog(String event, Map<String, dynamic> payload) {
    log("🚀 Emitting event: '$event' with data: $payload");
    _socket.emit(event, payload);
  }
}
