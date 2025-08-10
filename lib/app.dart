import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:delivery_app/app/app_config.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/cubit/cubit.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/features/action_route/action_route_cubit.dart';
import 'package:delivery_app/features/deposit/deposit_cubit.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_cubit.dart';
import 'package:delivery_app/features/detail_batch/detail_batch_cubit.dart';
import 'package:delivery_app/features/driver_detail_order/driver_detail_order_cubit.dart';
import 'package:delivery_app/features/driver_order/driver_order_cubit.dart';
import 'package:delivery_app/features/driver_wallet/driver_wallet_cubit.dart';
import 'package:delivery_app/features/edit_profile/edit_profile_cubit.dart';
import 'package:delivery_app/features/home_menu/home_cubit.dart';
import 'package:delivery_app/features/login/login_cubit.dart';
import 'package:delivery_app/features/main/main_cubit.dart';
import 'package:delivery_app/features/orders/orders_cubit.dart';
import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_cubit.dart';
import 'package:delivery_app/features/reset_password/reset_password_cubit.dart';
import 'package:delivery_app/features/sign_up/sign_up_cubit.dart';
import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_cubit.dart';
import 'package:delivery_app/features/upload_kyc/upload_kyc_cubit.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_state.dart';
import 'package:delivery_app/shared/dialog/loading_manager.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class App extends StatefulWidget {
  final Env flavor;
  const App({
    Key? key,
    required this.flavor,
  }) : super(key: key);

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    _checkAndRequestLocationPermission();
    AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
    GetIt.I.get<PusherService>().initialize();
    GetIt.I.get<PusherService>().connect();
    GetIt.I.registerSingleton<SocketService>(
      SocketService(serverUrl: AppConfig().urlSocket),
    );
  }

  @override
  void dispose() {
    GetIt.I<SocketService>().dispose();
    super.dispose();
  }

  Future<void> _checkAndRequestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await _showLocationServiceDialog();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        await _showPermissionDeniedDialog();
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      await _showPermissionDeniedForeverDialog();
      return;
    }

    log("✅ Location permission granted");
  }

  Future<void> _showLocationServiceDialog() async {
    await AwesomeDialog(
      context: navigatorKey.currentContext!,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title: "Dịch vụ vị trí đang tắt!",
      desc: "Vui lòng bật dịch vụ vị trí để tiếp tục sử dụng ứng dụng.",
      btnOkOnPress: () {
        Geolocator.openLocationSettings();
      },
      btnOkText: "Bật dịch vụ",
      btnCancelOnPress: () {},
    ).show();
  }

  Future<void> _showPermissionDeniedDialog() async {
    await AwesomeDialog(
      context: navigatorKey.currentContext!,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title: "Bạn cần cấp quyền vị trí!",
      desc: "Ứng dụng cần quyền vị trí để hoạt động. Hãy cấp quyền ngay.",
      btnOkText: "Thử lại",
      btnOkOnPress: () async {
        await _checkAndRequestLocationPermission();
      },
    ).show();
  }

  Future<void> _showPermissionDeniedForeverDialog() async {
    await AwesomeDialog(
      context: navigatorKey.currentContext!,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title: "Quyền vị trí bị từ chối vĩnh viễn!",
      desc:
          "Vui lòng mở Cài đặt và cấp quyền vị trí để ứng dụng hoạt động bình thường.",
      btnOkText: "Mở Cài đặt",
      btnOkOnPress: () {
        Geolocator.openAppSettings();
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    const MaterialColor mySwatch = MaterialColor(0xffF24E1E, <int, Color>{
      50: Color(0xFFF24E1E),
      100: Color(0xFFF24E1E),
      200: Color(0xFFF24E1E),
      300: Color(0xFFF24E1E),
      400: Color(0xFFF24E1E),
      500: Color(0xFFF24E1E),
      600: Color(0xFFF24E1E),
      700: Color(0xFFF24E1E),
      800: Color(0xFFF24E1E),
      900: Color(0xFFF24E1E),
    });
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetIt.instance.get<ProfileCubit>(),
          lazy: false,
        ),
        BlocProvider(
          create: (context) => UpdateBatchOrderCubit(repository: GetIt.I.get()),
        ),
      ],
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'DELIGO',
            routerConfig: AppRoutes.routes,
            theme: ThemeData(
              primarySwatch: mySwatch,
            ),
            builder: (context, child) {
              return MultiBlocListener(
                listeners: [
                  ..._blocListener(),
                  BlocListener<UpdateBatchOrderCubit, UpdateBatchOrderState>(
                    listener: _updateBatchOrderListener,
                  ),
                ],
                child: child!,
              );
            },
          ),
        ),
      ),
    );
  }

  Iterable<BlocListener> _blocListener() {
    final injector = GetIt.I;
    return <BaseCubit<BaseState>>[
      injector.get<LoginCubit>(),
      injector.get<SignUpCubit>(),
      injector.get<VerifyPhoneCubit>(),
      injector.get<HomeCubit>(),
      injector.get<EditProfileCubit>(),
      injector.get<OrdersCubit>(),
      injector.get<DriverOrderCubit>(),
      injector.get<UploadKycCubit>(),
      injector.get<PhoneForgotPassCubit>(),
      injector.get<VerifyForgotCubit>(),
      injector.get<ResetPasswordCubit>(),
      injector.get<DriverDetailOrderCubit>(),
      injector.get<ActionRouteCubit>(),
      injector.get<DriverWalletCubit>(),
      injector.get<DetailBatchCubit>(),
      injector.get<DepositCubit>(),
      injector.get<DepositQrcodeCubit>(),
      injector.get<MainCubit>(),
    ].map(
      (e) => BlocListener<BaseCubit, BaseState>(
        bloc: e,
        listener: (_, state) {
          if (state.hasError) {
            _showErrorDialog(
              navigatorKey.currentContext!,
              error: state.msg ?? "Đã có lỗi xảy ra",
            );
          }
        },
      ),
    );
  }

  void _updateBatchOrderListener(
    BuildContext _,
    UpdateBatchOrderState state,
  ) {
    var context = navigatorKey.currentContext!;
    if (state.isLoading) {
      showSimpleLoadingDialog(context);
    } else {
      dissmissSimpleLoadingDialog(context);
      if (state.hasError) _showErrorDialog(context, error: state.error!);
    }
  }

  void _showErrorDialog(
    BuildContext context, {
    required Object error,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.scale,
      title: error.toString(),
      btnOkText: 'OK',
      btnOkOnPress: () {
        // context.go(AppRoutes.loginScreen);
        context.pop();
        context.pop();
      },
      dismissOnTouchOutside: true,
      dismissOnBackKeyPress: true,
    ).show();
  }
}
