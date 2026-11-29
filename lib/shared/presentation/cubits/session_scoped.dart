import 'package:flutter_bloc/flutter_bloc.dart';

/// For cubits that hold one user's data and must forget it on logout.
///
/// [reset] returns the cubit to its initial state and starts a new session.
/// Async work captures [session] before awaiting and checks
/// [isCurrentSession] after, so a request that started before logout can't
/// put the previous user's data back on screen.
mixin SessionScoped<S> on Cubit<S> {
  int _session = 0;

  /// The session work started in. Capture it before an `await`.
  int get session => _session;

  bool isCurrentSession(int session) => session == _session;

  /// The state a fresh session starts in.
  S get initialSessionState;

  /// Called on logout, before the next user can log in.
  void reset() {
    _session++;
    onReset();
    emit(initialSessionState);
  }

  /// Clears any fields outside the state. Runs before the initial state is
  /// emitted.
  void onReset() {}
}
