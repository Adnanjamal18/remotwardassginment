import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthService authService}) : this._(authService);

  AuthBloc._(this._authService) : super(const AuthState()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignInWithGoogleRequested>(_onSignInWithGoogleRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  final AuthService _authService;

  void _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) {
    final user = _authService.currentUser;
    if (user != null) {
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          ownerName: user.displayName ?? 'Device Owner',
          ownerEmail: user.email ?? '',
          ownerPhotoUrl: user.photoURL,
        ),
      );
    } else {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onSignInWithGoogleRequested(
    AuthSignInWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, errorMessage: null));
    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            errorMessage: 'Sign in was cancelled.',
          ),
        );
        return;
      }
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          ownerName: user.displayName ?? 'Device Owner',
          ownerEmail: user.email ?? '',
          ownerPhotoUrl: user.photoURL,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authService.signOut();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
