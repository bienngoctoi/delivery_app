import 'dart:developer';

import 'package:delivery_app/shared/consts/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomLoadingDialog extends StatelessWidget {
  final String? title;
  final String? message;
  final bool isDismissible;

  const CustomLoadingDialog({
    Key? key,
    this.title,
    this.message,
    this.isDismissible = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CupertinoActivityIndicator(
              animating: true,
              color: yellow500,
              radius: 25,
            ),
            const SizedBox(height: 16),
            Text(
              title ?? "Đang xử lý",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message ?? "Vui lòng đợi trong giây lát",
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

void showLoadingDialog(BuildContext context, String? title, String? message) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return CustomLoadingDialog(
        title: title,
        message: message,
      );
    },
  ).then((_) => log('Dialog closed'));
}

void hideLoadingDialog(BuildContext context) {
  Navigator.of(context).pop();
}
