import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/features/setting_service/setting_service_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/primary_app_bar.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class SettingServiceScreen extends StatefulWidget {
  const SettingServiceScreen({super.key, required this.driverData});

  final ProfileDriverData driverData;

  @override
  State<SettingServiceScreen> createState() => _SettingServiceScreenState();
}

class _SettingServiceScreenState extends State<SettingServiceScreen> {
  final cubit = GetIt.instance.get<SettingServiceCubit>();
  bool hasFetch = false;

  @override
  void initState() {
    hasFetch = false;
    cubit.resetState();
    cubit.getDriverService();
    super.initState();
  }

  Future<void> updateServiceStatus({
    required String serviceName,
    required bool isEnabled,
  }) async {
    log("🔄 Đã cập nhật '$serviceName': $isEnabled");

    await Future.delayed(const Duration(milliseconds: 300));
  }

  void showFeatureComingDialog() {
    AwesomeDialog(
            context: context,
            dialogType: DialogType.info,
            animType: AnimType.rightSlide,
            title: 'Tính năng đang phát triển',
            btnOkOnPress: () {},
            btnOkText: 'ĐÓNG')
        .show();
  }

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final usesCupertinoSwitch =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    return BlocConsumer<SettingServiceCubit, SettingServiceState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.code == 401) {
            showSessionExpiredDialog(context);
          }
          if (state.code != null) {
            if (state.changeSuccess == true && !hasFetch) {
              setState(() {
                hasFetch = true;
              });
              cubit.getDriverService();
            }
            if (state.changeSuccess == false) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.error,
                animType: AnimType.rightSlide,
                title: state.msg,
                btnCancelOnPress: () {},
                btnCancelText: "Thoát",
              ).show();
            }
          }
        },
        builder: (context, state) {
          var serviceData = state.model?.data ?? [];
          return TopLayout.loading(
            showLoading: state.isLoading,
            child: Scaffold(
              backgroundColor: violet100,
              appBar: PrimaryAppBar(
                title: "Cài đặt dịch vụ",
                backgroundColor: Colors.white,
                titleStyle: SharedTextTheme.superBold16.copyWith(color: black1),
                leading: BackButton(
                  color: black1,
                  onPressed: () => context.pop(),
                ),
              ),
              body: ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: serviceData.length,
                  itemBuilder: (context, index) {
                    var service = serviceData[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8.0, horizontal: 16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(bottom: BorderSide(color: grey300)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            CupertinoIcons.cube_box,
                            color: grey700,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              service.serviceName ?? "",
                              style: SharedTextTheme.bold16.copyWith(
                                color: grey800,
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: 0.8,
                            child: Switch.adaptive(
                              splashRadius: 20,
                              value: service.enabled == 1,
                              activeThumbColor: usesCupertinoSwitch ? null : green500,
                              activeTrackColor: usesCupertinoSwitch ? green500 : null,
                              inactiveThumbColor: grey800,
                              inactiveTrackColor: grey400,
                              onChanged: (value) async {
                                setState(() {
                                  hasFetch = false;
                                });
                                cubit.updateService(
                                    serviceId: service.serviceId ?? 0);
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
            ),
          );
        });
  }
}
