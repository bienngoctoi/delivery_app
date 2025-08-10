import '../../core/core.dart';

class SharedBoxDecoration {
  SharedBoxDecoration._();
  static BoxDecoration myBoxDecoration({
    Color? backgroundColorBorder,
    Color? backgroundColor,
    double? border,
    double? borderRadius,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? Colors.white,
      border: Border.all(
        width: border ?? 1.0.sp,
        color: backgroundColorBorder ?? SharedColors.neutral4,
      ),
      borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? 5.0.sp)),
    );
  }
}
