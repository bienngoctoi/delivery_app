import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/features/setting_service/setting_service_screen.dart';
import 'package:go_router/go_router.dart';

class SettingServiceRoute {
  SettingServiceRoute._();
  //
  static const routeName = '/main-screen/setting-service';

  //
  static final routes = [
    GoRoute(
      path: "setting-service",
      name: routeName,
      builder: (_, state) {
        return SettingServiceScreen(
          driverData: state.extra as ProfileDriverData,
        );
      },
      routes: const [],
    )
  ];
}
