import 'package:local_auth/local_auth.dart';
import 'secure_storage_service.dart';

class BiometricService {
  final LocalAuthentication _localAuth;
  final SecureStorageService _storage;

  BiometricService({
    LocalAuthentication? localAuth,
    required SecureStorageService storage,
  })  : _localAuth = localAuth ?? LocalAuthentication(),
        _storage = storage;

  Future<bool> isBiometricAvailable() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to access FinTrack',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> enableBiometric() async {
    await _storage.saveString('biometric_enabled', 'true');
  }

  Future<void> disableBiometric() async {
    await _storage.saveString('biometric_enabled', 'false');
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.getString('biometric_enabled');
    return value == 'true';
  }
}
