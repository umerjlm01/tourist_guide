import 'package:rxdart/rxdart.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/usecases/auth/auth_usecases.dart';
import '../../../core/error/failures.dart';

// ─────────────────────────────────────────────────────────────
// AUTH STATES
// ─────────────────────────────────────────────────────────────
abstract class AuthState {}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final UserEntity user;
  AuthAuthenticated(this.user);
}
class AuthUnauthenticated extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
class AuthSuccess extends AuthState {
  final UserEntity user;
  AuthSuccess(this.user);
}

// ─────────────────────────────────────────────────────────────
// AUTH EVENTS (input data classes)
// ─────────────────────────────────────────────────────────────
abstract class AuthEvent {}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  LoginEvent({required this.email, required this.password});
}

class SignupEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  SignupEvent({required this.name, required this.email, required this.password});
}

class LogoutEvent extends AuthEvent {}

class CheckAuthEvent extends AuthEvent {}

// ─────────────────────────────────────────────────────────────
// AUTH BLOC — built entirely with RxDart BehaviorSubject
//
// Architecture:
//   • _eventSink (BehaviorSubject) receives all AuthEvents
//   • _stateSubject (BehaviorSubject) broadcasts AuthState
//   • switchMap ensures only the latest event is processed
//     (cancels in-flight login if the user taps again quickly)
// ─────────────────────────────────────────────────────────────
class AuthBloc {
  final LoginUseCase _loginUseCase;
  final SignupUseCase _signupUseCase;
  final LogoutUseCase _logoutUseCase;
  final IsAuthenticatedUseCase _isAuthenticatedUseCase;

  /// Internal event bus — receives all actions from the UI.
  final BehaviorSubject<AuthEvent> _eventSubject = BehaviorSubject<AuthEvent>();

  /// Output stream of state — widgets subscribe to this.
  /// BehaviorSubject replays the latest state to late subscribers.
  final BehaviorSubject<AuthState> _stateSubject =
      BehaviorSubject<AuthState>.seeded(AuthInitial());

  // ── Public API ──────────────────────────────────────────────

  /// Input sink — push events from the UI.
  Sink<AuthEvent> get eventSink => _eventSubject.sink;

  /// Output stream — listen for state changes in StreamBuilder.
  Stream<AuthState> get stateStream => _stateSubject.stream;

  /// Convenience getters for directly adding specific events.
  void login(String email, String password) =>
      _eventSubject.add(LoginEvent(email: email, password: password));

  void signup(String name, String email, String password) =>
      _eventSubject.add(SignupEvent(name: name, email: email, password: password));

  void logout() => _eventSubject.add(LogoutEvent());

  void checkAuth() => _eventSubject.add(CheckAuthEvent());

  AuthBloc({
    required LoginUseCase loginUseCase,
    required SignupUseCase signupUseCase,
    required LogoutUseCase logoutUseCase,
    required IsAuthenticatedUseCase isAuthenticatedUseCase,
  })  : _loginUseCase = loginUseCase,
        _signupUseCase = signupUseCase,
        _logoutUseCase = logoutUseCase,
        _isAuthenticatedUseCase = isAuthenticatedUseCase {
    // Wire events → state via switchMap.
    // switchMap cancels any in-flight async work when a new event arrives.
    _eventSubject
        .switchMap<AuthState>(_handleEvent)
        .listen(_stateSubject.add);
  }

  /// Maps each incoming [AuthEvent] to a stream of [AuthState].
  Stream<AuthState> _handleEvent(AuthEvent event) async* {
    if (event is CheckAuthEvent) {
      yield* _handleCheckAuth();
    } else if (event is LoginEvent) {
      yield* _handleLogin(event);
    } else if (event is SignupEvent) {
      yield* _handleSignup(event);
    } else if (event is LogoutEvent) {
      yield* _handleLogout();
    }
  }

  Stream<AuthState> _handleCheckAuth() async* {
    final isAuth = await _isAuthenticatedUseCase();
    if (isAuth) {
      // We don't have the full user here from cache; emit a minimal state
      yield AuthAuthenticated(
        UserEntity(
          id: 'cached',
          name: 'User',
          email: '',
          createdAt: DateTime.now(),
        ),
      );
    } else {
      yield AuthUnauthenticated();
    }
  }

  Stream<AuthState> _handleLogin(LoginEvent event) async* {
    yield AuthLoading();
    final result = await _loginUseCase(
      email: event.email,
      password: event.password,
    );
    yield result.fold<AuthState>(
      (Failure failure) => AuthError(failure.message),
      (UserEntity user) => AuthAuthenticated(user),
    );
  }

  Stream<AuthState> _handleSignup(SignupEvent event) async* {
    yield AuthLoading();
    final result = await _signupUseCase(
      name: event.name,
      email: event.email,
      password: event.password,
    );
    yield result.fold<AuthState>(
      (Failure failure) => AuthError(failure.message),
      (UserEntity user) => AuthAuthenticated(user),
    );
  }

  Stream<AuthState> _handleLogout() async* {
    yield AuthLoading();
    await _logoutUseCase();
    yield AuthUnauthenticated();
  }

  /// Must be called when the BLoC is no longer needed to avoid memory leaks.
  void dispose() {
    _eventSubject.close();
    _stateSubject.close();
  }
}
