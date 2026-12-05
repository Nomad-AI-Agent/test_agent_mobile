import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Access token in secure storage, cached in memory so requests don't hit
/// the keystore every time.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  /// Shared instance for code that runs outside Riverpod (e.g. the router).
  static final TokenStore instance = TokenStore();

  static const _key = 'auth_token';

  final FlutterSecureStorage _storage;
  String? _cached;
  bool _loaded = false;

  Future<String?> read() async {
    if (!_loaded) {
      _cached = await _storage.read(key: _key);
      _loaded = true;
    }
    return _cached;
  }

  /// The token as last read (null before the first read, or signed out).
  /// For code that can't wait, like headers on an image request.
  String? get current => _cached;

  Future<bool> hasToken() async => (await read())?.isNotEmpty ?? false;

  Future<void> save(String token) async {
    _cached = token;
    _loaded = true;
    await _storage.write(key: _key, value: token);
  }

  /// Removes the token. Returns true if there was one to remove.
  Future<bool> clear() async {
    final had = await hasToken();
    _cached = null;
    _loaded = true;
    await _storage.delete(key: _key);
    return had;
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore.instance);
