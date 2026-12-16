import 'package:socket_io_client/socket_io_client.dart' as io;

typedef SocketTransportFactory = SocketTransport Function(
  String url,
  Map<String, dynamic> options,
);

/// Keeps the connection lifecycle testable without opening a native socket.
abstract interface class SocketTransport {
  bool get isConnected;
  bool get isActive;
  void on(String event, void Function(dynamic) listener);
  void onManager(String event, void Function(dynamic) listener);
  void connect();
  void emit(String event, dynamic data);
  void dispose();
}

class SocketIoTransport implements SocketTransport {
  SocketIoTransport(String url, Map<String, dynamic> options)
      : _socket = io.io(url, options);

  final io.Socket _socket;
  final List<void Function()> _managerSubscriptions = [];

  @override
  bool get isConnected => _socket.connected;

  @override
  bool get isActive => _socket.active;

  @override
  void on(String event, void Function(dynamic) listener) {
    _socket.on(event, listener);
  }

  @override
  void onManager(String event, void Function(dynamic) listener) {
    _managerSubscriptions.add(_socket.io.on(event, listener));
  }

  @override
  void connect() => _socket.connect();

  @override
  void emit(String event, dynamic data) => _socket.emit(event, data);

  @override
  void dispose() {
    for (final cancel in _managerSubscriptions) {
      cancel();
    }
    _managerSubscriptions.clear();
    _socket.dispose();
  }
}
