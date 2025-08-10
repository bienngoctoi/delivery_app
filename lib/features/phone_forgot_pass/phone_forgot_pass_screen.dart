import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/regex.dart';
import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_cubit.dart';
import 'package:delivery_app/features/verify_forgot_pass/verify_forgot_route.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/text_theme.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class PhoneForgotPassScreen extends StatefulWidget {
  const PhoneForgotPassScreen({super.key});

  @override
  State<PhoneForgotPassScreen> createState() => _PhoneForgotPassScreenState();
}

class _PhoneForgotPassScreenState extends State<PhoneForgotPassScreen> {
  final formKey = GlobalKey<FormState>();
  final cubit = GetIt.instance.get<PhoneForgotPassCubit>();
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    cubit.resetState();
    super.initState();
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PhoneForgotPassCubit, PhoneForgotPassState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code != 200 || state.success == false) {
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
          context.goNamed(VerifyForgotRoute.verifyForgotRoute,
              extra: phoneController.text);
        }
      },
      child: Scaffold(
          backgroundColor: violet100,
          appBar: AppBar(
            backgroundColor: violet100,
            leading: const SizedBox(),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
                padding: EdgeInsets.all(16.sp),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(
                        child: SvgPicture.asset(
                          SharedImages.iconLogin,
                          height: 150.sp,
                          width: 150.sp,
                        ),
                      ),
                      SizedBox(height: 25.sp),
                      Text(
                        "Quên mật khẩu",
                        style: text24.copyWith(
                            color: yellow500,
                            letterSpacing: (24.sp * 30) / 100,
                            fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 25.sp),
                      AppTextFormField(
                        isRequiredField: true,
                        labelText: "Số điện thoại",
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Số điện thoại không được bỏ trống";
                          }
                          if (!REGEX.phoneNumber.hasMatch(value)) {
                            return "Số điện thoại không hợp lệ";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 35.sp),
                      AppButton.primaryButton("Xác nhận",
                          borderRadius: 18,
                          buttonSize: Size(double.infinity, 48.h),
                          onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          cubit.forgotPass(phone: phoneController.text);
                        }
                      }),
                      SizedBox(height: 35.sp),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Quay lại màn hình ",
                              style: SharedTextTheme.semibold14.copyWith(
                                  color: grey700,
                                  decoration: TextDecoration.underline),
                            ),
                            Text(
                              "đăng nhập",
                              style: SharedTextTheme.bold14.copyWith(
                                  color: blue500,
                                  decoration: TextDecoration.underline),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          )),
    );
  }
}
