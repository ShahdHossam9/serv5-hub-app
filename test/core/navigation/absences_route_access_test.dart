import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/navigation/app_routes.dart';
import 'package:serv5_hub/core/navigation/app_routing.dart';
import 'package:serv5_hub/core/network/auth_session_manager.dart';
import 'package:serv5_hub/core/network/tocken_storage_service.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final String role in <String>['employee', 'hr', 'admin']) {
    test('blocks direct absences navigation for $role', () async {
      final AuthSessionManager manager = await _session(role);
      expect(
        AppRouter.evaluateRedirect(
          matchedLocation: AppRoutes.absences,
          sessionManager: manager,
        ),
        AppRoutes.home,
      );
    });
  }

  test('allows direct absences navigation for super admin', () async {
    final AuthSessionManager manager = await _session('super_admin');
    expect(
      AppRouter.evaluateRedirect(
        matchedLocation: AppRoutes.absences,
        sessionManager: manager,
      ),
      isNull,
    );
  });

  test('restricts attendance overview to super admin', () async {
    final AuthSessionManager admin = await _session('admin');
    expect(
      AppRouter.evaluateRedirect(
        matchedLocation: AppRoutes.attendanceOverview,
        sessionManager: admin,
      ),
      AppRoutes.home,
    );
    final AuthSessionManager superAdmin = await _session('super_admin');
    expect(
      AppRouter.evaluateRedirect(
        matchedLocation: AppRoutes.attendanceOverview,
        sessionManager: superAdmin,
      ),
      isNull,
    );
  });

  test('redirects unauthenticated direct navigation to login', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final AuthSessionManager manager = AuthSessionManager(
      tokenStorage: TokenStorageService(),
      prefsHelper: SharedPrefsHelper(sharedPreferences: preferences),
    );
    expect(
      AppRouter.evaluateRedirect(
        matchedLocation: AppRoutes.absences,
        sessionManager: manager,
      ),
      AppRoutes.login,
    );
  });
}

Future<AuthSessionManager> _session(String role) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final AuthSessionManager manager = AuthSessionManager(
    tokenStorage: _TokenStorage(),
    prefsHelper: SharedPrefsHelper(sharedPreferences: preferences),
  );
  await manager.persistAuthenticatedSession(
    accessToken: 'token',
    userRole: role,
  );
  return manager;
}

class _TokenStorage extends TokenStorageService {
  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? accessExpiresAt,
    String? refreshExpiresAt,
  }) async {}
}
