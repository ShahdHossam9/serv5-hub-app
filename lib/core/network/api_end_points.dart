class ApisEndpoints {
  static const String baseUrl = String.fromEnvironment('BASE_URL');
  static const String refresh = 'v1/auth/refresh';
}

abstract class AuthApiKey {
  static const String data = 'data';
  static const String error = 'error';
  static const String code = 'code';
  static const String user = 'user';
  static const String token = 'token';
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String expiresInSeconds = 'expires_in_seconds';
  static const String refreshExpiresInSeconds = 'refresh_expires_in_seconds';
  static const String expiresAt = 'expires_at';
  static const String refreshExpiresAt = 'refresh_expires_at';
}
