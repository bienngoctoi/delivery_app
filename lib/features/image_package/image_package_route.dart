import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/image_package/image_package_screen.dart';
import 'package:go_router/go_router.dart';

class ImagePackageRoute {
  static const routeName = 'image_package_route';

  static final routes = [
    GoRoute(
      path: routeName,
      name: routeName,
      builder: (context, state) {
        return ImagePackageScreen(
          detailBatch: state.extra as DetailBatchModel,
        );
      },
      routes: const [],
    ),
  ];
}
