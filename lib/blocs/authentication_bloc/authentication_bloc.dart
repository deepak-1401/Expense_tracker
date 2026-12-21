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
      // Emit unauthenticated immediately so user-scoped BLoCs and screens are
      // torn down before waiting on remote sign-out calls.
      try {
        await userRepository.logOut();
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
