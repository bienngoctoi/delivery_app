import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/features/onboarding/onboarding_data.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/consts.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int currentPage = 0;
  PageController pageController = PageController(initialPage: 0);

  @override
  void initState() {
    super.initState();
    _checkSeenOnboarding();
    setSeenOnboarding();
  }

  Future<void> _checkSeenOnboarding() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? seenOnboarding = prefs.getBool("seenOnboarding");
    if (seenOnboarding == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.loginScreen);
      });
    }
  }

  AnimatedContainer dotIndicator(int index) {
    return AnimatedContainer(
      margin: const EdgeInsets.only(right: 5),
      duration: const Duration(milliseconds: 300),
      height: currentPage == index ? 8 : 5,
      width: currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: currentPage == index ? blue600 : grey500,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Future<void> setSeenOnboarding() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool("seenOnboarding", true);
  }

  @override
  Widget build(BuildContext context) {
    final List<OnboardingData> onboardingData = [
      OnboardingData(
          title: "Đa dạng loại hình vận chuyển",
          image: SharedIcons.onboarding1),
      OnboardingData(
          title: "Có thể đặt đơn hàng mọi lúc mọi nơi",
          image: SharedIcons.onboarding2),
      OnboardingData(
          title: "Tận tâm - Uy tín - An toàn", image: SharedIcons.onboarding3),
    ];

    return Scaffold(
      backgroundColor: violet100,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 10, bottom: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentPage = index;
                    });
                  },
                  itemCount: onboardingData.length,
                  itemBuilder: (context, index) => OnboardingPage(
                    title: onboardingData[index].title,
                    image: onboardingData[index].image,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(
                  onboardingData.length,
                  (index) => dotIndicator(index),
                ),
              ),
              // const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton.customOutlined("Bỏ qua",
                borderColor: yellow500,
                // borderRadius: 16,
                textColor: yellow500,
                buttonSize: const Size(double.infinity, 52), onPressed: () {
              setSeenOnboarding().then((_) {
                context.go(AppRoutes.loginScreen);
              });
            }),
            const SizedBox(height: 10),
            AppButton.buttonApp(
              currentPage == onboardingData.length - 1 ? "Bắt đầu" : "Tiếp",
              onPressed: () {
                if (currentPage == onboardingData.length - 1) {
                  setSeenOnboarding().then((_) {
                    context.go(AppRoutes.loginScreen);
                  });
                } else {
                  pageController.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.ease,
                  );
                }
              },
              borderRadius: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.title,
    required this.image,
  });

  final String title;
  final String image;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Lottie.asset(
          image,
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 50),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
