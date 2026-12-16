import '../core/environment.dart';

class AppConfig {
  /// The currently available socket endpoint is shared by every environment.
  /// Supply SOCKET_URL at build time when an environment gets its own endpoint.
  static String socketUrl(
    Env environment, {
    String overrideUrl = const String.fromEnvironment('SOCKET_URL'),
  }) {
    final String fallback;
    switch (environment) {
      case Env.development:
      case Env.qc:
      case Env.staging:
      case Env.production:
        fallback = 'http://103.216.119.162:3033';
    }

    final url = overrideUrl.trim().isEmpty ? fallback : overrideUrl.trim();
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !const {'http', 'https', 'ws', 'wss'}.contains(uri.scheme) ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        RegExp(r'\s').hasMatch(url)) {
      throw ArgumentError(
        'SOCKET_URL must be an http, https, ws or wss URL with a host and no credentials.',
      );
    }
    return uri.toString();
  }

  static String baseUrl(Env env) {
    switch (env) {
      case Env.development:
        return 'http://103.216.119.162:8002';

      case Env.qc:
        return 'https://qc.vn';

      case Env.staging:
        return 'https://staging.vn';

      case Env.production:
        return 'https://api.deligo.vn';
    }
  }
}
