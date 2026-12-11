import '../../../core/network/api_client.dart';
import '../domain/app_user.dart';

/// Result of an auth call that may require OTP before a session exists.
sealed class AuthResult {}

class AuthSuccess extends AuthResult {
  AuthSuccess(this.user, this.token);
  final AppUser user;
  final String token;
}

class OtpRequired extends AuthResult {
  OtpRequired(this.phone);
  final String phone;
}

class AuthFailure extends AuthResult {
  AuthFailure(this.message);
  final String message;
}

/// Customer auth endpoints on the NestJS backend:
///   POST /auth/otp/request   { phone }
///   POST /auth/otp/verify    { phone, code }            -> { token, user }
///   POST /auth/register      { phone, name, email? }    -> { token, user }
///   POST /auth/login/email   { email, password }        -> { token, user }
///   POST /auth/password/forgot { email }                -> sends reset link
///   GET  /auth/me                                       -> user
///   POST /auth/logout                                   -> 204
class AuthRepository {
  Future<AuthResult> requestOtp(String phone) async {
    try {
      await ApiClient.dio.post('/auth/otp/request', data: {'phone': phone});
      return OtpRequired(phone);
    } catch (e) {
      return AuthFailure(ApiClient.errorMessage(e));
    }
  }

  Future<AuthResult> verifyOtp(String phone, String code) async {
    try {
      final res = await ApiClient.dio
          .post('/auth/otp/verify', data: {'phone': phone, 'code': code});
      final data = res.data as Map<String, dynamic>;
      return AuthSuccess(AppUser.fromJson(data['user']),
          data['token'].toString());
    } catch (e) {
      return AuthFailure(ApiClient.errorMessage(e));
    }
  }

  Future<AuthResult> register({
    required String phone,
    required String name,
    String? email,
    String? password,
  }) async {
    try {
      final res = await ApiClient.dio.post('/auth/register', data: {
        'phone': phone,
        'name': name,
        'email': email,
        'password': password,
      });
      final data = res.data as Map<String, dynamic>;
      return AuthSuccess(AppUser.fromJson(data['user']),
          data['token'].toString());
    } catch (e) {
      return AuthFailure(ApiClient.errorMessage(e));
    }
  }

  Future<AuthResult> loginWithEmail(String email, String password) async {
    try {
      final res = await ApiClient.dio.post('/auth/login/email',
          data: {'email': email, 'password': password});
      final data = res.data as Map<String, dynamic>;
      return AuthSuccess(AppUser.fromJson(data['user']),
          data['token'].toString());
    } catch (e) {
      return AuthFailure(ApiClient.errorMessage(e));
    }
  }

  /// Returns null on success, error message on failure.
  Future<String?> forgotPassword(String email) async {
    try {
      await ApiClient.dio
          .post('/auth/password/forgot', data: {'email': email});
      return null;
    } catch (e) {
      return ApiClient.errorMessage(e);
    }
  }

  Future<AppUser?> fetchMe() async {
    try {
      final res = await ApiClient.dio.get('/auth/me');
      return AppUser.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<AppUser?> updateProfile({String? name, String? email}) async {
    try {
      final res = await ApiClient.dio.patch('/auth/me',
          data: {'name': name, 'email': email});
      return AppUser.fromJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await ApiClient.dio.post('/auth/logout');
    } catch (_) {
      // Best effort — local session is cleared regardless.
    }
  }
}
