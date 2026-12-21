import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:user_repository/user_repository.dart';

part 'sign_up_event.dart';
part 'sign_up_state.dart';

class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  final UserRepository _userRepository;

  SignUpBloc({required this._userRepository}) : super(SignUpInitial()) {
    on<SignUpRequired>((event, emit) async {
      emit(SignUpProcess());
      try {
        final MyUser user = await _userRepository.signUp(
          event.user,
          event.password,
        );
        await _userRepository.setUserData(user);
        emit(SignUpSuccess());
      } on FirebaseAuthException catch (e) {
        final message = switch (e.code) {
          'email-already-in-use' =>
            'This email is already registered. Try logging in instead.',
          'invalid-email' => 'Please enter a valid email address.',
          'weak-password' =>
            'Password is too weak. Use a stronger password.',
          'network-request-failed' =>
            'Network error. Please check your connection.',
          _ => e.message ?? 'Signup failed. Please try again.',
        };
        emit(SignUpFailure(message: message));
      } catch (_) {
        emit(const SignUpFailure(
          message: 'Signup failed. Please try again.',
        ));
      }
    });
  }
}
