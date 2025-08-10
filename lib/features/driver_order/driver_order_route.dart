import 'package:delivery_app/features/driver_detail_order/driver_detail_order_route.dart';
import 'package:delivery_app/features/driver_order/driver_order_screen.dart';
import 'package:go_router/go_router.dart';

class DriverOrderRoute {
  DriverOrderRoute._();

  static const routeName = '/main-screen/driver_order';

  static final routes = [
    GoRoute(
      path: "driver_order",
      name: routeName,
      builder: (_, state) {
        return const DriverOrderScreen();
      },
      routes: [
        ...DriverDetailOrderRoute.routes,
      ],
    )
  ];
}
