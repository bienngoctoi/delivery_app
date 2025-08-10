import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/regex.dart';
import 'package:delivery_app/features/reset_password/reset_password_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/text_theme.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class ResetPassArguments {
  final String phone;
  final String otp;

  ResetPassArguments({
    required this.phone,
    required this.otp,
  });
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen(
      {super.key, required this.phone, required this.otp});
  final String phone;
  final String otp;
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final cubit = GetIt.instance.get<ResetPasswordCubit>();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    log("${widget.phone} ${widget.otp}");
    cubit.resetState();
    super.initState();
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResetPasswordCubit, ResetPasswordState>(
      bloc: cubit,
      listener: (context, state) async {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code != 200 && state.success == false) {
            await AwesomeDialog(
                    context: context,
                    dialogType: DialogType.error,
                    animType: AnimType.rightSlide,
                    title: state.msg,
                    btnCancelOnPress: () {},
                    btnCancelText: "ĐÓNG")
                .show();
            cubit.resetState();
          }
          if (state.code == 200 && state.success == true) {
            await AwesomeDialog(
                    context: context,
                    dialogType: DialogType.success,
                    animType: AnimType.rightSlide,
                    title: state.msg,
                    btnCancelOnPress: () {
                      context.go(AppRoutes.loginScreen);
                    },
                    btnCancelText: "ĐÓNG")
                .show();
          }
        }
      },
      child: Scaffold(
        backgroundColor: violet100,
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.sp),
            child: Form(
                key: formKey,
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Mật khẩu mới",
                        style: text26.copyWith(
                            color: yellow500,
                            letterSpacing: (24.sp * 30) / 100,
                            fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 50.sp),
                      AppTextFormField(
                        isRequiredField: true,
                        obscureText: true,
                        enableToggleObscure: true,
                        enableToggleClearButton: true,
                        labelText: "Mật Khẩu",
                        controller: newPasswordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Mật khẩu không được bỏ trống";
                          }
                          if (!REGEX.password.hasMatch(value)) {
                            return "Phải có chữ hoa, thường, số và ký tự đặc biệt";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 25.sp),
                      AppTextFormField(
                        isRequiredField: true,
                        obscureText: true,
                        enableToggleObscure: true,
                        enableToggleClearButton: true,
                        labelText: "Nhập lại mật Khẩu",
                        controller: confirmPasswordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Mật khẩu không được bỏ trống";
                          }
                          if (!REGEX.password.hasMatch(value)) {
                            return "Phải có chữ hoa, thường, số và ký tự đặc biệt";
                          }
                          if (value != newPasswordController.text) {
                            return "Mật khẩu không trùng khớp";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 70.sp),
                      AppButton.primaryButton("Lưu thông tin",
                          borderRadius: 18,
                          buttonSize: Size(double.infinity, 48.h),
                          onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          cubit.resetPassword(
                              password: newPasswordController.text,
                              passwordConfirmation:
                                  confirmPasswordController.text,
                              phone: widget.phone,
                              otp: widget.otp);
                        }
                      }),
                    ])),
          ),
        ),
      ),
    );
  }
}
