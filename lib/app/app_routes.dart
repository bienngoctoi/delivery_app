import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/features/deposit/deposit_route.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_route.dart';
import 'package:delivery_app/features/detail_order/detail_order_route.dart';
import 'package:delivery_app/features/driver_income/driver_income_routes.dart';
import 'package:delivery_app/features/driver_order/driver_order_route.dart';
import 'package:delivery_app/features/edit_profile/edit_profile_route.dart';
import 'package:delivery_app/features/login/login_screen.dart';
import 'package:delivery_app/features/main/main_screen.dart';
import 'package:delivery_app/features/onboarding/onboarding_screen.dart';
import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_route.dart';
import 'package:delivery_app/features/setting_service/setting_service_route.dart';
import 'package:delivery_app/features/sign_up/sign_up_routes.dart';
import 'package:delivery_app/features/splash/splash_screen.dart';
import 'package:delivery_app/features/transfer_deposit/transfer_deposit_route.dart';
import 'package:delivery_app/features/upload_kyc/upload_kyc_screen.dart';
import 'package:go_router/go_router.dart';

final navigatorKey = GlobalKey<NavigatorState>();

class AppRoutes {
  //
  static const root = 'root';
  static const splash = 'splash';
  static const mainScreen = '/main-screen';
  static const notFound = 'notFound';
  static const loginScreen = '/login-screen';
  static const signUpScreen = '/signup';
  static const onboardingScreen = '/onboarding';
  static const kycVerifyScreen = '/kyc_verify';

  //

  static final routes = GoRouter(
    navigatorKey: navigatorKey,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
        routes: const [],
      ),
      GoRoute(
          path: "/onboarding",
          builder: (context, state) => const OnboardingScreen(),
          routes: const []),
      GoRoute(
        path: '/login-screen',
        name: loginScreen,
        builder: (context, state) => const LoginScreen(),
        routes: [...SignUpRoutes.routes, ...PhoneForgotPassRoute.routes],
      ),
      GoRoute(
        path: "/kyc_verify",
        name: kycVerifyScreen,
        builder: (context, state) => const UploadKycScreen(),
        routes: const [],
      ),
      GoRoute(
        path: '/main-screen',
        name: mainScreen,
        builder: (context, state) => const MainScreen(),
        routes: [
          ...EditProfileRoute.routes,
          ...DepositRoute.routes,
          ...TransferDepositRoute.routes,
          ...DriverOrderRoute.routes,
          // ...DriverWalletRoute.routes,
          ...DriverIncomeRoutes.routes,
          ...DetailBatchRoute.routes,
          ...DetailOrderRoute.routes,
          ...SettingServiceRoute.routes
        ],
      ),
    ],
  );
}
