import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/hive_service.dart';
import 'package:vignesh_project_01/core/services/push_notification_service.dart';
import 'package:vignesh_project_01/core/services/session_events.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/features/auth/data/models/auth/auth_model.dart';
import 'package:vignesh_project_01/features/auth/domain/repositories/auth_repository.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_states.dart';
import 'package:vignesh_project_01/shared/domain/repositories/fcm_repository.dart';
import 'package:vignesh_project_01/shared/others/providers/token_provider.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final StorageService storageService;
  final HiveService hiveService;
  final SocketService socketService;
  final TokenProvider tokenProvider;

  AuthCubit({
    required this.fcmRepository,
    required this.authRepository,
    required this.storageService,
    required this.hiveService,
    required this.socketService,
    required this.tokenProvider,
    required SessionEvents sessionEvents,
  }) : super(AuthInitial()) {
    _sessionExpiredSubscription = sessionEvents.expired.listen(
      (code) => logout(reason: code),
    );
  }

  FcmRepository fcmRepository;

  late final StreamSubscription<ApiErrorCode> _sessionExpiredSubscription;
  bool _isLoggingOut = false;

  /// Persists the session and starts realtime services. The access token is
  /// stored before anything else so every request after this is authenticated.
  Future<void> _startSession(AuthModel response) async {
    final token = response.token ?? "";
    await storageService.saveAccessToken(token: token);
    tokenProvider.updateToken(token);
    await storageService.saveRefreshToken(token: token);
    await storageService.saveUserId(id: response.id ?? "");
    await storageService.saveUserEmail(email: response.email ?? "");
    socketService.connect();

    // Push registration is not needed to use the app, and on iOS the APNs
    // token can take up to ~10s, so it must not block login or register.
    unawaited(_registerFcmToken());
  }

  Future<void> _registerFcmToken() async {
    final fcmToken = await locator<PushNotificationService>().getFcmToken();
    if (fcmToken == null || fcmToken.isEmpty) return;
    final result = await fcmRepository.saveToken(token: fcmToken);
    result.fold(
      (failure) => log('FCM token registration failed: $failure'),
      (_) {},
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());

    Either<Failure, AuthModel> authResponse = await authRepository.signUp(
      userData: {"username": name, "email": email, "password": password},
    );

    await authResponse.fold((error) async => emit(_failureState(error)), (
      response,
    ) async {
      await _startSession(response);
      emit(RegisterSuccess());
    });
  }

  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    Either<Failure, AuthModel> authResponse = await authRepository.signIn(
      userData: {"email": email, "password": password},
    );

    await authResponse.fold((error) async => emit(_failureState(error)), (
      response,
    ) async {
      await _startSession(response);
      emit(LoginSuccess());
    });
  }

  /// Decides where [failure] is shown. Codes not listed here fall through
  /// to the generic snackbar.
  AuthFailure _failureState(Failure failure) => switch (failure.code) {
    ApiErrorCode.authInvalidCredentials => AuthFailure(
      failure: failure,
      field: AuthField.password,
    ),
    // The backend matches on email or username; email is the likelier clash.
    ApiErrorCode.authUserAlreadyExists => AuthFailure(
      failure: failure,
      field: AuthField.email,
    ),
    ApiErrorCode.validationMissingFields => AuthFailure(
      failure: failure,
      revalidateForm: true,
    ),
    _ => AuthFailure(failure: failure),
  };

  /// Drops an inline field error once the user edits the form or switches
  /// between login and register.
  void clearFieldError() {
    final current = state;
    if (current is AuthFailure && current.field != null) emit(AuthInitial());
  }

  /// Clears the session and emits [LoggedOut], which the app root turns
  /// into navigation to login. [reason] is set when the backend ended the
  /// session, and is shown on the login screen.
  Future<void> logout({ApiErrorCode? reason}) async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;
    try {
      emit(AuthLoading());
      // The backend already rejected the token, so this call would fail.
      if (reason == null) await fcmRepository.removeToken();
      // Before clearing storage, so no incoming message is written into
      // the cleared cache, and the next user doesn't rejoin these rooms.
      socketService.endSession();
      await storageService.clearAll();
      tokenProvider.clear();
      await hiveService.clearAll();
      emit(LoggedOut(reason: reason));
    } finally {
      _isLoggingOut = false;
    }
  }

  @override
  Future<void> close() async {
    await _sessionExpiredSubscription.cancel();
    return super.close();
  }
}
