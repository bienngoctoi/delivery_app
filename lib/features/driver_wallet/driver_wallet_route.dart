import 'package:delivery_app/features/deposit/deposit_route.dart';
import 'package:delivery_app/features/driver_wallet/driver_wallet_screen.dart';
import 'package:delivery_app/features/transfer_deposit/transfer_deposit_route.dart';
import 'package:go_router/go_router.dart';

class DriverWalletRoute {
  DriverWalletRoute._();

  static const routeName = '/main-screen/driver_wallet';

  static final routes = [
    GoRoute(
      path: "driver_wallet",
      name: routeName,
      builder: (_, state) {
        return const DriverWalletScreen();
      },
      routes: [...DepositRoute.routes, ...TransferDepositRoute.routes],
    )
  ];
}
