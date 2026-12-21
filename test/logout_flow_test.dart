import 'dart:async';

import 'package:budget_manager/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:budget_manager/screens/setting/setting_section_UI/logout_dialog.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_repository/user_repository.dart';

class _FakeUserRepository implements UserRepository {
  final StreamController<User?> _authController =
      StreamController<User?>.broadcast();

  int logOutCalls = 0;
  bool throwOnLogOut = false;

  @override
  Stream<User?> get user => _authController.stream;

  void emitUser(User? user) => _authController.add(user);

  @override
  Future<void> logOut() async {
    logOutCalls++;
    if (throwOnLogOut) {
      throw Exception('Simulated sign-out error');
    }
    _authController.add(null);
  }

  Future<void> dispose() => _authController.close();

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<Map<String, dynamic>?> getUserProfile() async => null;

  @override
  Future<void> logIn(String email, String password) async {}

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<void> setUserData(MyUser myUser) async {}

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<MyUser> signUp(MyUser myUser, String password) async => myUser;

  @override
  Future<void> updateUserProfile({
    required String name,
    required String age,
    required String gender,
    required String occupation,
    required String selectedAvatar,
  }) async {}
}

void main() {
  group('Logout flow', () {
    late _FakeUserRepository userRepo;
    late AuthenticationBloc authBloc;

    setUp(() {
      userRepo = _FakeUserRepository();
      authBloc = AuthenticationBloc(userRepository: userRepo);
    });

    tearDown(() async {
      await authBloc.close();
      await userRepo.dispose();
    });

    test('LogOutRequired calls logOut and emits unauthenticated', () async {
      authBloc.add(const LogOutRequired());
      await pumpEventQueue();

      expect(userRepo.logOutCalls, 1);
      expect(authBloc.state.status, AuthenticationStatus.unauthenticated);
      expect(authBloc.state.user, isNull);
    });

    test('LogOutRequired still emits unauthenticated if logOut throws',
        () async {
      userRepo.throwOnLogOut = true;

      authBloc.add(const LogOutRequired());
      await pumpEventQueue();

      expect(userRepo.logOutCalls, 1);
      expect(authBloc.state.status, AuthenticationStatus.unauthenticated);
      expect(authBloc.state.user, isNull);
    });

    test('authStateChanges emitting null transitions to unauthenticated',
        () async {
      userRepo.emitUser(null);
      await pumpEventQueue();

      expect(authBloc.state.status, AuthenticationStatus.unauthenticated);
    });

    testWidgets('showLogoutDialog closes cleanly and triggers logout',
        (tester) async {
      await tester.pumpWidget(
        BlocProvider<AuthenticationBloc>.value(
          value: authBloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showLogoutDialog(context),
                  child: const Text('Open Logout'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Logout'));
      await tester.pumpAndSettle();
      expect(find.text('Logout?'), findsOneWidget);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();

      expect(find.text('Logout?'), findsNothing);
      expect(userRepo.logOutCalls, 1);
      expect(authBloc.state.status, AuthenticationStatus.unauthenticated);
    });
  });
}
