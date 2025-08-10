import 'dart:io';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/models/detail_order_model.dart';
import 'package:delivery_app/features/image_package/image_package_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImageCompleteOrderScreen extends StatefulWidget {
  const ImageCompleteOrderScreen({super.key, required this.order});
  final DetailOrderModel order;

  @override
  State<ImageCompleteOrderScreen> createState() =>
      _ImageCompleteOrderScreenState();
}

class _ImageCompleteOrderScreenState extends State<ImageCompleteOrderScreen> {
  final cubit = GetIt.instance.get<ImagePackageCubit>();
  File? imageFile;
  double? latitude;
  double? longitude;
  String token = '';

  @override
  void initState() {
    cubit.resetState();
    super.initState();
    _getLocation();
    _getToken();
  }

  Future<void> _getLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });
    } catch (e) {
      print("❌ Lỗi lấy vị trí: $e");
    }
  }

  Future<void> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      token = prefs.getString(accessToken) ?? '';
    });
  }

  Future<void> _pickImage() async {
    final ImageSource source;

    if (kDebugMode) {
      final result = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Chụp ảnh'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Chọn từ thư viện'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          );
        },
      );
      if (result == null) return;
      source = result;
    } else {
      source = ImageSource.camera;
    }

    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final socketService = GetIt.I<SocketService>();
    final batchUpdate = context.read<UpdateBatchOrderCubit>();
    return BlocListener<ImagePackageCubit, ImagePackageState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context);
          }
          if (state.code == 200 && state.success == true) {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.scale,
              title: state.msg ?? "Giao hàng thành công",
              btnOkOnPress: () async {
                await batchUpdate.completeOrder(widget.order.id);
                socketService.completeMinOrder(
                  batchId: widget.order.batchId ?? '',
                  orderId: widget.order.id,
                  userId: "${widget.order.userId ?? 0}",
                  token: token,
                );
                Future.delayed(const Duration(milliseconds: 300), () {
                  Navigator.pop(context);
                });
              },
              btnOkText: "Xong",
            ).show();
          }
          if (state.success == false) {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              animType: AnimType.rightSlide,
              title: state.msg ?? "Có lỗi xảy ra! Vui lòng thử lại",
              btnCancelOnPress: () {
                cubit.resetState();
                Navigator.pop(context);
              },
              btnCancelText: "Thoát",
            ).show();
          }
        }
      },
      child: Scaffold(
        appBar: PrimaryAppBar(
          leadingColor: black,
          title: "Chụp hình giao hàng",
          backgroundColor: colorWhite,
          titleStyle: SharedTextTheme.superBold16.apply(color: colorBlack),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(8.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Vui lòng chụp lại hình ảnh khi giao hàng để xác minh.",
                style:
                    SharedTextTheme.regular14.copyWith(color: Colors.black87),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickImage,
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(imageFile!, fit: BoxFit.cover),
                        )
                      : const Center(
                          child: Icon(Icons.camera_alt,
                              size: 48, color: Colors.grey),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              _infoTile(
                  "Vĩ độ (lat)", latitude?.toStringAsFixed(6) ?? 'Đang tải...'),
              _infoTile("Kinh độ (lng)",
                  longitude?.toStringAsFixed(6) ?? 'Đang tải...'),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          color: colorWhite,
          child: AppButton.primaryButton(
            "Gửi hình ảnh",
            onPressed: () async {
              if (imageFile == null) {
                AwesomeDialog(
                  context: context,
                  dialogType: DialogType.warning,
                  title: "Vui lòng chụp ảnh trước",
                  btnOkOnPress: () {},
                ).show();
                return;
              }
              cubit.uploadImage(
                image: imageFile!,
                id: widget.order.id,
                latitude: latitude.toString(),
                longitude: longitude.toString(),
                table: "orders",
              );
            },
            borderRadius: 16,
            buttonSize: const Size(double.infinity, 48),
          ),
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 3,
              child: Text("$label:", style: SharedTextTheme.regular14)),
          Expanded(
              flex: 5, child: Text(value, style: SharedTextTheme.medium14)),
        ],
      ),
    );
  }
}
