import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/data.dart';
import 'package:delivery_app/features/upload_kyc/upload_kyc_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class UploadKycScreen extends StatefulWidget {
  const UploadKycScreen({super.key});

  @override
  State<UploadKycScreen> createState() => _UploadKycScreenState();
}

class _UploadKycScreenState extends State<UploadKycScreen> {
  final cubit = GetIt.instance.get<UploadKycCubit>();
  final formKey = GlobalKey<FormState>();
  final ScrollController scrollController = ScrollController();
  File? frontIdCard;
  File? backIdCard;
  File? frontDriverLicense;
  File? backDriverLicense;
  File? portraitFile;

  @override
  initState() {
    super.initState();
    cubit.resetState();
  }

  Future<void> _pickImage(ImageSource source, KycImageType type) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        final file = File(pickedFile.path);
        switch (type) {
          case KycImageType.frontIdCard:
            frontIdCard = file;
            break;
          case KycImageType.backIdCard:
            backIdCard = file;
            break;
          case KycImageType.frontDriverLicense:
            frontDriverLicense = file;
            break;
          case KycImageType.backDriverLicense:
            backDriverLicense = file;
            break;
          case KycImageType.portrait:
            portraitFile = file;
            break;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UploadKycCubit, UploadKycState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code == 500 || state.code == 401) {
            context.go(AppRoutes.loginScreen);
          }
          if (state.code == 200) {
            AwesomeDialog(
                    context: context,
                    dialogType: DialogType.success,
                    animType: AnimType.scale,
                    title: state.msg ?? "Cập nhật thành công",
                    btnOkOnPress: () {
                      context.go(AppRoutes.mainScreen);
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
      child: TopLayout.loading(
        child: Scaffold(
          backgroundColor: violet100,
          appBar: AppBar(
            backgroundColor: violet800,
            title: Text(
              "Cập nhật KYC",
              style: SharedTextTheme.superBold16.apply(color: colorWhite),
            ),
          ),
          body: inputWidget(),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(15, 5, 15, 25),
            child: AppButton.primaryButton(
              "Lưu thông tin",
              buttonSize: const Size(double.infinity, 48),
              borderRadius: 16,
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  if (frontIdCard == null ||
                      backIdCard == null ||
                      frontDriverLicense == null ||
                      backDriverLicense == null ||
                      portraitFile == null) {
                    AwesomeDialog(
                            context: context,
                            dialogType: DialogType.warning,
                            animType: AnimType.rightSlide,
                            title: "Vui lòng cập nhật đầy đủ hình ảnh",
                            btnOkOnPress: () {},
                            btnOkText: "ĐÓNG")
                        .show();
                    return;
                  }
                  await cubit.uploadKyc(
                      frontIdCard: frontIdCard!,
                      backIdCard: backIdCard,
                      frontDriverLicense: frontDriverLicense,
                      backDriverLicense: backDriverLicense,
                      portraitFile: portraitFile);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget inputWidget() {
    return SingleChildScrollView(
        padding: EdgeInsets.all(16.sp),
        controller: scrollController,
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              imagePickerField(
                label: "Mặt trước CCCD/CMND:",
                file: frontIdCard,
                type: KycImageType.frontIdCard,
              ),
              imagePickerField(
                label: "Mặt sau CCCD/CMND:",
                file: backIdCard,
                type: KycImageType.backIdCard,
              ),
              imagePickerField(
                label: "Mặt trước Giấy phép lái xe (GPLX):",
                file: frontDriverLicense,
                type: KycImageType.frontDriverLicense,
              ),
              imagePickerField(
                label: "Mặt sau Giấy phép lái xe (GPLX):",
                file: backDriverLicense,
                type: KycImageType.backDriverLicense,
              ),
              Text(
                "Hình chân dung: ",
                style: SharedTextTheme.bold16.copyWith(color: black),
              ),
              SizedBox(height: 10.h),
              GestureDetector(
                onTap: () =>
                    _pickImage(ImageSource.camera, KycImageType.portrait),
                child: Container(
                  width: 200,
                  height: 200,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                      color: white1,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: grey500, width: 1)),
                  child: portraitFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.file(portraitFile!, fit: BoxFit.fill))
                      : const Icon(
                          CupertinoIcons.add,
                          color: yellow500,
                        ),
                ),
              ),
            ],
          ),
        ));
  }

  Widget imagePickerField({
    required String label,
    required File? file,
    required KycImageType type,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: SharedTextTheme.bold16.copyWith(color: black)),
        SizedBox(height: 10.h),
        GestureDetector(
          onTap: () => _pickImage(ImageSource.camera, type),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.6,
            height: 150,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
                color: white1,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: grey500, width: 1)),
            child: file != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(file, fit: BoxFit.fill))
                : const Icon(CupertinoIcons.add, color: yellow500),
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  void _showImagePickerOptions(KycImageType type) {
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
                  leading: const Icon(CupertinoIcons.camera_fill, size: 30),
                  title: Text('Chụp ảnh',
                      style: SharedTextTheme.bold16.copyWith(color: black)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera, type);
                  },
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.photo_fill, size: 30),
                  title: Text('Chọn ảnh từ thư viện',
                      style: SharedTextTheme.bold16.copyWith(color: black)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery, type);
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
