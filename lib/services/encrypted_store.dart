import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'secure_kv.dart';

class EncryptedStore {
  static String _deriveKey(String deviceKey, String salt) {
    final bytes = utf8.encode("$deviceKey::$salt");
    final digest = sha256.convert(bytes).bytes;
    return base64UrlEncode(digest);
  }

  static String _xor(String input, String key) {
    final data = utf8.encode(input);
    final k = utf8.encode(key);
    final out = List<int>.generate(data.length, (i) => data[i] ^ k[i % k.length]);
    return base64UrlEncode(out);
  }

  static String _unxor(String b64, String key) {
    final data = base64Url.decode(b64);
    final k = utf8.encode(key);
    final out = List<int>.generate(data.length, (i) => data[i] ^ k[i % k.length]);
    return utf8.decode(out);
  }

  static Future<void> setJson(String name, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    final deviceKey = await SecureKV.getOrCreateDeviceKey();
    final key = _deriveKey(deviceKey, name);
    final jsonStr = jsonEncode(value);
    final enc = _xor(jsonStr, key);
    await prefs.setString("enc_$name", enc);
  }

  static Future<T> getJson<T>(String name, T fallback, T Function(Object?) decode) async {
    final prefs = await SharedPreferences.getInstance();
    final enc = prefs.getString("enc_$name");
    if (enc == null) return fallback;

    final deviceKey = await SecureKV.getOrCreateDeviceKey();
    final key = _deriveKey(deviceKey, name);
    try {
      final jsonStr = _unxor(enc, key);
      final obj = jsonDecode(jsonStr);
      return decode(obj);
    } catch (_) {
      return fallback;
    }
  }

  static Future<void> delete(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("enc_$name");
  }
}
