import 'dart:async';
import 'dart:collection';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/services/order_alert_service.dart';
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
import 'package:delivery_app/shared/dialog/order_socket_dialog.dart';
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

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  final PageController pageController = PageController(initialPage: 2);
  final cubitProfile = GetIt.instance.get<ProfileCubit>();
  final mainCubit = GetIt.instance.get<MainCubit>();
  int _selectedIndex = 2;
  final _socket = GetIt.I<SocketService>();
  final _orderAlerts = OrderAlertService();
  final _pendingOrders = Queue<Map<String, dynamic>>();
  bool _showingOrder = false;
  bool _resumed = true;
  Route<dynamic>? _activeOrderRoute;

  void _onItemTapped(int index) {
    if (!mounted || !pageController.hasClients) return;
    setState(() {
      _selectedIndex = index;
      pageController.jumpToPage(index);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _socket.connectionState.addListener(_onConnectionChanged);
    mainCubit.resetState();
    _setupSocket();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _socket.connectionState.removeListener(_onConnectionChanged);
    _pendingOrders.clear();
    _socket.disconnect();
    _orderAlerts.dispose();
    pageController.dispose();
    super.dispose();
  }

  void _setupSocket() {
    unawaited(_socket.initialize(_onNewOrder));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    if (_resumed) {
      unawaited(_socket.retry());
      _drainOrders();
    }
  }

  void _onNewOrder(Map<String, dynamic> order) {
    if (!mounted) return;
    unawaited(_orderAlerts.notify());
    if (_pendingOrders.length >= 100) _pendingOrders.removeFirst();
    _pendingOrders.add(order);
    _drainOrders();
  }

  void _onConnectionChanged() {
    if (_socket.isConnected) _drainOrders();
    if (_socket.status == SocketConnectionStatus.disconnected ||
        _socket.status == SocketConnectionStatus.unauthenticated) {
      _pendingOrders.clear();
      _orderAlerts.stop();
      final route = _activeOrderRoute;
      _activeOrderRoute = null;
      if (route != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (route.isActive) route.navigator?.removeRoute(route);
        });
        WidgetsBinding.instance.ensureVisualUpdate();
      }
    }
  }

  void _drainOrders() {
    if (!mounted ||
        !_resumed ||
        !_socket.isConnected ||
        _showingOrder ||
        _pendingOrders.isEmpty) {
      return;
    }
    _showingOrder = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (!mounted || !_resumed || !_socket.isConnected ||
            _pendingOrders.isEmpty) return;
        final order = _pendingOrders.removeFirst();
        await showNewOrderDialog(context, order,
          onDialogCreated: (dialogContext) {
            _activeOrderRoute = ModalRoute.of(dialogContext);
          },
        );
      } finally {
        _activeOrderRoute = null;
        _orderAlerts.stop();
        _showingOrder = false;
        if (mounted) _drainOrders();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainCubit, MainState>(
      bloc: mainCubit,
      listener: (_, state) {
        if (state.isLogout) showLoadingDialog(context, null, null);
        if (state.logoutSuccess == true && state.code == 200) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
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
          body: Column(children: [
            ValueListenableBuilder<SocketConnectionStatus>(
              valueListenable: _socket.connectionState,
              builder: (context, status, _) {
                if (status == SocketConnectionStatus.connected) {
                  return const SizedBox.shrink();
                }
                return SafeArea(
                  bottom: false,
                  child: MaterialBanner(
                    content: Text(status ==
                            SocketConnectionStatus.unauthenticated
                        ? 'Phiên kết nối đã hết hạn. Vui lòng đăng nhập lại.'
                        : 'Đang kết nối lại để nhận đơn mới...'),
                    actions: [
                      TextButton(
                        onPressed: () => unawaited(_socket.retry()),
                        child: const Text('Thử lại'),
                      )
                    ],
                  ),
                );
              },
            ),
            Expanded(
                child: PageView(
              controller: pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                OrdersScreen(
                  onChangeTab: _onItemTapped,
                ),
                const DriverWalletScreen(),
                const HomeScreen(),
                const ChatScreen(),
                const UserProfilePage(),
              ],
            )),
          ]),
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
