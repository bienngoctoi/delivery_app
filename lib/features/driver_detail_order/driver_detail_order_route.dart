import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/driver_detail_order/driver_detail_order_screen.dart';
import 'package:go_router/go_router.dart';

class DriverDetailOrderRoute {
  DriverDetailOrderRoute._();

  static const routeName = '/main-screen/driver_order/driver_detail_order';

  static final routes = [
    GoRoute(
      path: "driver_detail_order",
      name: routeName,
      builder: (_, state) {
        final orderHdr = state.extra as DetailOrderModel;
        return DriverDetailOrderScreen(orderHdr: orderHdr);
      },
      routes: const [],
    )
  ];
}
