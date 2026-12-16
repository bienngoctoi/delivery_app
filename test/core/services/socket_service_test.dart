import 'dart:async';
import 'dart:convert';

import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/core/services/socket_transport.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class _Emission {
  _Emission(this.event, this.data);

  final String event;
  final dynamic data;
}

class _Transport implements SocketTransport {
  _Transport(this.url, this.options);

  final String url;
  final Map<String, dynamic> options;
  final listeners = <String, List<void Function(dynamic)>>{};
  final managerListeners = <String, List<void Function(dynamic)>>{};
  final emissions = <_Emission>[];
  int connectCalls = 0;
  int disposeCalls = 0;
  bool _connected = false;
  bool _active = false;

  @override
  bool get isConnected => _connected;

  // Also describes a disconnected socket whose manager is still retrying.
  @override
  bool get isActive => _active;

  @override
  void on(String event, void Function(dynamic) listener) {
    listeners.putIfAbsent(event, () => []).add(listener);
  }

  @override
  void onManager(String event, void Function(dynamic) listener) {
    managerListeners.putIfAbsent(event, () => []).add(listener);
  }

  @override
  void connect() {
    connectCalls++;
    _active = true;
  }

  @override
  void emit(String event, dynamic data) =>
      emissions.add(_Emission(event, data));

  @override
  void dispose() {
    disposeCalls++;
    _active = false;
    _connected = false;
    listeners.clear();
    managerListeners.clear();
  }

  void receive(String event, [dynamic data]) {
    if (event == 'connect') {
      _active = true;
      _connected = true;
    } else if (event == 'disconnect') {
      _connected = false;
      if (data == 'io server disconnect') _active = false;
    }
    for (final listener in [...?listeners[event]]) {
      listener(data);
    }
  }

  void receiveManager(String event, [dynamic data]) {
    if (event == 'reconnect_failed') _active = false;
    for (final listener in [...?managerListeners[event]]) {
      listener(data);
    }
  }

  Future<void> authenticate(void Function(Map) complete) async {
    final dynamic authenticate = options['auth'];
    await authenticate(complete);
  }
}

class _Factory {
  final clients = <_Transport>[];

  SocketTransport create(String url, Map<String, dynamic> options) {
    final client = _Transport(url, options);
    clients.add(client);
    return client;
  }
}

Position _position(double latitude, double longitude) => Position(
      latitude: latitude,
      longitude: longitude,
      timestamp: DateTime.utc(2026),
      accuracy: 1,
      altitude: 0,
      altitudeAccuracy: 1,
      heading: 0,
      headingAccuracy: 1,
      speed: 0,
      speedAccuracy: 1,
    );

