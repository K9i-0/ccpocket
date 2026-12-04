import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier, kIsWeb;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/logger.dart';
import '../l10n/app_localizations.dart';
import '../models/messages.dart';

bool shouldUseLocalNotificationFallback({
  required bool isBackground,
  required bool remoteNotificationsReady,
}) => isBackground && !remoteNotificationsReady;

class NotificationService extends ChangeNotifier {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _activeSessionId;
  String? _activeProvider;
  Object? _activeSessionOwner;
  bool _notifyScheduled = false;

  String? get activeSessionId => _activeSessionId;
  String? get activeProvider => _activeProvider;

  /// Called when the user taps a notification. The [payload] string
  /// (typically a sessionId) is forwarded.
  void Function(String? payload)? onNotificationTap;

  Future<void> init() async {
    if (kIsWeb) return;
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );
    // Permission is asked for after initialization (see below), not by it:
    // initialize() would only return once the user has answered, and startup
    // waits for this method. On macOS the question is a banner that is easy
    // to miss, and the window stayed black until it was answered.
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open Sozoro',
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Create the notification channel eagerly so FCM uses it instead of
    // the low-priority fcm_fallback_notification_channel.
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'ccpocket_channel',
          'Sozoro',
          description: 'Claude Code session notifications',
          importance: Importance.high,
        ),
      );
    }

    _initialized = true;
    unawaited(_requestDarwinPermissions());
  }

  /// Asks for notification permission on iOS and macOS without holding up the
  /// caller. The system asks the user only the first time.
  Future<void> _requestDarwinPermissions() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      await _plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (error) {
      logger.error('[NotificationService] permission request failed', error);
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    onNotificationTap?.call(response.payload);
  }

  void setActiveSession({
    required String sessionId,
    required String provider,
    Object? owner,
  }) {
    _activeSessionOwner = owner;
    if (_activeSessionId == sessionId && _activeProvider == provider) return;
    _activeSessionId = sessionId;
    _activeProvider = provider;
    _notifyListenersSafely();
  }

  void clearActiveSession({
    String? sessionId,
    String? provider,
    Object? owner,
  }) {
    if (owner != null && !identical(owner, _activeSessionOwner)) return;
    if (sessionId != null && _activeSessionId != sessionId) return;
    if (provider != null && _activeProvider != provider) return;
    if (_activeSessionId == null && _activeProvider == null) return;
    _activeSessionOwner = null;
    _activeSessionId = null;
    _activeProvider = null;
    _notifyListenersSafely();
  }

  void _notifyListenersSafely() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    final canNotifyNow =
        phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks;
    if (canNotifyNow) {
      notifyListeners();
      return;
    }
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      notifyListeners();
    });
  }

  bool isActiveSession({required String sessionId, required String provider}) {
    return _activeSessionId == sessionId && _activeProvider == provider;
  }

  /// Dismiss all previously shown notifications from the notification center.
  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  Future<void> show({
    required String title,
    required String body,
    int id = 0,
    String? payload,
  }) async {
    if (!_initialized) return;

    const androidDetails = AndroidNotificationDetails(
      'ccpocket_channel',
      'Sozoro',
      channelDescription: 'Claude Code session notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const macosDetails = DarwinNotificationDetails();
    const linuxDetails = LinuxNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: macosDetails,
      linux: linuxDetails,
    );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  Future<void> showApprovalNotification(
    PermissionRequestMessage permission, {
    required AppLocalizations l,
    int id = 1,
    String? payload,
  }) {
    final copy = ApprovalNotificationCopy.from(permission, l: l);
    return show(title: copy.title, body: copy.body, id: id, payload: payload);
  }

  Future<void> showSessionCompleteNotification({
    required String body,
    int id = 3,
    String? payload,
  }) {
    return show(
      title: 'Session Complete',
      body: body,
      id: id,
      payload: payload,
    );
  }
}

class ApprovalNotificationCopy {
  final String title;
  final String body;

  const ApprovalNotificationCopy({required this.title, required this.body});

  factory ApprovalNotificationCopy.from(
    PermissionRequestMessage message, {
    required AppLocalizations l,
  }) {
    if (message.usesAskUserUi) {
      return ApprovalNotificationCopy(
        title: l.approvalQuestionNotificationTitle,
        body: message.summary,
      );
    }
    if (message.toolName == 'ExitPlanMode') {
      return ApprovalNotificationCopy(
        title: l.approvalRequiredNotificationTitle,
        body: l.exitPlanModeNotificationBody,
      );
    }

    final presentation = message.presentation;
    return ApprovalNotificationCopy(
      title: l.approvalRequiredNotificationTitle,
      body: presentation.summary,
    );
  }
}
