import 'dart:convert';
import 'dart:io';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../adaptive_widgets.dart';
import '../logger.dart';
import '../models/message.dart' as maily;
import '../routes/routes.dart';
import 'model.dart';

/// Handles background notification taps
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse notificationResponse) {
  NotificationService.instance._selectNotification(notificationResponse);
}

class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();

  /// Retrieves the instance of the notification service
  static NotificationService get instance => _instance;

  static const String _messagePayloadStart = 'msg:';
  final _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  /// Initializes notifications and returns the payload if a mail notification
  /// launched the app.
  Future<MailNotificationPayload?> init({
    bool checkForLaunchDetails = true,
  }) async {
    // print('init notification service...');
    // set up local notifications:
    // initialize the plugin. app_icon needs to be a added as a drawable
    // resource to the Android head project
    if (defaultTargetPlatform == TargetPlatform.windows) {
      // Windows is not yet supported:
      return null;
    }
    const android = AndroidInitializationSettings('ic_stat_notification');
    final ios = DarwinInitializationSettings();
    const macos = DarwinInitializationSettings();
    final initSettings = InitializationSettings(
      android: android,
      iOS: ios,
      macOS: macos,
    );
    await _flutterLocalNotificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _selectNotification,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    if (Platform.isAndroid) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }
    if (checkForLaunchDetails) {
      final launchDetails = await _flutterLocalNotificationsPlugin
          .getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        return _parseMailPayload(launchDetails.notificationResponse?.payload);
      }
    }

    return null;
  }

  Future<List<MailNotificationPayload>> getActiveMailNotifications() =>
      // TODO(RV): wait until active notification also return the payload
      Future.value([]);

  MailNotificationPayload? _parseMailPayload(String? payloadText) {
    if (payloadText == null || !payloadText.startsWith(_messagePayloadStart)) {
      return null;
    }
    final json = jsonDecode(payloadText.substring(_messagePayloadStart.length));

    return MailNotificationPayload.fromJson(json);
  }

  void _selectNotification(NotificationResponse response) {
    final payload = _parseMailPayload(response.payload);
    if (payload == null) return;

    final context = Routes.navigatorKey.currentContext;
    if (context == null) {
      logger.e('Unable to show notification: no context found');

      return;
    }

    context.pushNamed(Routes.mailDetailsForNotification, extra: payload);
  }

  Future sendLocalNotificationForMailMessage(maily.Message message) =>
      sendLocalNotificationForMail(
        message.mimeMessage,
        message.source.getMimeSource(message)?.mailClient.account.email ??
            message.account.email,
      );

  Future sendLocalNotificationForMail(
    MimeMessage mimeMessage,
    String accountEmail,
  ) {
    String retrieveFromName() {
      final mimeFrom = mimeMessage.from;
      final personalName = mimeFrom != null && mimeFrom.isNotEmpty
          ? mimeFrom.first.personalName
          : mimeMessage.sender?.personalName;
      if (personalName != null && personalName.isNotEmpty) {
        return personalName;
      }
      final email = mimeFrom != null && mimeFrom.isNotEmpty
          ? mimeFrom.first.email
          : mimeMessage.sender?.email;
      if (email != null && email.isNotEmpty) {
        return email;
      }

      return '';
    }

    final notificationId = mimeMessage.guid ?? 0;
    final from = retrieveFromName();

    final subject = mimeMessage.decodeSubject();
    final payload = MailNotificationPayload.fromMail(mimeMessage, accountEmail);
    final payloadText = _messagePayloadStart + jsonEncode(payload.toJson());

    return _sendLocalNotification(
      notificationId,
      from,
      subject,
      payloadText: payloadText,
      when: mimeMessage.decodeDate(),
    );
  }

  Future<void> _sendLocalNotification(
    int id,
    String title,
    String? text, {
    String? payloadText,
    DateTime? when,
    bool channelShowBadge = true,
  }) async {
    logger.d('sendLocalNotification: $id: $title $text');
    AndroidNotificationDetails? androidPlatformChannelSpecifics;
    DarwinNotificationDetails? iosPlatformChannelSpecifics;
    if (Platform.isAndroid) {
      androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'maily',
        'Mail',
        channelDescription: 'Maily',
        importance: Importance.max,
        priority: Priority.high,
        channelShowBadge: channelShowBadge,
        showWhen: when != null,
        when: when?.millisecondsSinceEpoch,
        sound: const RawResourceAndroidNotificationSound('pop'),
      );
    } else if (PlatformInfo.isIOS) {
      iosPlatformChannelSpecifics = const DarwinNotificationDetails(
        presentSound: true,
        presentBadge: true,
      );
    }
    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );
    await _flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: text,
      notificationDetails: platformChannelSpecifics,
      payload: payloadText,
    );
  }

  void cancelNotificationForMessage(maily.Message message) =>
      cancelNotificationForMime(message.mimeMessage);

  void cancelNotificationForMime(MimeMessage mimeMessage) {
    final guid = mimeMessage.guid;
    if (guid != null) {
      cancelNotification(guid);
    }
  }

  void cancelNotification(int id) {
    if (defaultTargetPlatform != TargetPlatform.windows) {
      _flutterLocalNotificationsPlugin.cancel(id: id);
    }
  }
}
