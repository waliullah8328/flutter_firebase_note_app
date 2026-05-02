import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ─────────────────────────────────────────────
// Keys
// ─────────────────────────────────────────────
class StorageKeys {
  static const userEmail = 'user_email';
  static const userName = 'user_name';
  static const userId = 'user_id';
  static const isLoggedIn = 'is_logged_in';
  static const rememberMe = 'remember_me';
  static const savedEmail = 'saved_email';
}

// ─────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────
final secureStorageServiceProvider = Provider<SecureStorageService>(
      (ref) => SecureStorageService(),
);

// ─────────────────────────────────────────────
// Service
// ─────────────────────────────────────────────
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService()
      : _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  // ── Write ──────────────────────────────────

  Future<void> saveUserSession({
    required String uid,
    required String email,
    required String? name,
  }) async {
    await Future.wait([
      _storage.write(key: StorageKeys.userId, value: uid),
      _storage.write(key: StorageKeys.userEmail, value: email),
      _storage.write(key: StorageKeys.userName, value: name ?? ''),
      _storage.write(key: StorageKeys.isLoggedIn, value: 'true'),
    ]);
  }

  Future<void> saveRememberMe({required String email}) async {
    await Future.wait([
      _storage.write(key: StorageKeys.rememberMe, value: 'true'),
      _storage.write(key: StorageKeys.savedEmail, value: email),
    ]);
  }

  Future<void> clearRememberMe() async {
    await Future.wait([
      _storage.write(key: StorageKeys.rememberMe, value: 'false'),
      _storage.delete(key: StorageKeys.savedEmail),
    ]);
  }

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: StorageKeys.userId),
      _storage.delete(key: StorageKeys.userEmail),
      _storage.delete(key: StorageKeys.userName),
      _storage.write(key: StorageKeys.isLoggedIn, value: 'false'),
    ]);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // ── Read ───────────────────────────────────

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: StorageKeys.isLoggedIn);
    return value == 'true';
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: StorageKeys.userId);
  }

  Future<String?> getUserEmail() async {
    return await _storage.read(key: StorageKeys.userEmail);
  }

  Future<String?> getUserName() async {
    return await _storage.read(key: StorageKeys.userName);
  }

  Future<bool> isRememberMe() async {
    final value = await _storage.read(key: StorageKeys.rememberMe);
    return value == 'true';
  }

  Future<String?> getSavedEmail() async {
    return await _storage.read(key: StorageKeys.savedEmail);
  }

  Future<Map<String, String?>> getUserSession() async {
    return {
      'uid': await getUserId(),
      'email': await getUserEmail(),
      'name': await getUserName(),
    };
  }
}