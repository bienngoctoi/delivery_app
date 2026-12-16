import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'socket_transport.dart';

enum SocketConnectionStatus {
  idle,
  connecting,
  connected,
  reconnecting,
  waitingForRetry,
  unauthenticated,
  disconnected,
  disposed,
}

typedef NewOrderCallback = void Function(Map<String, dynamic> order);

class SocketService {
  SocketService({
    required this.serverUrl,
    SocketTransportFactory? transportFactory,
    Future<String?> Function()? tokenProvider,
    Future<Position?> Function()? positionProvider,
    this.locationInterval = const Duration(seconds: 10),
    this.recoveryDelay = const Duration(seconds: 30),
    this.operationTimeout = const Duration(seconds: 15),
  })  : _transportFactory = transportFactory ?? SocketIoTransport.new,
        _tokenProvider = tokenProvider ?? _storedToken,
        _positionProvider = positionProvider ?? _currentPosition;

  final String serverUrl;
  final Duration locationInterval;
  final Duration recoveryDelay;
  final Duration operationTimeout;
  final SocketTransportFactory _transportFactory;
  final Future<String?> Function() _tokenProvider;
  final Future<Position?> Function() _positionProvider;
  final _status = ValueNotifier(SocketConnectionStatus.idle);
  final _availableOrders = <String, Map<String, dynamic>>{};
  SocketTransport? _socket;
  Future<void>? _initializing;
  Timer? _recoveryTimer;
  Timer? _locationTimer;
  NewOrderCallback? _onOrderReceived;
  String? _token;
  int _generation = 0;
  int _connectionEpoch = 0;
  bool _shouldConnect = false;
  bool _disposed = false;
  bool _readingPosition = false;
  bool _driverRegistered = false;

  ValueListenable<SocketConnectionStatus> get connectionState => _status;
  SocketConnectionStatus get status => _status.value;
  bool get isConnected => !_disposed && _socket?.isConnected == true;
  Map<String, Map<String, dynamic>> get availableOrders =>
      Map.unmodifiable(_availableOrders);

  /// Installs the current consumer and starts connecting. Completion means the
  /// client is configured; [connectionState] reports the network handshake.
  Future<void> initialize(NewOrderCallback onOrderReceived) {
    if (_disposed) return Future.error(StateError('SocketService is disposed'));
    _onOrderReceived = onOrderReceived;
    _shouldConnect = true;
    return _ensureConnection();
  }

  /// Rechecks session auth and recovers an exhausted connection on app resume.
  /// Calling it while an unchanged session is connected does not reconnect.
  Future<void> retry() {
    if (_disposed || !_shouldConnect) return Future.value();
    return _ensureConnection(restartDisconnected: true);
  }

  Future<void> _ensureConnection({bool restartDisconnected = false}) {
    if (_initializing != null) return _initializing!;
    final generation = _generation;
    late final Future<void> pending;
    pending = _configure(generation, restartDisconnected).whenComplete(() {
      if (identical(_initializing, pending)) _initializing = null;
    });
    _initializing = pending;
    return pending;
  }

  Future<void> _configure(int generation, bool restartDisconnected) async {
    try {
      final token = (await _tokenProvider().timeout(operationTimeout))?.trim();
      if (!_active(generation)) return;
      if (token == null || token.isEmpty) {
        _closeTransport();
        _token = null;
        _availableOrders.clear();
        _setStatus(SocketConnectionStatus.unauthenticated);
        return;
      }
      if (_socket != null && token == _token) {
        if (isConnected || (!restartDisconnected && _socket!.isActive)) return;
      }

      final changedSession = _token != null && token != _token;
      _closeTransport();
      if (changedSession) _availableOrders.clear();
      _token = token;
      late final SocketTransport socket;
      socket = _transportFactory(serverUrl, {
        'transports': ['websocket'],
        'autoConnect': false,
        'forceNew': true,
        'reconnection': true,
        'reconnectionAttempts': 10,
        'reconnectionDelay': 1000,
        'reconnectionDelayMax': 30000,
        'randomizationFactor': 0.5,
        'timeout': operationTimeout.inMilliseconds,
        // Socket.IO invokes auth again on each namespace handshake, including
        // reconnects. Read storage then, rather than capturing the login token.
        'auth': (void Function(Map) complete) async {
          await _authenticate(socket, generation, complete);
        },
      });
      _socket = socket;
      _attachListeners(socket, generation);
      _setStatus(SocketConnectionStatus.connecting);
      socket.connect();
    } catch (_) {
      if (!_active(generation)) return;
      _closeTransport();
      _scheduleRecovery(generation);
      log('Socket setup failed; recovery scheduled', name: 'Socket');
    }
  }

