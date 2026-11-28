import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/helpers/app_lifecycle_helper.dart';
import 'package:vignesh_project_01/core/helpers/navigation_helper.dart';
import 'package:vignesh_project_01/core/services/hive_service.dart';
import 'package:vignesh_project_01/core/services/push_notification_service.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/features/auth/data/models/auth/auth_model.dart';
import 'package:vignesh_project_01/features/auth/domain/repositories/auth_repository.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_states.dart';
import 'package:vignesh_project_01/shared/domain/repositories/fcm_repository.dart';
import 'package:vignesh_project_01/shared/others/providers/token_provider.dart';
import 'package:vignesh_project_01/shared/presentation/views/splash_view.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final StorageService storageService;
  final HiveService hiveService;
  final SocketService socketService;
  final TokenProvider tokenProvider;

  AppLifecycleHelper? lifecycleHelper;

  AuthCubit({
    required this.fcmRepository,
    required this.authRepository,
    required this.storageService,
    required this.hiveService,
    required this.socketService,
    required this.tokenProvider,
  }) : super(AuthInitial());

  FcmRepository fcmRepository;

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

    lifecycleHelper = AppLifecycleHelper();
    lifecycleHelper?.start();

    // Push registration is not needed to use the app, and on iOS the APNs
    // token can take up to ~10s, so it must not block login or register.
    unawaited(_registerFcmToken());
  }

  Future<void> _registerFcmToken() async {
    final fcmToken = await locator<PushNotificationService>().getFcmToken();
    if (fcmToken == null || fcmToken.isEmpty) return;
    final result = await fcmRepository.saveToken(token: fcmToken);
    result.fold(
      (failure) => log('FCM token registration failed: ${failure.message}'),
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

    await authResponse.fold(
      (error) async => emit(AuthFailure(failure: error)),
      (response) async {
        await _startSession(response);
        emit(RegisterSuccess());
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    Either<Failure, AuthModel> authResponse = await authRepository.signIn(
      userData: {"email": email, "password": password},
    );

    await authResponse.fold(
      (error) async => emit(AuthFailure(failure: error)),
      (response) async {
        await _startSession(response);
        emit(LoginSuccess());
      },
    );
  }

  Future<void> logout(BuildContext context) async {
    emit(AuthLoading());
    await fcmRepository.removeToken();
    await storageService.clearAll();
    tokenProvider.clear();
    await hiveService.clearAll();
    lifecycleHelper?.dispose();
    emit(AuthInitial());
    if (!context.mounted) return;
    NavigationHelper.pushReplacementNamed(
      context: context,
      route: SplashView.route,
    );
  }
}
