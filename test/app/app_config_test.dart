import 'package:delivery_app/app/app_config.dart';
import 'package:delivery_app/core/environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const socketUrls = <Env, String>{
    Env.development: 'http://103.216.119.162:3033',
    Env.qc: 'http://103.216.119.162:3034',
    Env.staging: 'http://103.216.119.162:3035',
    Env.production: 'http://103.216.119.162:3036',
  };

  for (final entry in socketUrls.entries) {
    test('uses the socket endpoint for ${entry.key.name}', () {
      expect(
        AppConfig.socketUrl(entry.key, overrideUrl: ''),
        entry.value,
      );
    });

    test(
        'uses the environment endpoint for a blank override: ${entry.key.name}',
        () {
      expect(
        AppConfig.socketUrl(entry.key, overrideUrl: '  '),
        entry.value,
      );
    });

    test('an explicit override takes priority for ${entry.key.name}', () {
      expect(
        AppConfig.socketUrl(
          entry.key,
          overrideUrl: ' https://socket.example.com/custom ',
        ),
        'https://socket.example.com/custom',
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
