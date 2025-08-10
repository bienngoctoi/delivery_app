import 'package:delivery_app/shared/consts/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

import '../../core/core.dart';

class PrimaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PrimaryAppBar({
    Key? key,
    this.actions,
    required this.title,
    this.toolbarHeight,
    this.bottom,
    this.leading,
    this.elevation,
    this.backgroundColor,
    this.onBackgroundColor,
    this.titleStyle,
    this.titleWidget,
    this.leadingWidth,
    this.titleSpacing,
    this.shapeBorder,
    this.shadowColor,
    this.leadingColor,
  }) : super(key: key);

  final ShapeBorder? shapeBorder;
  final List<Widget>? actions;
  final Widget? titleWidget;
  final String title;
  final double? elevation;
  final double? toolbarHeight;
  final PreferredSizeWidget? bottom;
  final Widget? leading;
  final double? leadingWidth;
  final double? titleSpacing;
  final TextStyle? titleStyle;
  final Color? backgroundColor;
  final Color? onBackgroundColor;
  final Color? shadowColor;
  final Color? leadingColor;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight != null
      ? toolbarHeight!
      : bottom != null
          ? 96.0
          : kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return AppBar(
      shape: shapeBorder,
      iconTheme: IconThemeData(
        color: theme.colorScheme.onSurface,
      ),
      toolbarHeight: bottom != null ? 96 : toolbarHeight ?? kToolbarHeight,
      backgroundColor: backgroundColor ?? violet800,
      elevation: elevation ?? 0.0,
      titleTextStyle:
          titleStyle ?? SharedTextTheme.superBold16.copyWith(color: colorWhite),
      leadingWidth: leadingWidth,
      titleSpacing: titleSpacing,
      leading: leading ??
          IconButton(
            icon: Icon(
              CupertinoIcons.back,
              size: 30,
              color: leadingColor ?? colorWhite,
            ),
            onPressed: () {
              context.pop();
            },
          ),
      automaticallyImplyLeading: leading == null,
      centerTitle: true,
      title: titleWidget ??
          Text(title,
              style: titleStyle ??
                  SharedTextTheme.superBold16.copyWith(color: colorWhite)),
      actions: actions,
      bottom: bottom,
      shadowColor: shadowColor,
    );
  }
}
