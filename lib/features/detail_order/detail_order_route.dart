import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/detail_order/detail_order_screen.dart';
import 'package:delivery_app/features/image_complete_order/image_complete_order_route.dart';
import 'package:delivery_app/features/image_package/image_package_route.dart';
import 'package:delivery_app/features/map_navigation/order_map_navigation_route.dart';
import 'package:go_router/go_router.dart';

class DetailOrderRoute {
  DetailOrderRoute._();

  static const routeName = '/detail_order';

  static final routes = [
    GoRoute(
      path: "detail_order",
      name: routeName,
      builder: (_, state) {
        final orderHdr = state.extra as DetailOrderModel;

        return DetailOrderScreen(
          orderHdr: orderHdr,
        );
      },
      routes: [
        ...OrderMapNavigationRoute.routes,
        ...ImagePackageRoute.routes,
        ...ImageCompleteOrderRoute.routes
      ],
    )
  ];
}
