import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_screen.dart';
import 'package:go_router/go_router.dart';

class VerifyPhoneRoute {
  VerifyPhoneRoute._();

  static const route = '/login-screen/sign-up/verify_phone_route';

  static final routes = [
    GoRoute(
        path: "verify_phone_route",
        name: route,
        builder: (_, state) {
          final args = state.extra as VerifyPhoneArguments;
          return VerifyPhoneScreen(
            phone: args.phone,
            email: args.email,
            password: args.password,
          );
        },
        routes: []),
  ];
}
