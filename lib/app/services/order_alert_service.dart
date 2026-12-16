import 'dart:async';
import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:delivery_app/shared/consts/shared_soud.dart';

/// Presentation-side effects kept out of the socket transport.
class OrderAlertService {
  AudioPlayer? _player;
  bool _disposed = false;
  int _generation = 0;

  Future<void> notify() async {
    if (_disposed) return;
    final generation = _generation;
    try {
      final player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.release);
      if (_disposed || generation != _generation) return;
      await player.play(AssetSource(SharedSoud.newOrder));
    } catch (_) {
      log('New order sound unavailable', name: 'OrderAlert');
    }
    if (_disposed || generation != _generation) return;
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: 1,
          channelKey: 'general',
          title: 'Đơn hàng mới',
          body: 'Bạn được phân bổ đơn hàng mới',
          notificationLayout: NotificationLayout.BigText,
        ),
      );
    } catch (_) {
      log('New order notification unavailable', name: 'OrderAlert');
    }
  }

  void stop() {
    ++_generation;
    final player = _player;
    if (player != null) unawaited(player.stop().catchError((Object _) {}));
  }

  void dispose() {
    ++_generation;
    _disposed = true;
    final player = _player;
    _player = null;
    if (player != null) unawaited(player.dispose().catchError((Object _) {}));
  }
}
