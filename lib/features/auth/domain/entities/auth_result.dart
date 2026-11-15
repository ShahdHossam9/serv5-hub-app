class AuthResult {
  const AuthResult({
    this.isAuthenticated = false,
    this.accessToken,
    this.tokenType,
    this.employee,
  });

  final bool isAuthenticated;
  final String? accessToken;
  final String? tokenType;
  final Map<String, dynamic>? employee;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];
    final Map<String, dynamic>? data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : null;
    final dynamic rawEmployee = data?['employee'];

    final String? token = data?['token']?.toString().trim();
    return AuthResult(
      isAuthenticated: token != null && token.isNotEmpty,
      accessToken: token?.isEmpty == true ? null : token,
      tokenType: data?['token_type']?.toString(),
      employee: rawEmployee is Map
          ? Map<String, dynamic>.from(rawEmployee)
          : null,
    );
  }
}
