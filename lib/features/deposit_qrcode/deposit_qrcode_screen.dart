import 'dart:ui' as ui;

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/models/generate_qr_model_response.dart';
import 'package:delivery_app/features/deposit_qrcode/deposit_qrcode_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DepositQrcodeScreen extends StatefulWidget {
  const DepositQrcodeScreen({super.key, required this.qrModel});
  final GenerateQrModel qrModel;
  @override
  State<DepositQrcodeScreen> createState() => _DepositQrcodeScreenState();
}

class _DepositQrcodeScreenState extends State<DepositQrcodeScreen> {
  final cubit = GetIt.instance.get<DepositQrcodeCubit>();
  final GlobalKey qrKey = GlobalKey();
  @override
  void initState() {
    cubit.resetState();
    // cubit.simulateVietQrTransaction(
    //     bankAccount: widget.qrModel.bankAccount ?? "",
    //     content: widget.qrModel.content ?? "",
    //     amount: int.parse(widget.qrModel.amount ?? "0"),
    //     bankCode: widget.qrModel.bankCode ?? "");
    super.initState();
  }

  Future<void> saveQrImageToGallery() async {
    final boundary =
        qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    if (!await Permission.storage.request().isGranted &&
        !await Permission.photos.request().isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cần cấp quyền để lưu ảnh")),
      );
      return;
    }

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    final result = await ImageGallerySaverPlus.saveImage(
      pngBytes,
      name: "qr_${DateTime.now().millisecondsSinceEpoch}",
      quality: 100,
    );

    if (result['isSuccess'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Đã lưu QR vào thư viện ảnh",
            style: SharedTextTheme.bold12.copyWith(color: colorWhite),
          ),
          duration: const Duration(seconds: 1),
          margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
          behavior: SnackBarBehavior.floating,
          backgroundColor: green500,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Lưu ảnh thất bại",
            style: SharedTextTheme.bold12.copyWith(color: colorWhite),
          ),
          duration: const Duration(seconds: 1),
          margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
          behavior: SnackBarBehavior.floating,
          backgroundColor: red500,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DepositQrcodeCubit, DepositQrcodeState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context);
          }
        },
        builder: (context, state) {
          return TopLayout.loading(
            showLoading: state.isLoading,
            child: SafeArea(
              child: Scaffold(
                backgroundColor: violet100,
                body: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16.sp),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.qrModel.bankName ?? "",
                          style: SharedTextTheme.bold18.copyWith(color: black),
                        ),
                        SizedBox(height: 4.h),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Tài khoản: ",
                                style: SharedTextTheme.semibold16
                                    .copyWith(color: grey700),
                              ),
                              TextSpan(
                                text: widget.qrModel.bankAccount ?? "",
                                style: SharedTextTheme.bold16
                                    .copyWith(color: black),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 4.h),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Tên tài khoản: ",
                                style: SharedTextTheme.semibold16
                                    .copyWith(color: grey700),
                              ),
                              TextSpan(
                                text: widget.qrModel.userBankName ?? "",
                                style: SharedTextTheme.bold16
                                    .copyWith(color: black),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 4.h),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Số tiền: ",
                                style: SharedTextTheme.semibold16
                                    .copyWith(color: grey700),
                              ),
                              TextSpan(
                                text: "${widget.qrModel.amount ?? ""} đ",
                                style: SharedTextTheme.bold16
                                    .copyWith(color: black),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        RepaintBoundary(
                          key: qrKey,
                          child: QrImageView(
                            data: widget.qrModel.qrCode ?? "",
                            version: QrVersions.auto,
                            size: MediaQuery.of(context).size.width * 0.8,
                            gapless: false,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          "Dùng ứng dụng ngân hàng của bạn quét mã QR để chuyển khoản",
                          style:
                              SharedTextTheme.medium14.copyWith(color: black),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Hoặc",
                          style: SharedTextTheme.medium14.copyWith(
                              color: grey700,
                              decoration: TextDecoration.underline),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4.h),
                        GestureDetector(
                          onTap: saveQrImageToGallery,
                          child: Container(
                            padding: EdgeInsets.all(8.sp),
                            margin: EdgeInsets.only(top: 4.h),
                            decoration: BoxDecoration(
                                color: colorWhite,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    spreadRadius: 2,
                                    blurRadius: 5,
                                    offset: const Offset(0, 3),
                                  ),
                                ]),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.file_download_outlined,
                                  color: black,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  "Lưu QR code vào thư viện",
                                  style: SharedTextTheme.bold14
                                      .copyWith(color: black),
                                ),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                bottomNavigationBar: Container(
                  color: colorWhite,
                  padding: const EdgeInsets.fromLTRB(16, 5, 16, 26),
                  child: AppButton.primaryButton(
                    "Về màn hình Ví",
                    buttonSize: const Size(double.infinity, 48),
                    borderRadius: 16,
                    backgroundColor: yellow500,
                    onPressed: () {
                      context.pop();
                      context.pop();
                    },
                  ),
                ),
              ),
            ),
          );
        });
  }
}