  Future<void> _authenticate(SocketTransport socket, int generation,
      void Function(Map) complete) async {
    try {
      final token = (await _tokenProvider().timeout(operationTimeout))?.trim();
      if (!_current(socket, generation)) return;
      if (token == null || token.isEmpty) {
        _closeTransport();
        _token = null;
        _availableOrders.clear();
        _setStatus(SocketConnectionStatus.unauthenticated);
        return;
      }
      if (_token != token) _availableOrders.clear();
      _token = token;
      complete({'token': token});
    } catch (_) {
      if (!_current(socket, generation)) return;
      _closeTransport();
      _scheduleRecovery(generation);
    }
  }

  bool _active(int generation) =>
      !_disposed && _shouldConnect && generation == _generation;

  bool _current(SocketTransport socket, int generation) =>
      _active(generation) && identical(_socket, socket);

  void _attachListeners(SocketTransport socket, int generation) {
    socket.on('connect', (_) {
      if (!_current(socket, generation)) return;
      _recoveryTimer?.cancel();
      _recoveryTimer = null;
      _setStatus(SocketConnectionStatus.connected);
      _driverRegistered = false;
      final epoch = ++_connectionEpoch;
      unawaited(_sendPosition(socket, generation, epoch));
    });
    socket.on('disconnect', (_) {
      if (!_current(socket, generation)) return;
      ++_connectionEpoch;
      _locationTimer?.cancel();
      _locationTimer = null;
      // Also covers explicit server disconnects, which do not automatically
      // reconnect at Socket.IO namespace level.
      if (socket.isActive) {
        _setStatus(SocketConnectionStatus.reconnecting);
      } else {
        _scheduleRecovery(generation);
      }
    });
    socket.on('connect_error', (_) {
      if (!_current(socket, generation)) return;
      if (socket.isActive) {
        _setStatus(SocketConnectionStatus.reconnecting);
      } else {
        _scheduleRecovery(generation);
      }
    });
    // This client version emits namespace auth rejection as a socket 'error'.
    socket.on('error', (_) {
      if (_current(socket, generation) && !socket.isConnected) {
        _scheduleRecovery(generation);
      }
    });
    socket.onManager('reconnect_attempt', (_) {
      if (!_current(socket, generation)) return;
      _setStatus(SocketConnectionStatus.reconnecting);
    });
    socket.onManager('reconnect_failed', (_) {
      if (!_current(socket, generation)) return;
      _scheduleRecovery(generation);
    });
    socket.onManager('error', (_) {
      if (_current(socket, generation) && !socket.isActive) {
        _scheduleRecovery(generation);
      }
    });
    socket.on('newOrderAvailable', (data) {
      if (_current(socket, generation) && socket.isConnected) {
        _handleNewOrder(data);
      }
    });
  }

  void _scheduleRecovery(int generation) {
    if (!_active(generation) || _recoveryTimer?.isActive == true) return;
    _setStatus(SocketConnectionStatus.waitingForRetry);
    _recoveryTimer = Timer(recoveryDelay, () {
      _recoveryTimer = null;
      if (_active(generation) && !isConnected) {
        unawaited(_ensureConnection(restartDisconnected: true));
      }
    });
  }

