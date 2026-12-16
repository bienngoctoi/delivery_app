import 'dart:io';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/string.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/models/detail_batch_model.dart';
import 'package:delivery_app/features/image_package/image_package_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/cubit/order_cubit/update_batch_order_cubit.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImagePackageScreen extends StatefulWidget {
  const ImagePackageScreen({super.key, required this.detailBatch});

  final DetailBatchModel detailBatch;

  @override
  State<ImagePackageScreen> createState() => _ImagePackageScreenState();
}

class _ImagePackageScreenState extends State<ImagePackageScreen> {
  final cubit = GetIt.instance.get<ImagePackageCubit>();
  File? imageFile;
  double? latitude;
  double? longitude;
  bool _updatingOrder = false;

  @override
  void initState() {
    cubit.resetState();
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });
    } catch (e) {
      debugPrint('Không thể lấy vị trí chụp ảnh: $e');
    }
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
      if (result == null || !mounted) return;
      source = result;
    } else {
      source = ImageSource.camera;
    }

    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null && mounted) {
      setState(() {
        imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _completePickup(
    UpdateBatchOrderCubit batchUpdate,
    SocketService socketService,
  ) async {
    if (_updatingOrder) return;
    _updatingOrder = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(accessToken)?.trim() ?? '';
      if (!mounted) return;
      if (token.isEmpty) {
        showSessionExpiredDialog(context);
        return;
      }
      final result =
          await batchUpdate.pickupBatchOrder(widget.detailBatch.batchId);
      if (!mounted ||
          !result.isSuccess ||
          prefs.getString(accessToken)?.trim() != token) return;
      socketService.pickupBatchOrder(
        batchId: widget.detailBatch.batchId,
        userId: '${widget.detailBatch.userId ?? 0}',
        token: token,
      );
      Navigator.of(context).pop();
    } finally {
      _updatingOrder = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final socketService = GetIt.I<SocketService>();
    final batchUpdate = context.read<UpdateBatchOrderCubit>();
    final batchId = widget.detailBatch.id ?? 0;

    return BlocListener<ImagePackageCubit, ImagePackageState>(
      bloc: cubit,
      listener: (context, state) {
        if (state.isLoading) showLoadingDialog(context, null, null);
        if (state.code != null) {
          hideLoadingDialog(context);
          if (state.code == 401 || state.code == 500) {
            showSessionExpiredDialog(context,
                invalidateSession: state.code == 401);
          }
          if (state.code == 200 && state.success == true) {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.scale,
              title: state.msg ?? "Cập nhật hình ảnh thành công",
              btnOkOnPress: () => _completePickup(batchUpdate, socketService),
              btnOkText: "Thoát",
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
          title: "Chụp hình lấy hàng",
          backgroundColor: colorWhite,
          titleStyle: SharedTextTheme.superBold16.apply(color: colorBlack),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(8.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Vui lòng chụp lại hình ảnh gói hàng rõ nét, có thể nhìn thấy mã đơn và tem vận chuyển nếu có.",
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
                id: batchId,
                latitude: latitude.toString(),
                longitude: longitude.toString(),
                table: "order_batches",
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
