import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage.dart';
import '../../data/auth_repository.dart';
import '../../domain/app_user.dart';

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository());

/// Session state. `null` user = logged out.
final authStateProvider =
    AsyncNotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final token = await TokenStorage.readToken();
    if (token == null || token.isEmpty) return null;
    // Validate the stored token against the backend.
    final user = await ref.read(authRepositoryProvider).fetchMe();
    if (user == null) {
      await TokenStorage.clearSession();
      return null;
    }
    return user;
  }

  Future<AuthResult> requestOtp(String phone) =>
      ref.read(authRepositoryProvider).requestOtp(phone);

  Future<AuthResult> verifyOtp(String phone, String code) async {
    final result =
        await ref.read(authRepositoryProvider).verifyOtp(phone, code);
    if (result is AuthSuccess) await _establishSession(result);
    return result;
  }

  Future<AuthResult> register({
    required String phone,
    required String name,
    String? email,
    String? password,
  }) async {
    final result = await ref.read(authRepositoryProvider).register(
          phone: phone,
          name: name,
          email: email,
          password: password,
        );
    if (result is AuthSuccess) await _establishSession(result);
    return result;
  }

  Future<AuthResult> loginWithEmail(String email, String password) async {
    final result = await ref
        .read(authRepositoryProvider)
        .loginWithEmail(email, password);
    if (result is AuthSuccess) await _establishSession(result);
    return result;
  }

  Future<String?> forgotPassword(String email) =>
      ref.read(authRepositoryProvider).forgotPassword(email);

  Future<void> updateProfile({String? name, String? email}) async {
    final updated = await ref
        .read(authRepositoryProvider)
        .updateProfile(name: name, email: email);
    if (updated != null) state = AsyncData(updated);
  }

  Future<void> _establishSession(AuthSuccess result) async {
    await TokenStorage.saveToken(result.token);
    state = AsyncData(result.user);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    await TokenStorage.clearSession();
    state = const AsyncData(null);
  }
}
