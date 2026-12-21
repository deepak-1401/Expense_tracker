import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:user_repository/user_repository.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  late final StreamSubscription<User?> _userSubscription;

  AuthenticationBloc({required this.userRepository})
      : super(const AuthenticationState.unknown()) {
    _userSubscription = userRepository.user.listen(
      (user) => add(AuthenticationUserChanged(user)),
      onError: (_) => add(const AuthenticationUserChanged(null)),
    );

    on<AuthenticationUserChanged>((event, emit) {
      final user = event.user;
      if (user != null) {
        emit(AuthenticationState.authenticated(user));
      } else {
        emit(const AuthenticationState.unauthenticated());
      }
    });

    on<LogOutRequired>((event, emit) async {
      try {
        await userRepository.logOut();
      } catch (_) {
        // Always transition to unauthenticated even if remote cleanup errors,
        // so the user is never trapped on the dashboard.
      } finally {
        emit(const AuthenticationState.unauthenticated());
      }
    });
  }

  @override
  Future<void> close() async {
    await _userSubscription.cancel();
    return super.close();
  }
}
