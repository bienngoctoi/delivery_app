import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';

Future<void> showSessionExpiredDialog(BuildContext context, {
  bool invalidateSession = true,
}) async {
  Future<void> endSession() async {
    GetIt.I<SocketService>().disconnect();
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('accessToken');
  }
  if (invalidateSession) await endSession();
  if (!context.mounted) return;
  await AwesomeDialog(
    context: context,
    dialogType: DialogType.warning,
    animType: AnimType.scale,
    title: 'Phiên đăng nhập đã hết hạn',
    desc: 'Vui lòng đăng nhập lại để tiếp tục sử dụng ứng dụng.',
    btnOkText: 'Đăng nhập lại',
    btnOkOnPress: () async {
      await endSession();
      if (!context.mounted) return;
      context.go(AppRoutes.loginScreen);
    },
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
  ).show();
}
