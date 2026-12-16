import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/features/login/local_auth_service/local_auth_service.dart';
import 'package:delivery_app/features/login/login_cubit.dart';
import 'package:delivery_app/features/phone_forgot_pass/phone_forgot_pass_route.dart';
import 'package:delivery_app/features/sign_up/sign_up_routes.dart';
import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_screen.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/consts/text_theme.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final cubit = GetIt.instance.get<LoginCubit>();
  final cubitProfile = GetIt.instance.get<ProfileCubit>();
  bool _submitting = false;

  Future<void> _login(String username, String password) async {
    if (_submitting || cubit.state.isLoading) return;
    setState(() => _submitting = true);
    try {
      await cubit.login(username: username, password: password);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final state = cubit.state;
      if (state.code == 11) {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => VerifyPhoneScreen(phone: username, password: password),
          ),
        );
        return;
      }
      if (!state.isSuccess) return;

      await cubitProfile.getUserProfile();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final user = cubitProfile.state.currentUser?.data;
      if (['not_uploaded', 'rejected'].contains(user?.cKycStatus?.toLowerCase())) {
        context.go(AppRoutes.kycVerifyScreen);
      } else {
        context.go(AppRoutes.mainScreen);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _loginWithBiometrics() async {
    if (!await LocalAuthService.authenticate() || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final phoneSaved = prefs.getString(phone) ?? '';
    final passSaved = prefs.getString(pass) ?? '';
    if (phoneSaved.isNotEmpty && passSaved.isNotEmpty) {
      await _login(phoneSaved, passSaved);
      return;
    }
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.scale,
      title: "Bạn vui lòng đăng nhập bằng số điện thoại và mật khẩu để kích hoạt sinh trắc học",
      btnOkOnPress: () {},
      btnOkText: "Thoát",
    ).show();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TopLayout.loading(
      showLoading: _submitting,
      child: Scaffold(
            backgroundColor: violet100,
            appBar: AppBar(backgroundColor: violet100),
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.0.sp),
                child: Form(
                  key: _formKey,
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
                      SizedBox(
                        height: 25.sp,
                      ),
                      Text(
                        "Đăng Nhập",
                        style: text24.copyWith(
                            color: yellow500,
                            letterSpacing: (24.sp * 30) / 100,
                            fontWeight: FontWeight.w900),
                      ),
                      SizedBox(
                        height: 25.sp,
                      ),
                      AppTextFormField(
                        isRequiredField: true,
                        labelText: "Số điện thoại",
                        controller: usernameController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Số điện thoại không được bỏ trống";
                          }
                          return null;
                        },
                      ),
                      SizedBox(
                        height: 16.sp,
                      ),
                      AppTextFormField(
                        isRequiredField: true,
                        labelText: "Mật khẩu",
                        obscureText: true,
                        enableToggleObscure: true,
                        controller: passwordController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Mật khẩu không được bỏ trống";
                          }
                          return null;
                        },
                      ),
                      SizedBox(
                        height: 16.sp,
                      ),
                      GestureDetector(
                        onTap: () {
                          context.go(PhoneForgotPassRoute.phoneForgotPass);
                        },
                        child: Text(
                          "Quên mật khẩu",
                          style: SharedTextTheme.bold14
                              .copyWith(color: Colors.lightBlueAccent),
                        ),
                      ),
                      SizedBox(
                        height: 16.sp,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton.primaryButton("Đăng nhập",
                                borderRadius: 18,
                                buttonSize: Size(double.infinity, 48.h),
                                onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                await _login(usernameController.text, passwordController.text);
                              }
                            }),
                          ),
                          SizedBox(width: 16.w),
                          GestureDetector(
                            onTap: _loginWithBiometrics,
                            child: Container(
                              height: 48.h,
                              padding: EdgeInsets.all(4.sp),
                              decoration: BoxDecoration(
                                  color: yellow500,
                                  borderRadius: BorderRadius.circular(18)),
                              child: Icon(
                                Icons.fingerprint_rounded,
                                color: white1,
                                size: 45.sp,
                              ),
                            ),
                          )
                        ],
                      ),
                      SizedBox(
                        height: 100.dm,
                      ),
                      GestureDetector(
                        onTap: () => context.go(SignUpRoutes.signUp),
                        child: RichText(
                          text: TextSpan(
                            style: SharedTextTheme.regular14.grey,
                            text: "Bạn không có tài khoản? ",
                            children: <TextSpan>[
                              TextSpan(
                                text: "Đăng ký ngay",
                                style: SharedTextTheme.medium14.blue,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
