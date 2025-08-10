import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_screen.dart';
import 'package:go_router/go_router.dart';

class DetailBatchRoute {
  DetailBatchRoute._();

  static const routeName = 'detail_batch';

  static final routes = [
    GoRoute(
      path: "detail_batch",
      name: routeName,
      builder: (_, state) {
        final orderHdr = state.extra as DetailBatchModel;
        return DetailBatchScreen(batchHdr: orderHdr);
      },
    )
  ];
}
