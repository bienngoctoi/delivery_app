import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/features/reset_password/reset_password_route.dart';
import 'package:delivery_app/features/reset_password/reset_password_screen.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class VerifyForgotScreen extends StatefulWidget {
  const VerifyForgotScreen({super.key, required this.phone});
  final String phone;

  @override
  State<VerifyForgotScreen> createState() => _VerifyForgotScreenState();
}

class _VerifyForgotScreenState extends State<VerifyForgotScreen> {
  final cubit = GetIt.instance.get<VerifyForgotCubit>();
  String? otp;

  @override
  void initState() {
    cubit.resetState();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VerifyForgotCubit, VerifyForgotState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code != 200 && state.success == false) {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              animType: AnimType.rightSlide,
              title: state.msg ?? "Đã có lỗi xảy ra",
              btnCancelOnPress: () {},
              btnCancelText: "ĐÓNG",
            ).show();
            cubit.resetState();
            return;
          }

          if (state.code == 200 && state.success == true) {
            context.goNamed(ResetPasswordRoute.resetPass,
                extra: ResetPassArguments(phone: widget.phone, otp: otp!));
          }
        }
      },
      child: Scaffold(
        backgroundColor: violet100,
        body: SafeArea(
            child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(15, 35, 15, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Nhập mã xác thực",
                style: SharedTextTheme.bold20.copyWith(color: black),
              ),
              const SizedBox(
                height: 35,
              ),
              Text(
                "Chúng tôi đã gửi cho bạn 1 mã xác thực gồm 6 chữ số vào tài khoản Zalo của bạn. Mã xác thực sẽ hết hạn trong 2 phút.",
                style: SharedTextTheme.regular14.copyWith(color: grey700),
              ),
              SizedBox(
                height: 80.sp,
              ),
              OtpTextField(
                numberOfFields: 6,
                showFieldAsBox: true,
                fieldHeight: 100.sp,
                fieldWidth: 40.sp,
                fillColor: Colors.white,
                filled: true,
                borderRadius: BorderRadius.circular(10.sp),
                keyboardType: TextInputType.number,
                onCodeChanged: (String code) {},
                onSubmit: (String verificationCode) {
                  otp = verificationCode;
                  cubit.verifyForgotPass(
                      otp: verificationCode, phone: widget.phone);
                },
                enabled: true,
                autoFocus: true,
              ),
              SizedBox(
                height: 20.sp,
              ),
              Row(
                children: [
                  Expanded(
                      flex: 2,
                      child: Text(
                        "Chưa nhận được mã?",
                        style:
                            SharedTextTheme.regular14.copyWith(color: grey700),
                        textAlign: TextAlign.end,
                      )),
                  SizedBox(width: 5.w),
                  Expanded(
                      child: GestureDetector(
                          onTap: () async {},
                          child: Text(
                            "Gửi lại",
                            style: SharedTextTheme.semibold14
                                .copyWith(color: blue500),
                            textAlign: TextAlign.start,
                          ))),
                ],
              )
            ],
          ),
        )),
      ),
    );
  }
}
