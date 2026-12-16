import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/features/splash/splash_cubit.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final cubit = GetIt.instance.get<SplashCubit>();
  final cubitProfile = GetIt.instance.get<ProfileCubit>();

  @override
  void initState() {
    super.initState();
    cubit.onInit();
    _checkToken();
  }

  @override
  void dispose() {
    cubit.close();
    super.dispose();
  }

  Future<void> _checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final String? token = prefs.getString(accessToken);

    if (token != null && token.isNotEmpty) {
      await Future.wait([
        Future.delayed(const Duration(seconds: 2)),
        cubitProfile.getUserProfile(),
      ]);
      if (mounted) _handleUserProfile();
    } else {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) context.go(AppRoutes.onboardingScreen);
    }
  }

  void _handleUserProfile() {
    final state = cubitProfile.state;
    final user = state.currentUser?.data;

    if (state.code == 200) {
      if (['not_uploaded', 'rejected']
          .contains(user?.cKycStatus?.toLowerCase())) {
        context.go(AppRoutes.kycVerifyScreen);
      } else {
        context.go(AppRoutes.mainScreen);
      }
    } else {
      context.go(AppRoutes.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(SharedImages.imageLogo,
                  width: 250.w, height: 250.h, fit: BoxFit.fill),
            ),
            Lottie.asset(SharedIcons.lottieLoading, width: 100.0, height: 100.0)
          ],
        ),
      ),
    );
  }
}
