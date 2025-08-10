import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/image_complete_order/image_complete_order_screen.dart';
import 'package:go_router/go_router.dart';

class ImageCompleteOrderRoute {
  static const routeName = 'image_complete_order_route';

  static final routes = [
    GoRoute(
      path: routeName,
      name: routeName,
      builder: (context, state) {
        return ImageCompleteOrderScreen(
          order: state.extra as DetailOrderModel,
        );
      },
      routes: const [],
    ),
  ];
}
