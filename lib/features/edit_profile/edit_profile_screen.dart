import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/formatter.dart';
import 'package:delivery_app/core/network/utils/regex.dart';
import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/features/edit_profile/edit_profile_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profileData});
  final ProfileDriverData profileData;
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final cubit = GetIt.instance.get<EditProfileCubit>();
  final formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    cubit.resetState();
    fullNameController.text = widget.profileData.cFullName ?? "";
    emailController.text = widget.profileData.cEmail ?? "";
    addressController.text = widget.profileData.cAddress ?? "";
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditProfileCubit, EditProfileState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code == 200) {
            AwesomeDialog(
                    context: context,
                    dialogType: DialogType.success,
                    animType: AnimType.scale,
                    title: "Cập nhật thành công",
                    btnOkOnPress: () {
                      Navigator.pop(context, true);
                    },
                    btnOkText: "Thoát")
                .show();
            return;
          }
          if (state.code != 200 && state.code != 401) {
            AwesomeDialog(
                    context: context,
                    dialogType: DialogType.error,
                    animType: AnimType.rightSlide,
                    title: state.msg ?? "Có lỗi xảy ra! Vui lòng thử lại",
                    btnCancelOnPress: () {},
                    btnCancelText: "Thoát")
                .show();
            cubit.resetState();
            return;
          }
        }
      },
      child: Scaffold(
        backgroundColor: violet100,
        appBar: const PrimaryAppBar(title: "Chỉnh sửa thông tin"),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.sp),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: formKey,
            child: Column(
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
                          border: Border.all(color: yellow500, width: 3),
                        ),
                        child: CircleAvatar(
                          radius: 70,
                          backgroundImage: _image != null
                              ? FileImage(_image!) as ImageProvider
                              : NetworkImage(widget.profileData.cAvatar ?? ''),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: yellow500, width: 3)),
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
                SizedBox(height: 25.h),
                AppTextFormField(
                  isRequiredField: true,
                  labelText: "Họ và tên",
                  controller: fullNameController,
                  keyboardType: TextInputType.text,
                  inputFormatters: [UpperCaseTextFormatter()],
                  validator: (value) {
                    return null;
                  },
                ),
                SizedBox(height: 16.sp),
                AppTextFormField(
                  isRequiredField: true,
                  labelText: "Email",
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (!REGEX.email.hasMatch(value!)) {
                      return "Email không hợp lệ";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.sp),
                AppTextFormField(
                  isRequiredField: true,
                  labelText: "Địa chỉ",
                  controller: addressController,
                  keyboardType: TextInputType.multiline,
                  validator: (value) {
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(10, 5, 10, 25),
          child: AppButton.primaryButton(
            "Lưu thông tin",
            buttonSize: const Size(double.infinity, 48),
            borderRadius: 16,
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await cubit.updateProfile(
                  avatarFile: _image,
                  fullName: fullNameController.text,
                  email: emailController.text,
                  address: addressController.text,
                );
              }
            },
          ),
        ),
      ),
    );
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
}
