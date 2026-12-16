import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgWidget extends SvgPicture {
  SvgWidget.asset(
    super.assetName, {
    super.key,
    Color? color,
    super.fit = BoxFit.contain,
    super.width,
    super.height,
    super.theme,
  }) : super.asset(
          colorFilter: color == null ? null : ColorFilter.mode(color, BlendMode.srcIn),
        );
}