void main() {
  late _Factory factory;
  late SocketService service;

  SocketService createService({
    Future<String?> Function()? tokenProvider,
    Future<Position?> Function()? positionProvider,
    Duration locationInterval = const Duration(seconds: 10),
    Duration recoveryDelay = const Duration(seconds: 30),
    Duration operationTimeout = const Duration(seconds: 15),
  }) {
    factory = _Factory();
    service = SocketService(
      serverUrl: 'http://socket.example.test:3033',
      transportFactory: factory.create,
      tokenProvider: tokenProvider ?? () async => 'session-a',
      positionProvider: positionProvider ?? () async => null,
      locationInterval: locationInterval,
      recoveryDelay: recoveryDelay,
      operationTimeout: operationTimeout,
    );
    addTearDown(service.dispose);
    return service;
  }

  testWidgets(
      'concurrent initialize calls share one client and latest consumer',
      (tester) async {
    final token = Completer<String?>();
    createService(tokenProvider: () => token.future);
    final oldOrders = <Map<String, dynamic>>[];
    final currentOrders = <Map<String, dynamic>>[];

    final first = service.initialize(oldOrders.add);
    final second = service.initialize(currentOrders.add);
    token.complete('session-a');
    await Future.wait([first, second]);

    expect(factory.clients, hasLength(1));
    final client = factory.clients.single;
    expect(client.connectCalls, 1);
    expect(client.options['autoConnect'], isFalse);
    expect(client.options['forceNew'], isTrue);
    expect(service.status, SocketConnectionStatus.connecting);
    expect(service.emit('acceptOrder', {}), isFalse);

    client.receive('connect');
    await tester.pump();
    client.receive('newOrderAvailable', {
      'batch_id': 'one',
      'status': 'waiting_driver',
    });
    expect(oldOrders, isEmpty);
    expect(currentOrders, hasLength(1));
    expect(service.status, SocketConnectionStatus.connected);
    service.dispose();
  });

  testWidgets(
      'setup failure can retry instead of locking future initialization',
      (tester) async {
    var tokenReads = 0;
    createService(tokenProvider: () async {
      if (tokenReads++ == 0) throw StateError('storage unavailable');
      return 'session-a';
    });

    await service.initialize((_) {});
    expect(factory.clients, isEmpty);
    expect(service.status, SocketConnectionStatus.waitingForRetry);

    await tester.pump(const Duration(seconds: 30));
    expect(factory.clients, hasLength(1));
    expect(factory.clients.single.connectCalls, 1);
    service.dispose();
  });

  testWidgets('recovers exhausted retries and logout cancels later recovery',
      (tester) async {
    createService();
    await service.initialize((_) {});
    final initial = factory.clients.single;
    initial.receive('connect');
    await tester.pump();
    initial.receive('disconnect', 'transport close');
    initial.receiveManager('reconnect_attempt', 1);
    expect(service.status, SocketConnectionStatus.reconnecting);
    initial.receiveManager('reconnect_failed');
    expect(service.status, SocketConnectionStatus.waitingForRetry);

    await tester.pump(const Duration(seconds: 30));
    expect(factory.clients, hasLength(2));
    expect(initial.disposeCalls, 1);
    final recovered = factory.clients.last;
    expect(recovered.connectCalls, 1);

    recovered.receiveManager('reconnect_failed');
    expect(service.status, SocketConnectionStatus.waitingForRetry);
    service.disconnect();
    expect(recovered.disposeCalls, 1);
    expect(service.status, SocketConnectionStatus.disconnected);
    await tester.pump(const Duration(minutes: 2));
    expect(factory.clients, hasLength(2));
    await service.retry();
    expect(factory.clients, hasLength(2));
    service.dispose();
  });

  testWidgets(
      'successful reconnect cancels pending recovery and retains handlers',
      (tester) async {
    createService();
    await service.initialize((_) {});
    final client = factory.clients.single;
    client.receive('connect_error', 'offline');
    client.receiveManager('reconnect_attempt', 1);
    client.receive('connect');
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    await service.retry();
    expect(factory.clients, hasLength(1));
    expect(service.status, SocketConnectionStatus.connected);
    expect(client.listeners['newOrderAvailable'], hasLength(1));
    expect(client.disposeCalls, 0);
    service.dispose();
  });

  testWidgets(
      'missing session does not connect and handshakes read latest token',
      (tester) async {
    String? token;
    createService(tokenProvider: () async => token);
    await service.initialize((_) {});
    expect(service.status, SocketConnectionStatus.unauthenticated);
    expect(factory.clients, isEmpty);

    token = 'session-a';
    await service.retry();
    final client = factory.clients.single;
    token = 'session-b';
    Map? auth;
    await client.authenticate((value) => auth = value);
    expect(auth, {'token': 'session-b'});

    token = null;
    var completedWithoutSession = false;
    await client.authenticate((_) => completedWithoutSession = true);
    expect(completedWithoutSession, isFalse);
    expect(service.status, SocketConnectionStatus.unauthenticated);
    expect(client.disposeCalls, 1);
    service.dispose();
  });

  testWidgets('changed login session replaces transport and clears old orders',
      (tester) async {
    var token = 'session-a';
    createService(tokenProvider: () async => token);
    final orders = <Map<String, dynamic>>[];
    await service.initialize(orders.add);
    final oldClient = factory.clients.single;
    final staleListener = oldClient.listeners['newOrderAvailable']!.single;
    oldClient.receive('connect');
    await tester.pump();
    oldClient.receive('newOrderAvailable', {'batch_id': 'old-session'});
    expect(service.availableOrders, hasLength(1));

    token = 'session-b';
    await service.retry();
    expect(oldClient.disposeCalls, 1);
    expect(factory.clients, hasLength(2));
    expect(service.availableOrders, isEmpty);
    staleListener({'batch_id': 'late-event'});
    expect(orders, hasLength(1));
    service.dispose();
  });

  testWidgets('late token read after logout cannot recreate an old session',
      (tester) async {
    final oldToken = Completer<String?>();
    var reads = 0;
    createService(tokenProvider: () {
      return reads++ == 0 ? oldToken.future : Future.value('session-b');
    });

    final oldInitialization = service.initialize((_) {});
    service.disconnect();
    await service.initialize((_) {});
    expect(factory.clients, hasLength(1));
    oldToken.complete('session-a');
    await oldInitialization;
    expect(factory.clients, hasLength(1));
    Map? auth;
    await factory.clients.single.authenticate((value) => auth = value);
    expect(auth, {'token': 'session-b'});
    service.dispose();
  });

  testWidgets('transport retry stays with the manager until attempts exhaust',
      (tester) async {
    createService();
    await service.initialize((_) {});
    final client = factory.clients.single;
    client.receive('connect');
    await tester.pump();
    client.receive('disconnect', 'transport close');
    client.receiveManager('reconnect_attempt', 1);

    await tester.pump(const Duration(minutes: 1));
    expect(factory.clients, hasLength(1));
    expect(client.disposeCalls, 0);
    expect(service.status, SocketConnectionStatus.reconnecting);

    client.receiveManager('reconnect_failed');
    await tester.pump(const Duration(seconds: 30));
    expect(factory.clients, hasLength(2));
    expect(client.disposeCalls, 1);
    service.dispose();
  });

  testWidgets('late auth response cannot affect a replacement transport',
      (tester) async {
    final staleToken = Completer<String?>();
    var reads = 0;
    createService(tokenProvider: () {
      reads++;
      if (reads == 2) return staleToken.future;
      return Future.value(reads == 1 ? 'session-a' : 'session-b');
    });
    await service.initialize((_) {});
    final oldClient = factory.clients.single;
    var staleAuthCompleted = false;
    final authenticating =
        oldClient.authenticate((_) => staleAuthCompleted = true);
    await service.retry();
    expect(factory.clients, hasLength(2));
    staleToken.complete('session-a');
    await authenticating;

    expect(staleAuthCompleted, isFalse);
    expect(oldClient.disposeCalls, 1);
    Map? auth;
    await factory.clients.last.authenticate((value) => auth = value);
    expect(auth, {'token': 'session-b'});
    service.dispose();
  });

  testWidgets('late handshake token after logout cannot authenticate socket',
      (tester) async {
    final pendingToken = Completer<String?>();
    var reads = 0;
    createService(tokenProvider: () {
      return reads++ == 0 ? Future.value('session-a') : pendingToken.future;
    });
    await service.initialize((_) {});
    final client = factory.clients.single;
    var authCompleted = false;
    final authenticating = client.authenticate((_) => authCompleted = true);
    service.disconnect();
    pendingToken.complete('session-a');
    await authenticating;

    expect(authCompleted, isFalse);
    expect(client.disposeCalls, 1);
    expect(service.status, SocketConnectionStatus.disconnected);
    service.dispose();
    service.dispose();
    expect(client.disposeCalls, 1);
    expect(service.status, SocketConnectionStatus.disposed);
    await expectLater(service.initialize((_) {}), throwsStateError);
  });

  testWidgets('slow GPS work never overlaps or emits after logout',
      (tester) async {
    final pendingPosition = Completer<Position?>();
    var locationReads = 0;
    createService(
      positionProvider: () {
        locationReads++;
        return pendingPosition.future;
      },
      locationInterval: const Duration(seconds: 1),
    );
    await service.initialize((_) {});
    final client = factory.clients.single;
    client.receive('connect');
    await tester.pump();
    expect(locationReads, 1);
    await tester.pump(const Duration(seconds: 5));
    expect(locationReads, 1);

    service.disconnect();
    pendingPosition.complete(_position(10, 106));
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(client.emissions, isEmpty);
    expect(locationReads, 1);
    expect(factory.clients, hasLength(1));
    service.dispose();
  });

  for (final changedToken in <String?>['session-b', null]) {
    testWidgets(
        'token change during GPS prevents old-session location emit: '
        '$changedToken', (tester) async {
      String? token = 'session-a';
      final pendingPosition = Completer<Position?>();
      createService(
        tokenProvider: () async => token,
        positionProvider: () => pendingPosition.future,
      );
      await service.initialize((_) {});
      final oldClient = factory.clients.single;
      oldClient.receive('connect');
      await tester.pump();

      token = changedToken;
      pendingPosition.complete(_position(10, 106));
      await tester.pump();
      expect(oldClient.emissions, isEmpty);
      expect(oldClient.disposeCalls, 1);
      if (changedToken == null) {
        expect(factory.clients, hasLength(1));
        expect(service.status, SocketConnectionStatus.unauthenticated);
      } else {
        expect(factory.clients, hasLength(2));
        Map? auth;
        await factory.clients.last.authenticate((value) => auth = value);
        expect(auth, {'token': changedToken});
      }
      service.dispose();
    });
  }

  testWidgets('server namespace disconnect is recovered without manager retry',
      (tester) async {
    createService();
    await service.initialize((_) {});
    final client = factory.clients.single;
    client.receive('connect');
    await tester.pump();
    client.receive('disconnect', 'io server disconnect');
    expect(service.status, SocketConnectionStatus.waitingForRetry);
    expect(service.isConnected, isFalse);

    await tester.pump(const Duration(seconds: 29));
    expect(factory.clients, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(factory.clients, hasLength(2));
    expect(client.disposeCalls, 1);
    expect(factory.clients.last.connectCalls, 1);
    service.dispose();
  });

  testWidgets(
      'each connection registers driver before periodic location updates',
      (tester) async {
    createService(positionProvider: () async => _position(10, 106));
    await service.initialize((_) {});
    final client = factory.clients.single;
    client.receive('connect');
    await tester.pump();
    expect(client.emissions.single.event, 'registerDriver');
    expect(client.emissions.single.data, {
      'token': 'session-a',
      'latitude': 10.0,
      'longitude': 106.0,
    });

    await tester.pump(const Duration(seconds: 10));
    expect(client.emissions.map((entry) => entry.event),
        ['registerDriver', 'updateLocationRealtime']);

    client.receive('disconnect', 'transport close');
    client.receive('connect');
    await tester.pump();
    expect(client.emissions.last.event, 'registerDriver');
    service.dispose();
  });

  testWidgets('ignores invalid order data and deduplicates nested numeric IDs',
      (tester) async {
    createService();
    final orders = <Map<String, dynamic>>[];
    await service.initialize(orders.add);
    final client = factory.clients.single;
    client.receive('connect');
    await tester.pump();

    for (final malformed in [
      null,
      false,
      ['not an order'],
      '{invalid JSON',
      <Object, dynamic>{1: 'invalid keys'},
      {'batch_id': null},
      {'batch_id': ''},
      {'batch_id': 'finished', 'status': 'delivered'},
      {'batch_id': <dynamic>[]},
    ]) {
      client.receive('newOrderAvailable', malformed);
    }
    expect(orders, isEmpty);

    client.receive('newOrderAvailable', {
      'order': {'batch_id': 123, 'status': 'waiting_driver'},
    });
    client.receive(
        'newOrderAvailable',
        jsonEncode({
          'batch_id': '123',
          'status': 'waiting_driver',
        }));
    expect(orders, hasLength(1));
    expect(orders.single['batch_id'], '123');
    expect(service.availableOrders.keys, ['123']);
    expect(() => service.availableOrders.clear(), throwsUnsupportedError);

    service.disconnect();
    expect(service.availableOrders, isEmpty);
    expect(client.listeners, isEmpty);
    expect(client.managerListeners, isEmpty);
    expect(service.emit('cancelOrder', {'batch_id': '123'}), isFalse);
    service.dispose();
  });
}
