import 'dart:async';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:delivery_app/app/app_routes.dart';
import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/core/network/utils/formatter.dart';
import 'package:delivery_app/core/services/socket_service.dart';
import 'package:delivery_app/data/models/profile_model.dart';
import 'package:delivery_app/features/driver_income/driver_income_routes.dart';
import 'package:delivery_app/features/driver_order/driver_order_route.dart';
import 'package:delivery_app/features/home_menu/home_cubit.dart';
import 'package:delivery_app/features/setting_service/setting_service_route.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:delivery_app/shared/dialog/loading_dialog.dart';
import 'package:delivery_app/shared/dialog/session_expired_dialog.dart';
import 'package:delivery_app/shared/widgets/custom_button.dart';
import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sidebarx/sidebarx.dart';
import '../user_profile/profile_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final cubitProfile = GetIt.instance.get<ProfileCubit>();
  final homeCubit = GetIt.instance.get<HomeCubit>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SidebarXController _sidebarController =
      SidebarXController(selectedIndex: 0, extended: true);

  LatLng? _currentPosition;
  final Set<Marker> _markers = {};
  bool _hasFetchedProfile = false;

  @override
  void initState() {
    cubitProfile.getUserProfile();
    _hasFetchedProfile = false;
    homeCubit.resetState();
    _getLocationPermissionAndFetchLocation();
    // _getCurrentLocation();
    super.initState();
  }

  Future<void> _getLocationPermissionAndFetchLocation() async {
    setState(() {});

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {});
      return _showLocationServiceDialog();
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {});
        return _showPermissionDeniedDialog();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {});
      return _showPermissionDeniedDialog();
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        // ignore: deprecated_member_use
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _markers.clear();
        _markers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: _currentPosition!,
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: const InfoWindow(title: 'Vị trí của tôi'),
          ),
        );
      });

      // try {
      //   final placemarks = await placemarkFromCoordinates(
      //     position.latitude,
      //     position.longitude,
      //   );
      //   final place = placemarks.first;
      //   final address =
      //       "${place.street ?? ''}, ${place.subAdministrativeArea ?? ''}, ${place.administrativeArea ?? ''}, ${place.country ?? ''}";

      //   // Set operation radius only after location is obtained
      //   await cubitProfile.setOperationRadius(
      //     latitude: position.latitude,
      //     longitude: position.longitude,
      //     address: address,
      //   );
      // } catch (e) {
      //   debugPrint("Lỗi khi lấy địa chỉ từ vị trí: $e");
      // }
    } catch (e) {
      debugPrint("Lỗi khi lấy vị trí: $e");
    } finally {
      setState(() {});
    }
  }

  // Future<void> _getCurrentLocation() async {
  //   bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //   if (!serviceEnabled) {
  //     await Geolocator.openLocationSettings();
  //     return;
  //   }

  //   LocationPermission permission = await Geolocator.checkPermission();
  //   if (permission == LocationPermission.denied) {
  //     permission = await Geolocator.requestPermission();
  //     if (permission == LocationPermission.denied) {
  //       return;
  //     }
  //   }

  //   if (permission == LocationPermission.deniedForever) {
  //     return;
  //   }

  //  final position = await Geolocator.getCurrentPosition(
  //     // ignore: deprecated_member_use
  //     desiredAccuracy: LocationAccuracy.high,
  //   );

  //   setState(() {
  //     _currentPosition = LatLng(position.latitude, position.longitude);
  //     _markers.clear();
  //     _markers.add(
  //       Marker(
  //         markerId: const MarkerId('current_location'),
  //         position: _currentPosition!,
  //         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
  //         infoWindow: const InfoWindow(title: 'Vị trí của tôi'),
  //       ),
  //     );
  //   });

  //   setState(() {
  //     _currentPosition = LatLng(position.latitude, position.longitude);

  //     // Cập nhật marker vị trí hiện tại
  //     _markers.clear();
  //     _markers.add(
  //       Marker(
  //         markerId: const MarkerId('current_location'),
  //         position: _currentPosition!,
  //         icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
  //         infoWindow: const InfoWindow(title: 'Vị trí của tôi'),
  //       ),
  //     );
  //   });

  //   if (_mapController != null) {
  //     _mapController!.animateCamera(
  //       CameraUpdate.newLatLng(_currentPosition!),
  //     );
  //   }
  // }

  void _showPermissionDeniedDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title:
          "Bạn chưa cấp quyền lấy vị trí của bạn! Hãy cập nhật quyền truy cập vị trí.",
      btnCancelOnPress: () {},
      btnCancelText: "Thoát",
    ).show();
  }

  void _showLocationServiceDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title: "Dịch vụ vị trí đang tắt! Vui lòng bật dịch vụ vị trí.",
      btnCancelOnPress: () {},
      btnCancelText: "Thoát",
    ).show();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void handleProfileState(BuildContext context, ProfileState state) async {
    if (state.isLoading) return;

    if (state.code == 401 || state.code == 403) {
      showSessionExpiredDialog(context);
    }
    if (state.onlineSuccess == false) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: state.msg,
        btnCancelOnPress: () {},
        btnCancelText: "Thoát",
      ).show();
    }

    if (state.onlineSuccess == true && !_hasFetchedProfile) {
      setState(() {
        _hasFetchedProfile = true;
      });
      cubitProfile.getUserProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
        bloc: homeCubit,
        listener: (context, homeState) {
          if (homeState.isLogout || homeState.isLoading) {
            showLoadingDialog(context, null, null);
          }
          if (homeState.logoutSuccess == true && homeState.code == 200) {
            hideLoadingDialog(context);
            GetIt.I<SocketService>().disconnect();
            context.go(AppRoutes.loginScreen);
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
          if (homeState.success == true && homeState.code == 200) {
            hideLoadingDialog(context);

            cubitProfile.getUserProfile();
            homeCubit.resetState();
          }
          if (homeState.success == false && homeState.code != 200) {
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
        },
        builder: (context, homeState) {
          return BlocConsumer(
              bloc: cubitProfile,
              listener: handleProfileState,
              builder: (_, ProfileState profileState) {
                var driverData = profileState.currentUser?.data;
                return TopLayout.loading(
                  showLoading: profileState.isLoading || profileState.operating,
                  child: Scaffold(
                    key: _scaffoldKey,
                    backgroundColor: violet100,
                    appBar: AppBar(
                      backgroundColor: violet100,
                      leading: GestureDetector(
                        onTap: () {
                          _scaffoldKey.currentState?.openDrawer();
                        },
                        child: Container(
                          color: violet100,
                          padding: const EdgeInsets.all(8),
                          child: Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: violet600),
                            child: Icon(
                              CupertinoIcons.bars,
                              color: colorWhite,
                            ),
                          ),
                        ),
                      ),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Transform.scale(
                            scale: 0.8,
                            child: Switch.adaptive(
                              splashRadius: 20,
                              value: driverData?.cActivityStatus == "online",
                              activeColor: green500,
                              inactiveThumbColor: grey800,
                              inactiveTrackColor: grey400,
                              onChanged: (value) {
                                setState(() {
                                  _hasFetchedProfile = false;
                                });
                                cubitProfile.updateActivityStatus(
                                  status: value ? "online" : "offline",
                                );
                              },
                            ),
                          ),
                          Text(
                            driverData?.cActivityStatus == "online"
                                ? "Online"
                                : "Offline",
                            style: SharedTextTheme.bold16.copyWith(
                              color: driverData?.cActivityStatus == "online"
                                  ? green500
                                  : grey800,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        AppButton.primaryButton(
                          "Điều hướng",
                          buttonSize: const Size(30, 25),
                          borderRadius: 16,
                          onPressed: () {},
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                            onTap: () {},
                            child: const Icon(CupertinoIcons.bell_solid,
                                color: yellow600, size: 30)),
                        SizedBox(width: 10.w),
                      ],
                    ),
                    drawer: _drawer(context, driverData),
                    body: _currentPosition == null
                        ? const Center(
                            child: CupertinoActivityIndicator(
                                radius: 50, animating: true, color: yellow500))
                        : GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: _currentPosition!,
                              zoom: 16,
                            ),
                            onMapCreated: (controller) {},
                            mapType: MapType.normal,
                            trafficEnabled: true,
                            tiltGesturesEnabled: true,
                            compassEnabled: true,
                            scrollGesturesEnabled: true,
                            rotateGesturesEnabled: true,
                            zoomControlsEnabled: true,
                            zoomGesturesEnabled: true,
                            liteModeEnabled: true,
                            markers: _markers,
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            onCameraMove: (position) {
                              setState(() {
                                _currentPosition = position.target;
                              });
                            },
                          ),
                  ),
                );
              });
        });
  }

  Widget _drawer(BuildContext context, ProfileDriverData? driverData) {
    bool isKycPending(ProfileDriverData? data) {
      return data?.cKycStatus?.toLowerCase() == 'pending';
    }

    void handleRestrictedNavigation({
      required BuildContext context,
      required ProfileDriverData? driverData,
      required VoidCallback onAllowed,
    }) {
      if (isKycPending(driverData)) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.warning,
          animType: AnimType.rightSlide,
          title: "Hồ sơ của bác tài đang được xử lý",
          desc:
              "Vui lòng đến văn phòng để ký quỹ và hoàn tất xác thực KYC. Cảm ơn bác tài!",
          btnOkOnPress: () {},
          btnOkText: "ĐÓNG",
        ).show();
      } else {
        onAllowed();
      }
    }

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.7,
      child: SidebarX(
        showToggleButton: false,
        controller: _sidebarController,
        theme: SidebarXTheme(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: violet100,
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: SharedTextTheme.medium14.copyWith(color: black),
          selectedTextStyle: SharedTextTheme.bold14.copyWith(color: violet500),
          itemTextPadding: const EdgeInsets.only(left: 16),
          selectedItemTextPadding: const EdgeInsets.only(left: 16),
          selectedItemDecoration: BoxDecoration(
            color: violet200,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        headerDivider: Column(
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.05),
            Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: yellow500, width: 2)),
              child: CircleAvatar(
                radius: 40,
                backgroundImage: NetworkImage(driverData?.cAvatar ?? ""),
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              (driverData?.cFullName ?? "").capitalizeEachWord(),
              style: SharedTextTheme.bold16.copyWith(color: black),
            )
          ],
        ),
        footerDivider: Column(
          children: [
            const Divider(color: Colors.grey),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title:
                  const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.of(context).pop();
                await Future.delayed(const Duration(milliseconds: 100));
                AwesomeDialog(
                        // ignore: use_build_context_synchronously
                        context: context,
                        dialogType: DialogType.question,
                        animType: AnimType.scale,
                        title: "Bạn muốn đăng xuất?",
                        btnOkText: "Đăng xuất",
                        btnOkOnPress: () {
                          homeCubit.logout();
                        },
                        btnCancelOnPress: () {},
                        btnCancelText: "Thoát")
                    .show();
              },
            ),
          ],
        ),
        items: [
          SidebarXItem(
            icon: CupertinoIcons.home,
            label: 'Trang chủ',
            onTap: () {
              Navigator.of(context).pop();
              context.go(AppRoutes.mainScreen);
            },
          ),
          SidebarXItem(
            icon: CupertinoIcons.list_bullet,
            label: 'Đơn hàng đã nhận',
            onTap: () {
              handleRestrictedNavigation(
                context: context,
                driverData: driverData,
                onAllowed: () {
                  Navigator.of(context).pop();
                  context.goNamed(DriverOrderRoute.routeName);
                },
              );
            },
          ),
          SidebarXItem(
            icon: Icons.wallet_rounded,
            label: 'Thu nhập',
            onTap: () {
              handleRestrictedNavigation(
                context: context,
                driverData: driverData,
                onAllowed: () {
                  Navigator.of(context).pop();
                  context.goNamed(DriverIncomeRoutes.routeName);
                },
              );
            },
          ),
          SidebarXItem(
            icon: CupertinoIcons.square_list,
            label: 'Nhiệm vụ',
            onTap: () {
              handleRestrictedNavigation(
                context: context,
                driverData: driverData,
                onAllowed: () {
                  Navigator.of(context).pop();
                  // context.go(AppRoutes.taskScreen);
                },
              );
            },
          ),
          SidebarXItem(
            icon: CupertinoIcons.settings_solid,
            label: 'Cài đặt dịch vụ',
            onTap: () {
              handleRestrictedNavigation(
                context: context,
                driverData: driverData,
                onAllowed: () {
                  context.go(SettingServiceRoute.routeName, extra: driverData);
                },
              );
            },
          ),
          SidebarXItem(
            icon: CupertinoIcons.person_add_solid,
            label: 'Giới thiệu nhận thưởng',
            onTap: () {
              handleRestrictedNavigation(
                context: context,
                driverData: driverData,
                onAllowed: () {
                  Navigator.of(context).pop();
                },
              );
            },
          ),
          SidebarXItem(
            icon: CupertinoIcons.heart_circle,
            label: 'Bảo hiểm',
            onTap: () {
              handleRestrictedNavigation(
                context: context,
                driverData: driverData,
                onAllowed: () {
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
