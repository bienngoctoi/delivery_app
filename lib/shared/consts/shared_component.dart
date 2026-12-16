import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/shared/consts/colors.dart';
import 'package:flutter_svg/svg.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class SharedComponents {
  Future<void> showCustomDialog(BuildContext context,
      {String? title, required Widget body, Widget? header}) async {
    await showDialog(
        context: context,
        builder: (context) {
          return buildCustomDialogContent(
              header: header, title: title, body: body);
        });
  }

  DateTime formatDate({required DateTime dateTime}) {
    // Specify the target time zone (GMT+7)
    DateTime date = dateTime.add(const Duration(hours: 7));

    return date;
  }

  DateTime? convertStringToDateTime({required String? dateString}) {
    try {
      if (dateString != null) {
        List<String> parts = dateString.split('-');
        if (parts.length == 3) {
          int year = int.parse(parts[0]);
          int month = int.parse(parts[1]);
          int day = int.parse(parts[2]);

          return DateTime(year, month, day);
        } else {
          return null; // Invalid format
        }
      }

      return null;
    } catch (e) {
      return null; // Error parsing
    }
  }

  Widget headerCustom() {
    return ClassicHeader(
      idleText: "Kéo để làm mới",
      refreshingText: "Đang làm mới...",
      completeText: "Làm mới thành công",
      failedText: "Làm mới thất bại",
      releaseText: "Thả để làm mới",
      textStyle: SharedTextTheme.bold12.copyWith(color: grey500),
    );
  }

  Widget footerCustom() {
    return ClassicFooter(
      idleText: "Kéo để tải thêm",
      loadingText: "Đang tải thêm...",
      noDataText: "Không có dữ liệu thêm",
      failedText: "Tải thêm thất bại",
      canLoadingText: "Thả để tải thêm dữ liệu",
      textStyle: SharedTextTheme.bold12.copyWith(color: grey500),
    );
  }

  Widget buildCustomDialogContent(
      {Widget? header, String? title, required Widget body}) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                decoration: const BoxDecoration(
                    color: SharedColors.appColorBlue,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    )),
                margin: EdgeInsets.symmetric(horizontal: 30.w),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [header ?? Container()],
                )),
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: SharedColors.appColorBlue),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  )),
              margin: EdgeInsets.symmetric(horizontal: 30.w),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Center(
                      child: Text(
                        title,
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w700),
                      ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                  ],
                  body
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPrimaryButton({required String label, Function()? onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
              color: SharedColors.appColorBlue,
              borderRadius: BorderRadius.circular(8)),
          padding: EdgeInsets.all(8.h),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );

  Widget buildSecondaryButton({required String label, Function()? onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SharedColors.appColor)),
          padding: EdgeInsets.all(8.h),
          child: Text(
            label,
            style: const TextStyle(color: SharedColors.appColor),
            textAlign: TextAlign.center,
          ),
        ),
      );

  Widget developingWidget({String? title, String? subTitle}) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            SharedIcons.iconDeveloping,
          ),
          SizedBox(height: 10.h),
          Text(
            title ?? "Nội dung đang phát triển",
            style: SharedTextTheme.bold18.copyWith(color: grey700),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 5.h),
          Text(
            subTitle ?? "Vui lòng quay lại sau",
            style: SharedTextTheme.regular14.copyWith(color: grey700),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  Widget emptyOrder() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            SharedIcons.icEmptyLocation,
          ),
          SizedBox(height: 10.h),
          Text(
            "Không có đơn hàng đang đợi",
            style: SharedTextTheme.bold18.copyWith(color: grey700),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 5.h),
          Text(
            "Bác tài nghỉ ngơi để chuẩn bị tinh thần nhận đơn hàng",
            style: SharedTextTheme.regular14.copyWith(color: grey700),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }
}
