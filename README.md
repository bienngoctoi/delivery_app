## Getting Started

flutter clean && flutter pub get

flutter run 

## code generate retrofit
flutter pub run build_runner build --delete-conflicting-outputs

## build apk dev
flutter build apk --flavor development -t lib/main_development.dart

 ## build apk qc
flutter build apk --flavor qc -t lib/main_qc.dart

 ## build apk staging
flutter build apk --flavor staging -t lib/main_staging.dart

 ## build apk Production
flutter build apk --flavor production -t lib/main_production.dart

 ## build appbundle Production
flutter build appbundle --flavor production -t lib/main_production.dart

## Socket endpoint

Every flavor currently uses the available endpoint `http://103.216.119.162:3033`. No TLS endpoint has been provided, so traffic to this server is still unencrypted. Client configuration cannot add TLS support to a server.

To supply an environment-specific endpoint at build or launch time:

```sh
flutter run --flavor development -t lib/main_development.dart --dart-define=SOCKET_URL=http://103.216.119.162:3033
```

Use the same SOCKET_URL argument with flutter build when an actual replacement server becomes available. The URL must use http, https, ws or wss, include a host, and contain no embedded credentials. Tokens are read from session storage rather than URL arguments.

Android cleartext permission and the iOS ATS exception are restricted to the existing host 103.216.119.162; HTTPS hosts retain the platform trust requirements. If an override uses another cleartext host, add an equivalent host-specific platform exception. Do not disable certificate validation or allow cleartext globally.

The Android exception is in android/app/src/main/res/xml/network_security_config.xml. The iOS per-IP exception is in ios/Runner/Info.plist; iOS 17 and later require explicit IP exceptions, while the supported iOS 12–16 versions already allow IP addresses by default.

## Socket lifecycle

SocketService installs listeners before connecting and shares one initialization operation across concurrent callers. Connection state is available through connectionState/status; completing initialize means setup has finished, not that the network handshake succeeded.

Socket.IO handles transport interruptions with up to 10 retries, a 1-second initial delay, a 30-second maximum delay, jitter, and a 15-second connection timeout. The service waits for those retries to finish before starting a recovery attempt after another 30 seconds. It also schedules recovery after setup errors or server namespace disconnects. MainScreen calls retry when the app resumes and shows a connection indicator with a manual retry action.

Each authentication handshake reads the current session token. Token changes replace the connection or update handshake authentication, and missing tokens stop the unauthenticated connection. Both logout Cubits await token removal and disconnect through DI; disconnect cancels timers, disposes transport listeners, clears order data, and invalidates pending work. A later login can initialize a fresh session. Final dispose is idempotent.

GPS requests run one at a time after connect and between location updates. The native location request has a 10-second time limit. Each new connection sends registerDriver before updateLocationRealtime; token and connection identity are checked again after GPS completes. The socket service checks existing location permission and does not repeatedly prompt for permission in the update loop.

Incoming orders support JSON strings and map payloads with top-level or nested batch IDs. Invalid payloads are ignored, duplicate IDs are suppressed within a bounded session cache, and MainScreen queues order dialogs one at a time. The REST acceptance result determines whether an order was accepted; the app does not also submit a socket acceptOrder mutation. Other realtime notifications remain best effort and are not queued or automatically replayed across outages or login sessions.

Tests use a fake transport and repository to cover retry recovery, token races, logout cleanup, location concurrency, payload handling, and acceptance behavior. They do not confirm the live server's event schema, Socket.IO version, or network reachability. A foreground Dart timer and lifecycle resume handling do not guarantee continuous delivery while Android/iOS suspends or terminates the app; that requires a separate background execution/push design and device verification. The app does not promise missed-event replay without a matching backend protocol.
