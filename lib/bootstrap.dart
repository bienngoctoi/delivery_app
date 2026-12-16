import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:delivery_app/app.dart';
import 'package:delivery_app/core/environment.dart';
import 'package:delivery_app/di/injection.dart';
import 'package:flutter/material.dart';

Future<void> bootstrap(Env environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies(environment: environment);
  _initializeNotifications();
  runApp(App(flavor: environment));
}

void _initializeNotifications() {
  AwesomeNotifications().initialize(
    null,
    [
      NotificationChannel(
        channelKey: 'general',
        channelName: 'Transacttion Notification',
        channelDescription: 'Thông báo khi giao dịch được cập nhật',
        defaultColor: Colors.orange,
        ledColor: Colors.white,
        playSound: true,
        importance: NotificationImportance.High,
      ),
    ],
    debug: true,
  );
}
