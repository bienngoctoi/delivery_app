import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:go_router/go_router.dart';

void showSessionExpiredDialog(BuildContext context) {
  AwesomeDialog(
    context: context,
    dialogType: DialogType.warning,
    animType: AnimType.scale,
    title: 'Phiên đăng nhập đã hết hạn',
    desc: 'Vui lòng đăng nhập lại để tiếp tục sử dụng ứng dụng.',
    btnOkText: 'Đăng nhập lại',
    btnOkOnPress: () {
      context.go(AppRoutes.loginScreen);
    },
    dismissOnTouchOutside: false,
    dismissOnBackKeyPress: false,
  ).show();
}
