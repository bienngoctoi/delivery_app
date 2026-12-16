import 'package:delivery_app/app/app_config.dart';
import 'package:delivery_app/core/environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final environment in Env.values) {
    test('uses the available IP socket endpoint for ${environment.name}', () {
      expect(
        AppConfig.socketUrl(environment, overrideUrl: ''),
        'http://103.216.119.162:3033',
      );
    });
  }

  for (final url in [
    'http://103.216.119.162:3033',
    'https://socket.example.com',
    'ws://localhost:3033',
    'wss://socket.example.com/driver',
  ]) {
    test('allows a configured socket endpoint: $url', () {
      expect(AppConfig.socketUrl(Env.production, overrideUrl: url), url);
    });
  }

  for (final url in [
    '103.216.119.162:3033',
    'ftp://socket.example.com',
    'https:///driver',
    'https://user:password@socket.example.com',
    'https://invalid host',
  ]) {
    test('rejects an invalid socket endpoint: $url', () {
      expect(
        () => AppConfig.socketUrl(Env.production, overrideUrl: url),
        throwsArgumentError,
      );
    });
  }
}
