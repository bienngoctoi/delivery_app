import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/exceptions/exceptions.dart';
import 'package:delivery_app/features/login/login_cubit.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_bloc.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_event.dart';
import 'package:delivery_app/features/sign_up/verify_phone/blocs/verify_phone_state.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class VerifyPhoneArguments {
  final String phone;
  final String? email;
  final String password;

  VerifyPhoneArguments({
    required this.phone,
    this.email,
    required this.password,
  });
}

class VerifyPhoneScreen extends StatefulWidget {
  const VerifyPhoneScreen(
      {super.key, required this.phone, this.email, required this.password});
  final String phone;
  final String? email;
  final String password;
  @override
  State<VerifyPhoneScreen> createState() => _VerifyPhoneScreenState();
}

class _VerifyPhoneScreenState extends State<VerifyPhoneScreen> {
  final bloc = GetIt.instance.get<VerifyPhoneBloc>();
  final loginCubit = GetIt.instance.get<LoginCubit>();

  @override
  void initState() {
    super.initState();
  }

  void handleLoginState(_, LoginState state) {
    try {
      if (state.isLoading) showLoadingDialog(context, null, null);
      if (state.code != null) {
        if (state.isSuccess == true) {
          context.go(AppRoutes.kycVerifyScreen);
        } else if (state.isSuccess == false) {
          context.go(AppRoutes.loginScreen);
        }
      }
    } on ServiceException {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: ServiceException().message,
        btnCancelOnPress: () {},
        btnCancelText: "Thoát",
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      bloc: loginCubit,
      listener: handleLoginState,
      child: BlocConsumer<VerifyPhoneBloc, VerifyPhoneState>(
          bloc: bloc,
          listener: (context, state) async {
            if (state is LoadVerifyPhoneState || state is ResendOTPState) {
              showLoadingDialog(context, null, null);
            }
            if (state is FailedVerifyPhoneState) {
              hideLoadingDialog(context);
              await AwesomeDialog(
                      context: context,
                      dialogType: DialogType.error,
                      animType: AnimType.rightSlide,
                      title: state.msg,
                      btnCancelOnPress: () {},
                      btnCancelText: "ĐÓNG")
                  .show();
            }
            if (state is FailedResendOTPState) {
              hideLoadingDialog(context);
              await AwesomeDialog(
                      context: context,
                      dialogType: DialogType.error,
                      animType: AnimType.rightSlide,
                      title: state.msg,
                      btnCancelOnPress: () {},
                      btnCancelText: "ĐÓNG")
                  .show();
            }
            if (state is SuccessResendOTPState) {
              hideLoadingDialog(context);
            }

            if (state is SuccessVerifyPhoneState) {
              loginCubit.login(
                  username: widget.phone, password: widget.password);
            }
          },
          builder: (context, state) {
            return Scaffold(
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
                        style:
                            SharedTextTheme.regular14.copyWith(color: grey700),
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
                        onCodeChanged: (String code) {},
                        onSubmit: (String verificationCode) {
                          bloc.add(VerifyOTPEvent(
                              otp: verificationCode, phone: widget.phone));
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
                                style: SharedTextTheme.regular14
                                    .copyWith(color: grey700),
                                textAlign: TextAlign.end,
                              )),
                          SizedBox(width: 5.w),
                          Expanded(
                              child: GestureDetector(
                                  onTap: () async {
                                    bloc.add(ResendOtpPhoneEvent(
                                        phone: widget.phone));
                                    // await bloc.resendOtpPhone(
                                    //     phone: widget.phone);
                                  },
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
                ),
              ),
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: AppButton.primaryButton(
                  "Xác nhận",
                  buttonSize: Size(double.infinity, 60),
                  borderRadius: 16,
                  onPressed: () {},
                ),
              ),
            );
          }),
    );
  }
}
