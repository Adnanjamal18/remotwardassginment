import 'package:local_auth/local_auth.dart';

class BiometricService {
  BiometricService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  Future<bool> authenticateOwner({
    String reason = 'Authenticate to export feedback data',
  }) async {
    final isSupported = await _localAuth.isDeviceSupported();
    if (!isSupported) {
      return false;
    }
    return _localAuth.authenticate(
      localizedReason: reason,
      persistAcrossBackgrounding: true,
    );
  }
}

