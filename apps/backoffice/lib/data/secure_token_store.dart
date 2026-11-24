// Ready for copy; adapt the storage key.
import 'package:api_client/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final class SecureTokenStore implements TokenStore {
  const SecureTokenStore({this.key = 'rafstoran_session'});

  final String key;

  // The data protection keychain needs a provisioning profile; the login keychain also works in unsigned builds.
  final _storage = const FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false));

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String token) => _storage.write(key: key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: key);
}
