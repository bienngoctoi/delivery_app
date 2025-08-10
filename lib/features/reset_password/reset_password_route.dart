import 'package:delivery_app/features/reset_password/reset_password_screen.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordRoute {
  ResetPasswordRoute._();
  static const resetPass =
      '/login-screen/phone-forgot-pass/verify-forgot/reset-password';

  static final routes = [
    GoRoute(
      path: "reset-password",
      name: resetPass,
      builder: (_, state) {
        final args = state.extra as ResetPassArguments;

        return ResetPasswordScreen(phone: args.phone, otp: args.otp);
      },
      routes: [],
    )
  ];
}
