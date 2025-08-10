import 'package:delivery_app/features/driver_income/driver_icome_screen.dart';
import 'package:go_router/go_router.dart';

class DriverIncomeRoutes {
  DriverIncomeRoutes._();
  //
  static const routeName = '/main-screen/driver_income_route';

  //
  static final routes = [
    GoRoute(
      path: "driver_income_route",
      name: routeName,
      builder: (_, state) {
        return const DriverIncomeScreen();
      },
      routes: const [],
    )
  ];
}
