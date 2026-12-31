import 'package:flutter_test/flutter_test.dart';
import 'package:capora/services/auth_service.dart';

void main() {
  group('AuthService', () {
    test('rejects weak passwords and registers valid user', () {
      final auth = AuthService.instance;
      expect(AuthService.validatePasswordStrength('weak'), isNotNull);

      final res = auth.register(
        name: 'Test User',
        email: 'test_user_rbac@capora.app',
        password: 'Strong@2026',
        userRole: UserRole.viewer,
      );
      expect(res.success, isTrue);
      expect(res.user?.canManageShelters, isFalse);
      expect(res.user?.canCheckInOut, isFalse);
    });

    test('login fails with wrong password and succeeds with demo admin', () {
      final auth = AuthService.instance;
      final fail = auth.login(
        email: 'admin@capora.app',
        password: 'WrongPassword1!',
      );
      expect(fail.success, isFalse);

      final ok = auth.login(
        email: 'admin@capora.app',
        password: 'Capora@2026',
      );
      expect(ok.success, isTrue);
      expect(ok.user?.canManageUsers, isTrue);
    });
  });
}
