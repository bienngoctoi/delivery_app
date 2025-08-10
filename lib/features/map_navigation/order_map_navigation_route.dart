import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/map_navigation/order_map_navigation_screen.dart';
import 'package:go_router/go_router.dart';

class OrderMapNavigationRoute {
  static const routeName = 'order_map_navigation';

  static final routes = [
    GoRoute(
      path: routeName,
      name: routeName,
      builder: (context, state) {
        return OrderMapNavigationScreen(
          order: state.extra as DetailOrderModel,
        );
      },
      routes: const [],
    ),
  ];
}
