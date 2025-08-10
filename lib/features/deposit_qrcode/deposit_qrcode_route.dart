import 'package:delivery_app/data/models/generate_qr_model_response.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_screen.dart';
import 'package:go_router/go_router.dart';

class DepositQrcodeRoute {
  DepositQrcodeRoute._();
  static const routeName = '/main-screen/deposit/deposit_qrcode';
  static final routes = [
    GoRoute(
      path: "deposit_qrcode",
      name: routeName,
      builder: (_, state) {
        final qrModel = state.extra as GenerateQrModel;

        return DepositQrcodeScreen(qrModel: qrModel);
      },
      routes: const [],
    )
  ];
}
