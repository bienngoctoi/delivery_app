import 'dart:developer';
import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/formatter.dart';
import 'package:delivery_app/core/network/utils/regex.dart';
import 'package:delivery_app/data/models/vehicle_model.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_bloc.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_event.dart';
import 'package:delivery_app/features/sign_up/blocs/sign_up_state.dart';
import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_route.dart';
import 'package:delivery_app/features/sign_up/verify_phone/verify_phone_screen.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final formKey = GlobalKey<FormState>();
  final bloc = GetIt.instance.get<SignUpBloc>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController licenseController = TextEditingController();
  final TextEditingController fullnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController vehicleTypeController = TextEditingController();
  final TextEditingController referCodeController = TextEditingController();
  File? _image;
  String? vehicleType;
  List<VehicleModel> vehicleList = [];

  void handleState(BuildContext context, SignUpState state) {
    if (state is SuccessVehicleState) {
      vehicleList = state.vehicleList ?? [];
    }
    if (state is SignUpLoadingState) {
      showLoadingDialog(context, null, null);
    }
    if (state is SignUpSuccessState) {
      hideLoadingDialog(context);
      context.goNamed(VerifyPhoneRoute.route,
          extra: VerifyPhoneArguments(
              phone: phoneController.text,
              email: emailController.text,
              password: passwordController.text));
    }
    if (state is SignUpErrorState) {
      hideLoadingDialog(context);
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: state.msg,
        btnCancelText: "Thử lại",
        btnCancelOnPress: () {},
      ).show();
    }
  }

  @override
  void initState() {
    bloc.add(GetVehicleEvent());
    super.initState();
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    licenseController.dispose();
    fullnameController.dispose();
    emailController.dispose();
    addressController.dispose();
    vehicleTypeController.dispose();
    referCodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (mounted && pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpBloc, SignUpState>(
        bloc: bloc,
        listener: handleState,
        builder: (_, SignUpState state) {
          return TopLayout.loading(
            child: Scaffold(
              backgroundColor: violet100,
              // appBar: AppBar(
              //   backgroundColor: violet100,
              //   leading: const SizedBox(),
              //   title: Text(
              //     "Đăng ký",
              //     style: text26.copyWith(
              //         color: blue700,
              //         letterSpacing: (24.sp * 30) / 100,
              //         fontWeight: FontWeight.w900),
              //   ),
              //   centerTitle: true,
              // ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.sp),
                  child: Form(
                    key: formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () => _showImagePickerOptions(),
                            child: Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border:
                                        Border.all(color: yellow500, width: 3),
                                  ),
                                  child: CircleAvatar(
                                    radius: 45,
                                    backgroundImage: _image != null
                                        ? FileImage(_image!) as ImageProvider
                                        : const AssetImage(
                                            SharedImages.imageLogo),
                                  ),
                                ),
                                Positioned(
                                  right: 4,
                                  bottom: 2,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                        border: Border.all(
                                            color: yellow500, width: 3)),
                                    child: Icon(
                                      CupertinoIcons.camera_fill,
                                      color: black,
                                      size: 15.sp,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                          SizedBox(height: 10.sp),
                          AppTextFormField(
                            isRequiredField: true,
                            enableToggleClearButton: true,
                            labelText: "Họ và tên",
                            inputFormatters: [UpperCaseTextFormatter()],
                            controller: fullnameController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Họ và tên không được bỏ trống";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            isRequiredField: true,
                            enableToggleClearButton: true,
                            labelText: "Email",
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Email không được bỏ trống";
                              }
                              if (!REGEX.email.hasMatch(value) &&
                                  value.isNotEmpty) {
                                return "Email không hợp lệ";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            enableToggleClearButton: true,
                            labelText: "Địa chỉ",
                            controller: addressController,
                          ),
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            isRequiredField: true,
                            enableToggleClearButton: true,
                            labelText: "Loại phương tiện",
                            controller: vehicleTypeController,
                            onTap: () => _showVehiclePicker(),
                            keyboardType: TextInputType.none,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Loại phương tiện không được bỏ trống";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            isRequiredField: true,
                            enableToggleClearButton: true,
                            labelText: "Biển số xe",
                            controller: licenseController,
                            inputFormatters: [UpperCaseTextFormatter()],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Biển số xe không được bỏ trống";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            isRequiredField: true,
                            labelText: "Số điện thoại",
                            keyboardType: TextInputType.number,
                            controller: phoneController,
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
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            isRequiredField: true,
                            obscureText: true,
                            enableToggleObscure: true,
                            enableToggleClearButton: true,
                            labelText: "Mật Khẩu",
                            controller: passwordController,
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
                          SizedBox(height: 5.sp),
                          AppTextFormField(
                            enableToggleClearButton: true,
                            labelText: "SDT người giới thiệu",
                            controller: referCodeController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                if (!REGEX.phoneNumber.hasMatch(value)) {
                                  return "Số điện thoại người giới thiệu không hợp lệ";
                                }
                              }
                              return null;
                            },
                          ),
                        ]),
                  ),
                ),
              ),
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton.primaryButton("Đăng ký", borderRadius: 18,
                        onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        if (_image == null) {
                          AwesomeDialog(
                                  context: context,
                                  dialogType: DialogType.warning,
                                  animType: AnimType.rightSlide,
                                  title: "Vui lòng tải hình ảnh đại diện",
                                  btnOkOnPress: () {},
                                  btnOkText: "ĐÓNG")
                              .show();
                          return;
                        }
                        // await cubit.upLoadImage();
                        bloc.add(SendSignUpEvent(
                          phone: phoneController.text,
                          password: passwordController.text,
                          fullName: fullnameController.text,
                          email: emailController.text,
                          address: addressController.text,
                          vehicleType: vehicleType ?? "",
                          licensePlate: licenseController.text,
                          avatar: _image!,
                          referralCode: referCodeController.text,
                        ));
                      }
                    }),
                    SizedBox(height: 10.sp),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Đã có tài khoản?",
                          style: SharedTextTheme.semibold14
                              .copyWith(color: grey700),
                        ),
                        SizedBox(width: 10.sp),
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Text(
                            "Đăng nhập",
                            style:
                                SharedTextTheme.bold14.copyWith(color: blue500),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(8.sp),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    CupertinoIcons.camera_fill,
                    size: 30,
                  ),
                  title: Text(
                    'Chụp ảnh',
                    style: SharedTextTheme.bold16.copyWith(color: black),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.photo_fill, size: 30),
                  title: Text('Chọn ảnh từ thư viện',
                      style: SharedTextTheme.bold16.copyWith(color: black)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVehiclePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.3,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Chọn loại phương tiện",
                      style: SharedTextTheme.bold18.copyWith(color: black)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: vehicleList.length,
                      itemBuilder: (context, index) {
                        final vehicle = vehicleList[index];
                        final isSelected = vehicleType == (vehicle.code ?? "");
                        return ListTile(
                          title: Text(
                            vehicle.name ?? "-",
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected ? yellow500 : black,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(CupertinoIcons.checkmark_alt,
                                  color: yellow500)
                              : null,
                          tileColor: isSelected ? violet100 : null,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          onTap: () {
                            vehicleTypeController.text = vehicle.name ?? "";
                            vehicleType = vehicle.code?.toLowerCase();
                            log(vehicleType!);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
