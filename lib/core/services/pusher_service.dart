import 'dart:convert';
import 'dart:developer';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

typedef TransactionUpdateCallback = void Function(
    Map<String, dynamic> transactionData);

class PusherService {
  static const String _key = "ae0bcd134a781efb61a8";
  static const String _cluster = "ap1";

  late PusherChannelsFlutter _pusher;
  PusherChannel? _channel;
  bool _isConnected = false;
  TransactionUpdateCallback? _onTransactionUpdate;

  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  void setTransactionUpdateCallback(TransactionUpdateCallback callback) {
    _onTransactionUpdate = callback;
  }

  Future<void> initialize() async {
    _pusher = PusherChannelsFlutter.getInstance();

    try {
      await _pusher.init(
        apiKey: _key,
        cluster: _cluster,
        onConnectionStateChange: (currentState, previousState) {
          log('Pusher connection state: $currentState');
          _isConnected = currentState == 'CONNECTED';
        },
        onError: (String message, int? code, dynamic exception) {
          log('Pusher error: $message, code: $code, exception: $exception');
        },
        onEvent: (event) {
          log('Global event received: ${event.eventName}');
        },
      );
    } catch (e) {
      log('Error initializing Pusher: $e');
    }
  }

  Future<void> connect() async {
    if (!_isConnected) {
      try {
        await _pusher.connect();
      } catch (e) {
        log('Error connecting to Pusher: $e');
      }
    }
  }

  Future<void> disconnect() async {
    if (_isConnected) {
      try {
        await _pusher.disconnect();
      } catch (e) {
        log('Error disconnecting from Pusher: $e');
      }
    }
  }

  Future<void> subscribeToTransaction(String orderId, {int? userId}) async {
    // final channelName = 'transaction.$userId.$orderId';
    const channelName = 'transaction.180.TXN123456';
    log('Subscribing to channel: $channelName');

    try {
      _channel = await _pusher.subscribe(
        channelName: channelName,
        onEvent: (event) {
          log('TransactionUpdated event received: ${event.eventName}');
          if (event.eventName == 'TransactionUpdated') {
            _handleTransactionUpdate(event.data);
          }
        },
        onSubscriptionSucceeded: (data) {
          log('Successfully subscribed to $channelName');
        },
        onSubscriptionError: (error) {
          log('Subscription error for $channelName: $error');
          _pusher.unsubscribe(channelName: channelName);
          _pusher.disconnect();
        },
      );
    } catch (e) {
      log('Error subscribing to channel: $e');
    }
  }

  Future<void> unsubscribeFromTransaction() async {
    if (_channel != null) {
      try {
        await _pusher.unsubscribe(channelName: _channel!.channelName);
        _channel = null;
      } catch (e) {
        log('Error unsubscribing from channel: $e');
      }
    }
  }

  void _handleTransactionUpdate(dynamic data) async {
    if (data != null) {
      try {
        Map<String, dynamic> transactionData;

        if (data is String) {
          transactionData = json.decode(data);
        } else if (data is Map<String, dynamic>) {
          transactionData = data;
        } else {
          log('Unexpected data type: ${data.runtimeType}');
          return;
        }

        log('Transaction data: $transactionData');

        // ✅ Truy cập đúng vào transactionData (sau khi decode)
        final status = transactionData['status'];
        final message = transactionData['message'];
        // ignore: unused_local_variable
        final soundEffect = transactionData['sound_effect'];

        AwesomeNotifications().createNotification(
          content: NotificationContent(
            id: 1,
            channelKey: 'general',
            title: 'Thông báo giao dịch $status',
            body: message,
            notificationLayout: NotificationLayout.BigText,
          ),
        );

        // AwesomeDialog(
        //         context: navigatorKey.currentContext!,
        //         dialogType: DialogType.info,
        //         animType: AnimType.rightSlide,
        //         title: "Thoại giao dịch",
        //         desc: message,
        //         btnOkOnPress: () {},
        //         btnOkText: 'ĐÓNG')
        //     .show();

        if (_onTransactionUpdate != null) {
          _onTransactionUpdate!(transactionData);
        }
      } catch (e) {
        log('Error parsing transaction data: $e');
      }
    }
  }

  bool get isConnected => _isConnected;

  PusherChannel? get currentChannel => _channel;
}

extension PusherServiceExtension on GetIt {
  PusherService get pusherService => get<PusherService>();
}
