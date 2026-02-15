import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureKV {
  static const _storage = FlutterSecureStorage();
  static const _kDeviceKey = "nutriwalk_device_key_v1";

  static Future<String> getOrCreateDeviceKey() async {
    final existing = await _storage.read(key: _kDeviceKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final key = base64UrlEncode(List<int>.generate(32, (i) => (DateTime.now().microsecondsSinceEpoch + i) % 255));
    await _storage.write(key: _kDeviceKey, value: key);
    return key;
  }
}
