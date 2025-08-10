import 'package:delivery_app/features/deposit/deposit_screen.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_route.dart';
import 'package:go_router/go_router.dart';

class DepositRoute {
  DepositRoute._();
  static const routeName = '/main-screen/deposit';
  static final routes = [
    GoRoute(
      path: "deposit",
      name: routeName,
      builder: (_, state) {
        return const DepositScreen();
      },
      routes: [...DepositQrcodeRoute.routes],
    )
  ];
}
