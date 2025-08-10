// part of 'widgets.dart';

import 'package:delivery_app/core/core.dart';
import 'package:delivery_app/shared/consts/colors.dart';

enum ButtonType { primary, primaryRounded, primary2TextRounded }

class CustomButton extends _CustomButton {
  const CustomButton({
    super.key,
    required super.buttonType,
    required super.text,
    required super.onPressed,
  });

  factory CustomButton.primary(String text, VoidCallback onPressed) {
    return CustomButton(
      buttonType: ButtonType.primary,
      text: text,
      onPressed: onPressed,
    );
  }

  factory CustomButton.primaryRounded(String text, VoidCallback onPressed) {
    return CustomButton(
      buttonType: ButtonType.primaryRounded,
      text: text,
      onPressed: onPressed,
    );
  }

  factory CustomButton.primary2TextRounded(
      String text1, String text2, VoidCallback onPressed) {
    return CustomButton(
      buttonType: ButtonType.primary2TextRounded,
      text: '$text1@$text2',
      onPressed: onPressed,
    );
  }
}

class _CustomButton extends StatelessWidget {
  const _CustomButton({
    super.key,
    required this.buttonType,
    required this.text,
    required this.onPressed,
  });

  final ButtonType buttonType;
  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    switch (buttonType) {
      case ButtonType.primary:
        return buildPrimaryButton();
      case ButtonType.primaryRounded:
        return buildPrimaryRoundedButton();
      case ButtonType.primary2TextRounded:
        return buildPrimary2TextRoundedButton();
    }
  }

  Widget buildPrimaryButton() {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 4.0,
          backgroundColor: Colors.red,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: onPressed,
        child: Text(text,
            style: const TextStyle(fontSize: 14, color: Colors.white)));
  }

  Widget buildPrimaryRoundedButton() {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          backgroundColor: Colors.red,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: onPressed,
        child: Text(text,
            style: const TextStyle(fontSize: 14, color: Colors.white)));
  }

  Widget buildPrimary2TextRoundedButton() {
    var splitText = text.split('@');
    String text1 = splitText[0];
    String text2 = '';
    if (splitText.length > 1) text2 = splitText[1];

    return ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          backgroundColor: Colors.red,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: onPressed,
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(text1,
              style: const TextStyle(fontSize: 14, color: Colors.white)),
          Text(text2, style: const TextStyle(fontSize: 18, color: Colors.white))
        ]));
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.child,
    this.onPressed,
    this.textColor,
    this.backgroundColor,
    this.overlayColor,
    this.textStyle,
    this.borderSide,
    this.buttonSize,
    this.borderRadius,
  });

  factory AppButton.buttonApp(
    String label, {
    VoidCallback? onPressed,
    double? borderRadius,
    bool? isLoading,
    double? height,
  }) {
    return AppButton(
      onPressed: onPressed,
      textColor: Colors.white,
      textStyle: SharedTextTheme.semibold14,
      backgroundColor: yellow500,
      overlayColor: yellow500,
      borderSide: BorderSide.none,
      buttonSize: Size(double.maxFinite, height ?? 48.h),
      borderRadius: borderRadius,
      child: Text(
        label,
        textAlign: TextAlign.center,
      ),
    );
  }

  factory AppButton.primaryButton(
    String label, {
    VoidCallback? onPressed,
    double? borderRadius,
    bool? isLoading,
    double? height,
    Size? buttonSize,
    Color? backgroundColor,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: SharedTextTheme.semibold14,
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    final double labelWidth = textPainter.size.width;
    final double buttonWidth = 2 * labelWidth;

    return AppButton(
      onPressed: onPressed,
      textColor: Colors.white,
      textStyle: SharedTextTheme.semibold14,
      backgroundColor: backgroundColor ?? yellow500,
      overlayColor: backgroundColor ?? yellow500,
      borderSide: BorderSide.none,
      buttonSize: buttonSize ?? Size(buttonWidth, height ?? 48.h),
      borderRadius: borderRadius,
      child: Text(
        label,
        textAlign: TextAlign.center,
      ),
    );
  }

  factory AppButton.redPrimaryCustomChild({
    Widget? widget,
    VoidCallback? onPressed,
    double? borderRadius,
  }) {
    return AppButton(
      onPressed: onPressed,
      textColor: Colors.white,
      backgroundColor: SharedColors.primaryRed,
      overlayColor: SharedColors.pureRed02,
      borderSide: BorderSide.none,
      buttonSize: Size(double.maxFinite, 48.h),
      borderRadius: borderRadius,
      child: widget ?? Container(),
    );
  }

  factory AppButton.blackPrimary(String label, {VoidCallback? onPressed}) {
    return AppButton(
      onPressed: onPressed,
      textColor: Colors.white,
      backgroundColor: SharedColors.neutral2,
      borderSide: BorderSide.none,
      buttonSize: Size(double.maxFinite, 48.h),
      child: Text(label),
    );
  }

  factory AppButton.whitePrimary(String label, {VoidCallback? onPressed}) {
    return AppButton(
      onPressed: onPressed,
      textColor: SharedColors.green,
      backgroundColor: Colors.white,
      overlayColor: SharedColors.green,
      borderSide: const BorderSide(color: SharedColors.green, width: 2),
      buttonSize: Size(double.maxFinite, 48.h),
      child: Text(label),
    );
  }

  factory AppButton.whiteBlackText(
    String label, {
    VoidCallback? onPressed,
    Size? buttonSize,
  }) {
    return AppButton(
      onPressed: onPressed,
      textColor: SharedColors.neutral3,
      backgroundColor: Colors.white,
      overlayColor: SharedColors.neutral6,
      borderSide: const BorderSide(color: SharedColors.neutral6),
      buttonSize: buttonSize ?? Size(double.maxFinite, 48.h),
      child: Text(
        label,
        textAlign: TextAlign.center,
      ),
    );
  }

  factory AppButton.whiteBorderless(
    String label, {
    VoidCallback? onPressed,
    Size? buttonSize,
  }) {
    return AppButton(
      onPressed: onPressed,
      textColor: SharedColors.neutral3,
      textStyle: SharedTextTheme.semibold14,
      backgroundColor: Colors.white,
      overlayColor: SharedColors.neutral6,
      buttonSize: buttonSize ?? Size(double.maxFinite, 48.h),
      borderRadius: 0.0,
      borderSide: BorderSide.none,
      child: Text(
        label,
        textAlign: TextAlign.center,
      ),
    );
  }

  factory AppButton.outlined(
    String label, {
    VoidCallback? onPressed,
    Color? textColor,
    TextStyle? textStyle,
    Size? buttonSize,
  }) {
    return AppButton(
      onPressed: onPressed,
      textColor: textColor ?? SharedColors.primaryRed,
      textStyle: textStyle,
      backgroundColor: Colors.white,
      overlayColor: SharedColors.neutral6,
      borderSide: const BorderSide(color: SharedColors.neutral6),
      buttonSize: buttonSize ?? const Size(double.maxFinite, 32),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  factory AppButton.customOutlined(
    String label, {
    VoidCallback? onPressed,
    Color? textColor,
    Color? backgroundColor,
    Color? borderColor,
    TextStyle? textStyle,
    Size? buttonSize,
  }) {
    return AppButton(
      onPressed: onPressed,
      textColor: textColor ?? SharedColors.primaryRed,
      textStyle: textStyle,
      backgroundColor: backgroundColor,
      overlayColor: SharedColors.neutral6,
      borderSide: BorderSide(color: borderColor ?? SharedColors.neutral6),
      buttonSize: buttonSize ?? const Size(double.maxFinite, 32),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  final VoidCallback? onPressed;
  final Widget child;
  final Color? textColor;
  final Color? backgroundColor;
  final Color? overlayColor;
  final TextStyle? textStyle;
  final BorderSide? borderSide;
  final Size? buttonSize;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        shape: MaterialStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 4),
          ),
        ),
        minimumSize: MaterialStatePropertyAll(buttonSize),
        side: MaterialStatePropertyAll(borderSide),
        foregroundColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return SharedColors.neutral5;
          }
          return textColor;
        }),
        backgroundColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return SharedColors.neutral6;
          }
          return backgroundColor;
        }),
        overlayColor: MaterialStatePropertyAll(overlayColor),
        textStyle: MaterialStateProperty.resolveWith((states) {
          final defaultStyle = SharedTextTheme.medium16.copyWith(
            height: 22 / 16,
          );
          return (textStyle ?? defaultStyle);
        }),
      ),
      child: child,
    );
  }
}

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    this.icon,
    this.padding = const EdgeInsets.all(10),
    this.spaceTextAndIcon = 10,
    required this.text,
    required this.onTap,
    this.decoration,
    this.labelWidth,
  });

  final String text;
  final Widget? icon;
  final Function onTap;
  final double? spaceTextAndIcon;
  final EdgeInsets? padding;
  final BoxDecoration? decoration;
  final double? labelWidth;

  factory CustomIconButton.buttonWithBorder({
    required String text,
    required Function onTap,
    double? labelWidth,
  }) =>
      CustomIconButton(
        text: text,
        onTap: onTap,
        labelWidth: labelWidth,
        decoration: BoxDecoration(
          border: Border.all(color: SharedColors.neutral6, width: 1),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        padding: padding,
        decoration: decoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: labelWidth,
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SharedTextTheme.regular14
                    .copyWith(color: SharedColors.neutral3),
              ),
            ),
            SizedBox(width: spaceTextAndIcon),
            // icon ?? SvgPicture.asset(SharedIcons.arrowDown),
          ],
        ),
      ),
    );
  }
}
