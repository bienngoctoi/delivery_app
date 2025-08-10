import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgWidget extends SvgPicture {
  SvgWidget.asset(
    String assetName, {
    super.key,
    super.color,
    super.fit = BoxFit.contain,
    super.width,
    super.height,
    super.theme,
  }) : super.asset(assetName);
}
