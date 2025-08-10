import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_route.dart';
import 'package:go_router/go_router.dart';
import 'package:delivery_app/features/sign_up/sign_up_screen.dart';

class SignUpRoutes {
  SignUpRoutes._();
  //
  static const signUp = '/login-screen/sign-up';

  //
  static final routes = [
    GoRoute(
      path: "sign-up",
      name: signUp,
      builder: (_, state) => const SignUpScreen(),
      routes: [...VerifyPhoneRoute.routes],
    )
  ];
}
