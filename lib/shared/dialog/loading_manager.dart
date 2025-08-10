import 'dart:developer';

import 'package:delivery_app/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';

LoadingDialogRoute? _loading;

void showSimpleLoadingDialog(
  BuildContext context, {
  bool canPop = false,
}) {
  // Navigator.of(context).push(LoadingDialogRoute(context));
  dissmissSimpleLoadingDialog(context);
  _loading = LoadingDialogRoute(context, canPop: canPop)..show();
}

dissmissSimpleLoadingDialog(BuildContext context) {
  _loading?.dissmiss();
  _loading = null;
  // Navigator.of(context).pop();
}

class LoadingDialogRoute extends DialogRoute {
  LoadingDialogRoute(
    this.context, {
    bool canPop = false,
    Widget? title,
  }) : super(
          context: context,
          builder: (context) => PopScope(
            canPop: canPop,
            child: const Dialog.fullscreen(
              backgroundColor: Colors.transparent,
              child: Center(
                child: AppLoadingImage(),
              ),
            ),
          ),
        );

  final BuildContext context;

  void show() async {
    await Future.delayed(Duration.zero);
    if (!context.mounted) return;
    Navigator.of(context).push(this).catchError((e, s) {
      log('$e\n$s', name: '[Show Dialog Error]');
    });
  }

  void dissmiss() {
    try {
      navigator?.removeRoute(this);
    } catch (e, s) {
      log('$e\n$s', name: '[Dissmiss Dialog Error]');
    }
  }
}
