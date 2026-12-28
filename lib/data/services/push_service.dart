import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'mail_service.dart';

class PushService {
  PushService(this._mail);

  final MailService _mail;
  bool available = false;
  StreamSubscription<String>? _tokenSubscription;

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp();
      available = true;
      _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((
        token,
      ) async {
        try {
          await _mail.registerDevice(token);
        } catch (_) {
          // Retried when the application resumes or restarts.
        }
      }, onError: (Object _) {});
      await sync();
    } catch (_) {
      // Firebase configuration is optional until an Android app is registered.
    }
  }

  Future<bool> hasPermission() async {
    if (!available) return false;
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {
      return false;
    }
  }

  Future<String?> requestToken() async {
    if (!available) return null;
    final settings = await FirebaseMessaging.instance.requestPermission();
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      return null;
    }
    return FirebaseMessaging.instance.getToken();
  }

  Future<void> sync() async {
    if (!available) return;
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return;
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _mail.registerDevice(token);
    } catch (_) {
      // A later resume retries transient Firebase and network errors.
    }
  }

  Future<void> dispose() async => _tokenSubscription?.cancel();
}
