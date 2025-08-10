import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/features/home_menu/home_cubit.dart';
import 'package:delivery_app/features/user_profile/profile_cubit.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({
    super.key,
  });

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final cubit = GetIt.instance.get<ProfileCubit>();
  final homeCubit = GetIt.instance.get<HomeCubit>();
  @override
  void initState() {
    cubit.resetState();
    cubit.getUserProfile();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
        bloc: homeCubit,
        listener: (context, HomeState homeState) {
          if (homeState.isLogout || homeState.isLoading) {
            showLoadingDialog(context, null, null);
          }
          if (!homeState.isLogout && homeState.logoutSuccess == false) {
            hideLoadingDialog(context);
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              animType: AnimType.rightSlide,
              title: homeState.msg,
              btnCancelOnPress: () {},
              btnCancelText: "Thoát",
            ).show();
            homeCubit.resetState();
          }
          if (homeState.logoutSuccess == true && homeState.code == 200) {
            context.go(AppRoutes.loginScreen);
          }
        },
        builder: (context, state) {
          return BlocConsumer<ProfileCubit, ProfileState>(
            bloc: cubit,
            listener: (context, state) {
              if (state.code == 401 && state.code == 403) {
                showSessionExpiredDialog(context);
              }
            },
            builder: (context, state) {
              var driverData = state.currentUser?.data;
              return TopLayout.loading(
                showLoading: state.isLoading,
                child: Scaffold(
                    backgroundColor: violet100,
                    appBar: AppBar(
                      backgroundColor: violet100,
                      title: Text("Hồ sơ", style: SharedTextTheme.superBold16),
                      centerTitle: true,
                    ),
                    body: SingleChildScrollView(
                      hitTestBehavior: HitTestBehavior.translucent,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        children: [
                          GestureDetector(
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(color: yellow500, width: 3),
                              ),
                              child: CircleAvatar(
                                radius: 50,
                                backgroundImage:
                                    NetworkImage(driverData?.cAvatar ?? ''),
                              ),
                            ),
                          ),
                          SizedBox(height: 15.h),
                          Row(
                            children: [
                              totalWidget(Text(
                                "999k Giờ",
                                style: SharedTextTheme.semibold12,
                              )),
                              SizedBox(width: 10.w),
                              totalWidget(Text(
                                "999k đơn",
                                style: SharedTextTheme.semibold12,
                              )),
                              SizedBox(width: 10.w),
                              totalWidget(Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "5",
                                    style: SharedTextTheme.semibold12,
                                  ),
                                  SizedBox(width: 5.w),
                                  Icon(CupertinoIcons.star_fill,
                                      size: 15.sp, color: yellow500),
                                ],
                              ))
                            ],
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Thông tin cá nhân",
                                style: SharedTextTheme.bold14,
                              ),
                              // IconButton(
                              //   onPressed: () async {
                              // context.goNamed(EditProfileRoute.routeName,
                              //     extra: driverData);
                              // await Navigator.push(
                              //     context,
                              //     MaterialPageRoute(
                              //         builder: (context) => EditProfileScreen(
                              //               profileData: driverData!,
                              //             )));
                              // cubit.getUserProfile();
                              //   },
                              //   icon: const Icon(Icons.edit),
                              //   padding:
                              //       const EdgeInsets.fromLTRB(10, 10, 0, 10),
                              // )
                            ],
                          ),
                          SizedBox(height: 10.h),
                          infoWidget("Họ và tên", driverData?.cFullName ?? "-"),
                          SizedBox(height: 8.h),
                          infoWidget(
                              "Số điện thoại", driverData?.cPhone ?? "-"),
                          SizedBox(height: 8.h),
                          infoWidget("Email", driverData?.cEmail ?? "-"),
                          SizedBox(height: 8.h),
                          infoWidget("Loai phương tiện",
                              driverData?.cVehicleType ?? "-"),
                          SizedBox(height: 8.h),
                          infoWidget("Giấy phép lái xe",
                              driverData?.cLicensePlate ?? "-"),
                          SizedBox(height: 8.h),
                          infoWidget("Sđt liên hệ khẩn cấp", "0825899776"),
                          SizedBox(height: 16.h),
                          GestureDetector(
                            onTap: () async {
                              AwesomeDialog(
                                      context: context,
                                      dialogType: DialogType.question,
                                      animType: AnimType.scale,
                                      title:
                                          "Bạn chắc chắn muốn xóa tài khoản?",
                                      btnOkText: "Xác nhận",
                                      btnOkOnPress: () {
                                        homeCubit.logout();
                                      },
                                      btnCancelOnPress: () {},
                                      btnCancelText: "Thoát")
                                  .show();
                            },
                            child: Container(
                              padding: EdgeInsets.all(10.sp),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red, width: 2),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                      child: Text("Xóa tài khoản",
                                          style: SharedTextTheme.bold14
                                              .copyWith(color: Colors.white))),
                                  SizedBox(width: 2.w),
                                  Icon(CupertinoIcons.trash,
                                      size: 15.sp, color: Colors.white),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              );
            },
          );
        });
  }

  Widget totalWidget(Widget widget) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(8.sp),
        decoration: BoxDecoration(
            color: pink100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: violet800, width: 1)),
        child: Center(child: widget),
      ),
    );
  }

  Widget infoWidget(String title, String value) {
    return Container(
      padding: EdgeInsets.all(10.sp),
      decoration: BoxDecoration(
        color: indigo100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: violet800, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: SharedTextTheme.medium14)),
          SizedBox(width: 2.w),
          Text(value, style: SharedTextTheme.bold14),
        ],
      ),
    );
  }
}
