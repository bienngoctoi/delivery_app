import 'package:delivery_app/features/reset_password/reset_password_route.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_screen.dart';
import 'package:go_router/go_router.dart';

class VerifyForgotRoute {
  VerifyForgotRoute._();
  static const verifyForgotRoute =
      '/login-screen/phone-forgot-pass/verify-forgot';

  static final routes = [
    GoRoute(
      path: "verify-forgot",
      name: verifyForgotRoute,
      builder: (_, state) {
        return VerifyForgotScreen(phone: state.extra.toString());
      },
      routes: [...ResetPasswordRoute.routes],
    )
  ];
}
