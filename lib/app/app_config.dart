import '../core/environment.dart';

class AppConfig {
  // final urlSocket = 'http://103.216.119.162:3034'; //development
  final urlSocket = 'http://103.216.119.162:3033'; //production
  // final urlSocket = 'http://103.216.119.162:3035'; staging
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
