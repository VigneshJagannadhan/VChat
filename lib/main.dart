import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vignesh_project_01/core/di/cubits.dart';
import 'package:vignesh_project_01/core/di/locator.dart';
import 'package:vignesh_project_01/core/helpers/firebase_background_handler.dart';
import 'package:vignesh_project_01/core/routes/app_keys.dart';
import 'package:vignesh_project_01/core/routes/app_routes.dart';
import 'package:vignesh_project_01/core/services/hive_service.dart';
import 'package:vignesh_project_01/core/services/push_notification_service.dart';
import 'package:vignesh_project_01/core/services/socket_service.dart';
import 'package:vignesh_project_01/core/services/storage_service.dart';
import 'package:vignesh_project_01/core/themes/app_theme.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_cubit.dart';
import 'package:vignesh_project_01/features/auth/presentation/cubits/auth/auth_states.dart';
import 'package:vignesh_project_01/features/auth/presentation/views/auth_view.dart';
import 'package:vignesh_project_01/firebase_options.dart';
import 'package:vignesh_project_01/l10n/app_localizations.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/locale/locale_cubit.dart';
import 'package:vignesh_project_01/shared/presentation/cubits/locale/locale_states.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await locator<StorageService>().initialize();
  await locator<HiveService>().initialize();
  await locator<PushNotificationService>().initialize();
  locator<SocketService>().connect();

  runApp(const VChat());
}

class VChat extends StatefulWidget {
  const VChat({super.key});

  @override
  State<VChat> createState() => _VChatState();
}

class _VChatState extends State<VChat> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: cubits,
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          // The only place logout navigates, for manual logout and an
          // expired session alike. Clearing the stack stops Back from
          // returning to a signed-in screen.
          if (state case LoggedOut(:final reason)) {
            navigatorKey.currentState?.pushNamedAndRemoveUntil(
              AuthView.route,
              (_) => false,
              arguments: reason,
            );
          }
        },
        child: BlocBuilder<LocaleCubit, LocaleState>(
          builder: (context, state) {
            return MaterialApp(
              navigatorKey: navigatorKey,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              debugShowCheckedModeBanner: false,
              locale: state.locale,
              theme: AppTheme.dark,
              onGenerateRoute: onGenerateRoute,
            );
          },
        ),
      ),
    );
  }
}
