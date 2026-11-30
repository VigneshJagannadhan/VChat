import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vignesh_project_01/core/exceptions/api_error_code.dart';
import 'package:vignesh_project_01/core/exceptions/failure.dart';
import 'package:vignesh_project_01/core/services/hive_service.dart';
import 'package:vignesh_project_01/core/services/session_events.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/core/themes/chat_colors.dart';
import 'package:vignesh_project_01/features/auth/data/models/auth/auth_model.dart';
import 'package:vignesh_project_01/features/auth/domain/repositories/auth_repository.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_cubit.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_states.dart';
import 'package:vignesh_project_01/features/auth/presentation/views/auth_view.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';
import 'package:vignesh_project_01/shared/domain/repositories/fcm_repository.dart';
import 'package:vignesh_project_01/shared/others/providers/token_provider.dart';

/// Every sign-in and sign-up fails with [failure].
class _FailingAuthRepository extends Fake implements AuthRepository {
  _FailingAuthRepository(this.failure);

  Failure failure;

  @override
  Future<Either<Failure, AuthModel>> signIn({
    required Map<String, dynamic> userData,
  }) async => Left(failure);

  @override
  Future<Either<Failure, AuthModel>> signUp({
    required Map<String, dynamic> userData,
  }) async => Left(failure);
}

class _Unused<T> extends Fake {}

class _FakeStorage extends _Unused<StorageService> implements StorageService {}

class _FakeHive extends _Unused<HiveService> implements HiveService {}

class _FakeSocket extends _Unused<SocketService> implements SocketService {}

class _FakeFcm extends _Unused<FcmRepository> implements FcmRepository {}

class _FakeToken extends _Unused<TokenProvider> implements TokenProvider {}

AuthCubit _cubit(AuthRepository repo) => AuthCubit(
  fcmRepository: _FakeFcm(),
  authRepository: repo,
  storageService: _FakeStorage(),
  hiveService: _FakeHive(),
  socketService: _FakeSocket(),
  tokenProvider: _FakeToken(),
  sessionEvents: SessionEvents(),
);

const _invalidCredentials = Failure(code: ApiErrorCode.authInvalidCredentials);
const _alreadyExists = Failure(code: ApiErrorCode.authUserAlreadyExists);
const _missingFields = Failure(code: ApiErrorCode.validationMissingFields);
const _serverError = Failure(code: ApiErrorCode.internalServerError);

void main() {
  group('AuthCubit failure placement', () {
    Future<AuthFailure> failWith(Failure failure, {bool login = true}) async {
      final cubit = _cubit(_FailingAuthRepository(failure));
      login
          ? await cubit.login(email: 'a@b.co', password: 'x')
          : await cubit.register(name: 'Al', email: 'a@b.co', password: 'x');
      return cubit.state as AuthFailure;
    }

    test('invalid credentials go under the password field', () async {
      final state = await failWith(_invalidCredentials);
      expect(state.field, AuthField.password);
      expect(state.revalidateForm, isFalse);
    });

    test('existing account goes under the email field', () async {
      final state = await failWith(_alreadyExists, login: false);
      expect(state.field, AuthField.email);
    });

    test('missing fields re-run form validation', () async {
      final state = await failWith(_missingFields, login: false);
      expect(state.field, isNull);
      expect(state.revalidateForm, isTrue);
    });

    test('anything else falls through to the generic message', () async {
      final state = await failWith(_serverError);
      expect(state.field, isNull);
      expect(state.revalidateForm, isFalse);
    });

    test('clearFieldError drops a field error but not a generic one', () async {
      final repo = _FailingAuthRepository(_invalidCredentials);
      final cubit = _cubit(repo);
      await cubit.login(email: 'a@b.co', password: 'x');
      cubit.clearFieldError();
      expect(cubit.state, isA<AuthInitial>());

      repo.failure = _serverError;
      await cubit.login(email: 'a@b.co', password: 'x');
      cubit.clearFieldError();
      expect(cubit.state, isA<AuthFailure>());
    });
  });

  group('AuthView', () {
    late _FailingAuthRepository repo;

    Future<void> pumpView(WidgetTester tester, Failure failure) async {
      repo = _FailingAuthRepository(failure);
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => _cubit(repo),
          child: MaterialApp(
            theme: ThemeData(extensions: const [ChatColors.dark]),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AuthView(),
          ),
        ),
      );
    }

    Finder field(String label) => find.widgetWithText(TextField, label);
    String? errorUnder(WidgetTester t, String label) =>
        t.widget<TextField>(field(label)).decoration?.errorText;

    Future<void> login(WidgetTester tester) async {
      await tester.enterText(field('Email'), 'a@b.co');
      await tester.enterText(field('Password'), 'wrong');
      await tester.tap(find.bySemanticsLabel('Login').last);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('invalid credentials show under password, no snackbar', (
      tester,
    ) async {
      await pumpView(tester, _invalidCredentials);
      await login(tester);

      expect(errorUnder(tester, 'Password'), 'Incorrect email or password.');
      expect(find.byType(SnackBar), findsNothing);

      await tester.enterText(field('Password'), 'retry');
      await tester.pump();
      expect(errorUnder(tester, 'Password'), isNull, reason: 'edit clears it');
    });

    testWidgets('other errors still use the snackbar', (tester) async {
      await pumpView(tester, _serverError);
      await login(tester);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(errorUnder(tester, 'Password'), isNull);
    });
  });
}
