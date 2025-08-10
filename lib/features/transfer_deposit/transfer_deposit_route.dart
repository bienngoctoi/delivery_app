import 'package:delivery_app/features/transfer_deposit/transfer_deposit_screen.dart';
import 'package:go_router/go_router.dart';

class TransferDepositRoute {
  TransferDepositRoute._();
  static const routeName = '/main-screen/transfer_deposit';
  static final routes = [
    GoRoute(
      path: "transfer_deposit",
      name: routeName,
      builder: (_, state) {
        final extra = state.extra as Map<String, dynamic>;
        final depositWallet = extra['depositWallet'];
        final earningWallet = extra['earningWallet'];
        return TransferDepositScreen(
          depositWallet: depositWallet,
          earningWallet: earningWallet,
        );
      },
      routes: const [],
    )
  ];
}
