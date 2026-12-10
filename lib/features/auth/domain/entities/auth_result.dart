class AuthResult {
  const AuthResult({
    this.isAuthenticated = false,
    this.accessToken,
    this.refreshToken,
    this.tokenType,
    this.expiresInSeconds,
    this.accessExpiresAt,
    this.refreshExpiresAt,
    this.employee,
    this.user,
  });

  final bool isAuthenticated;
  final String? accessToken;
  final String? refreshToken;
  final String? tokenType;
  final int? expiresInSeconds;
  final String? accessExpiresAt;
  final String? refreshExpiresAt;
  final Map<String, dynamic>? employee;
  final Map<String, dynamic>? user;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];
    final Map<String, dynamic>? data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : null;
    final dynamic rawEmployee = data?['employee'];
    final dynamic rawUser = data?['user'];

    String? readString(String key) {
      final String? value = data?[key]?.toString().trim();
      return value == null || value.isEmpty ? null : value;
    }

    final String? token = readString('access_token') ?? readString('token');
    final dynamic rawExpiresIn =
        data?['expires_in_seconds'] ?? data?['expires_in'];
    final int? expiresInSeconds = rawExpiresIn is num
        ? rawExpiresIn.toInt()
        : int.tryParse(rawExpiresIn?.toString() ?? '');
    return AuthResult(
      isAuthenticated: token != null && token.isNotEmpty,
      accessToken: token,
      refreshToken: readString('refresh_token'),
      tokenType: readString('token_type'),
      expiresInSeconds: expiresInSeconds,
      accessExpiresAt: readString('expires_at'),
      refreshExpiresAt: readString('refresh_expires_at'),
      employee: rawEmployee is Map
          ? Map<String, dynamic>.from(rawEmployee)
          : null,
      user: rawUser is Map ? Map<String, dynamic>.from(rawUser) : null,
    );
  }
}