  Future<void> _sendPosition(
      SocketTransport socket, int generation, int epoch) async {
    bool current() =>
        _current(socket, generation) &&
        socket.isConnected &&
        epoch == _connectionEpoch;
    if (!current()) return;
    if (_readingPosition) {
      _schedulePosition(socket, generation, epoch);
      return;
    }
    _readingPosition = true;
    try {
      final token = (await _tokenProvider().timeout(operationTimeout))?.trim();
      if (!current()) return;
      if (token == null || token.isEmpty || token != _token) {
        await _ensureConnection(restartDisconnected: true);
        return;
      }
      // The native provider has a time limit. Do not timeout this wrapper and
      // release the lock while an underlying GPS request is still running.
      final position = await _positionProvider();
      if (position == null || !current()) return;
      final latestToken =
          (await _tokenProvider().timeout(operationTimeout))?.trim();
      if (!current()) return;
      if (latestToken != token) {
        await _ensureConnection(restartDisconnected: true);
        return;
      }
      if (!position.latitude.isFinite ||
          !position.longitude.isFinite ||
          position.latitude.abs() > 90 ||
          position.longitude.abs() > 180) {
        return;
      }
      socket.emit(
          _driverRegistered ? 'updateLocationRealtime' : 'registerDriver', {
        'token': token,
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
      _driverRegistered = true;
    } catch (_) {
      log('Socket location update skipped', name: 'Socket');
    } finally {
      _readingPosition = false;
      if (current()) _schedulePosition(socket, generation, epoch);
    }
  }

  void _schedulePosition(SocketTransport socket, int generation, int epoch) {
    _locationTimer?.cancel();
    _locationTimer = Timer(locationInterval, () {
      _locationTimer = null;
      unawaited(_sendPosition(socket, generation, epoch));
    });
  }

  void _handleNewOrder(dynamic data) {
    try {
      final decoded = data is String ? jsonDecode(data) : data;
      if (decoded is! Map) return;
      final order = Map<String, dynamic>.from(decoded);
      final nested = order['order'];
      final status =
          order['status'] ?? (nested is Map ? nested['status'] : null);
      if (status != null && status != 'waiting_driver') return;
      final rawId =
          order['batch_id'] ?? (nested is Map ? nested['batch_id'] : null);
      if (rawId is! String && rawId is! num) return;
      final id = rawId.toString().trim();
      if (id.isEmpty || _availableOrders.containsKey(id)) return;
      order['batch_id'] = id;
      _availableOrders[id] = Map.unmodifiable(order);
      if (_availableOrders.length > 100) {
        _availableOrders.remove(_availableOrders.keys.first);
      }
      _onOrderReceived?.call(order);
    } catch (_) {
      log('Invalid socket order event ignored', name: 'Socket');
    }
  }

  /// Realtime notifications are best effort: never queue order mutations across
  /// sessions or replay them automatically after a network outage.
  bool emit(String event, dynamic data) {
    if (!isConnected) return false;
    _socket!.emit(event, data);
    return true;
  }

  bool cancelOrder({required String batchId, required String token}) =>
      emit('cancelOrder', {'batch_id': batchId, 'token': token});

  bool headingToPickup(
          {required String batchId,
          required String userId,
          required String token}) =>
      emit('headingToPickupBatch', {
        'batch_id': batchId,
        'user_id': userId,
        'token': token,
      });

  bool pickupBatchOrder(
          {required String batchId,
          required String userId,
          required String token}) =>
      emit('pickupBatchOrder', {
        'batch_id': batchId,
        'user_id': userId,
        'token': token,
      });

  bool startDeliveringMinOrder(
          {required int orderId,
          required String userId,
          required String token}) =>
      emit('startDeliveringMinOrder', {
        'order_id': orderId,
        'user_id': userId,
        'token': token,
      });

  bool completeMinOrder(
          {required String batchId,
          required int orderId,
          required String userId,
          required String token}) =>
      emit('completeMinOrder', {
        'batch_id': batchId,
        'order_id': orderId,
        'user_id': userId,
        'token': token,
      });

  bool faileOrderDelivery({required String batchId, required String token}) =>
      emit('failedDelivery', {'batch_id': batchId, 'token': token});

  void forgetOrder(String batchId) => _availableOrders.remove(batchId);

  /// Ends a login session. The service can be initialized for another user.
  void disconnect() {
    if (_disposed) return;
    _shouldConnect = false;
    ++_generation;
    _initializing = null;
    _closeTransport();
    _token = null;
    _onOrderReceived = null;
    _availableOrders.clear();
    _setStatus(SocketConnectionStatus.disconnected);
  }

  void _closeTransport() {
    ++_connectionEpoch;
    _recoveryTimer?.cancel();
    _recoveryTimer = null;
    _locationTimer?.cancel();
    _locationTimer = null;
    final socket = _socket;
    _socket = null;
    socket?.dispose();
    _driverRegistered = false;
  }

  void _setStatus(SocketConnectionStatus status) {
    if (!_disposed) _status.value = status;
  }

  /// Final disposal is idempotent, including after a previous disconnect.
  void dispose() {
    if (_disposed) return;
    disconnect();
    _status.value = SocketConnectionStatus.disposed;
    _disposed = true;
    _status.dispose();
  }

  static Future<String?> _storedToken() async =>
      (await SharedPreferences.getInstance()).getString('accessToken');

  static Future<Position?> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      return null;
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }
}
