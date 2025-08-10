import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/features/chat/chat_screen.dart';
import 'package:delivery_app/features/driver_wallet/driver_wallet_screen.dart';
import 'package:delivery_app/features/home_menu/home_screen.dart';
import 'package:delivery_app/features/main/main_state.dart';
import 'package:delivery_app/features/orders/orders_screen.dart';
import 'package:delivery_app/features/user_profile/user_profile_page.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/features/main/main_cubit.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final PageController pageController = PageController(initialPage: 2);
  final cubitProfile = GetIt.instance.get<ProfileCubit>();
  final mainCubit = GetIt.instance.get<MainCubit>();
  int _selectedIndex = 2;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      pageController.jumpToPage(
        index,
        // duration: const Duration(milliseconds: 300),
        // curve: Curves.easeInOut,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    mainCubit.resetState();
    _setupSocket();
  }

  void _setupSocket() {
    GetIt.I<SocketService>().initialize((data) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.info,
          animType: AnimType.rightSlide,
          title: "🚨 Đơn hàng mới",
          desc: "Bạn có đơn hàng mới, hãy kiểm tra ngay!",
          btnOkText: "Xác nhận",
          btnCancelText: "Từ chối",
          btnOkOnPress: () {},
          btnCancelOnPress: () {},
        ).show();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainCubit, MainState>(
      bloc: mainCubit,
      listener: (_, state) {
        if (state.isLogout) showLoadingDialog(context, null, null);
        if (state.logoutSuccess == true && state.code == 200) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go(AppRoutes.loginScreen);
          });
        }
        if (state.isLogout == false) {
          hideLoadingDialog(context);
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.rightSlide,
            title: state.msg,
            btnCancelOnPress: () {},
            btnCancelText: "Thoát",
          ).show();
          mainCubit.resetState();
        }
      },
      builder: (_, state) {
        return Scaffold(
          backgroundColor: SharedColors.neutral6,
          body: PageView(
            controller: pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              OrdersScreen(
                pageController: pageController,
                onChangeTab: (index) {
                  setState(() {
                    _selectedIndex = index;
                    pageController.jumpToPage(index);
                  });
                },
              ),
              const DriverWalletScreen(),
              const HomeScreen(),
              const ChatScreen(),
              const UserProfilePage(),
            ],
          ),
          bottomNavigationBar: CurvedNavigationBar(
            index: _selectedIndex,
            backgroundColor: violet100,
            color: colorWhite,
            buttonBackgroundColor: violet500,
            animationDuration: const Duration(milliseconds: 300),
            items: [
              NavIcon(
                icon: Icon(
                  CupertinoIcons.square_list,
                  size: 28,
                  color: _selectedIndex == 0 ? Colors.white : grey700,
                ),
                isActive: _selectedIndex == 0,
              ),
              NavIcon(
                icon: Icon(
                  CupertinoIcons.money_dollar_circle,
                  size: 28,
                  color: _selectedIndex == 1 ? Colors.white : grey700,
                ),
                isActive: _selectedIndex == 1,
              ),
              NavIcon(
                icon: SvgPicture.asset(
                  SharedIcons.iconHome,
                  width: 30,
                  height: 30,
                  colorFilter: ColorFilter.mode(
                    _selectedIndex == 2 ? Colors.white : grey700,
                    BlendMode.srcIn,
                  ),
                ),
                isActive: _selectedIndex == 2,
              ),
              NavIcon(
                icon: Icon(
                  CupertinoIcons.chat_bubble_text,
                  size: 28,
                  color: _selectedIndex == 3 ? Colors.white : grey700,
                ),
                isActive: _selectedIndex == 3,
              ),
              NavIcon(
                icon: Icon(
                  CupertinoIcons.person_crop_circle,
                  size: 28,
                  color: _selectedIndex == 4 ? Colors.white : grey700,
                ),
                isActive: _selectedIndex == 4,
              ),
            ],
            onTap: _onItemTapped,
          ),
        );
      },
    );
  }
}

class NavIcon extends StatelessWidget {
  final Widget icon;
  final bool isActive;

  const NavIcon({
    super.key,
    required this.icon,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return IconTheme(
      data: IconThemeData(
        color: isActive ? Colors.white : Colors.grey[400],
        size: 28,
      ),
      child: icon,
    );
  }
}
