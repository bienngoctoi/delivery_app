import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_screen.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_route.dart';
import 'package:go_router/go_router.dart';

class PhoneForgotPassRoute {
  PhoneForgotPassRoute._();
  static const phoneForgotPass = '/login-screen/phone-forgot-pass';

  static final routes = [
    GoRoute(
      path: "phone-forgot-pass",
      name: phoneForgotPass,
      builder: (_, state) => const PhoneForgotPassScreen(),
      routes: [...VerifyForgotRoute.routes],
    )
  ];
}
