import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurePinService {
  static const _key = 'secure_pin';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getPin() => _storage.read(key: _key);

  Future<void> setPin(String pin) => _storage.write(key: _key, value: pin);

  Future<void> clearPin() => _storage.delete(key: _key);
}
