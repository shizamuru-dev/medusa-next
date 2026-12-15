import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';

class MailService {
  MailService(this._client, this._preferences);

  final DioClient _client;
  final SharedPreferences _preferences;
  static const _userIdKey = 'mail_user_id';

  String _emailKey(String server) =>
      'mail_email_${base64Url.encode(utf8.encode(server))}';

  String? connectedEmail(String server) =>
      _preferences.getString(_emailKey(server));

  Future<String> _userId() async {
    final existing = _preferences.getString(_userIdKey);
    if (existing != null) return existing;
    final random = Random.secure();
    final id = List.generate(
      32,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await _preferences.setString(_userIdKey, id);
    return id;
  }

  Future<void> connect(
    String email,
    String password, {
    String? fcmToken,
  }) async {
    final server = _client.dio.options.baseUrl;
    final userId = await _userId();
    await _client.post(
      '${server.replaceAll(RegExp(r'/+$'), '')}${ApiConfig.connectMailEndpoint}',
      data: {
        'user_id': userId,
        'email': email,
        'password': password,
        'fcm_token': ?fcmToken,
      },
    );
    await _preferences.setString(_emailKey(server), email);
  }

  Future<void> registerDevice(String token) async {
    final server = _client.dio.options.baseUrl;
    if (connectedEmail(server) == null) return;
    final userId = await _userId();
    await _client.post(
      '${server.replaceAll(RegExp(r'/+$'), '')}${ApiConfig.registerDeviceEndpoint}',
      data: {'user_id': userId, 'fcm_token': token},
    );
  }

  Future<void> disconnect() async {
    final server = _client.dio.options.baseUrl;
    final userId = await _userId();
    await _client.delete(
      '${server.replaceAll(RegExp(r'/+$'), '')}${ApiConfig.disconnectMailEndpoint}/${Uri.encodeComponent(userId)}',
    );
    await _preferences.remove(_emailKey(server));
  }
}
