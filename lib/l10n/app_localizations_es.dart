// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'VChat';

  @override
  String get appName => 'VChat';

  @override
  String get chatListTitle => 'VChat';

  @override
  String get searchLabel => 'Buscar';

  @override
  String get noChatMessage => 'Sin chats';

  @override
  String get sendMessagePlaceholder => '¡Envía un mensaje para comenzar!';

  @override
  String get userProfileTitle => 'Perfil de usuario';

  @override
  String get userListTitle => 'Lista de usuarios';

  @override
  String get searchUserLabel => 'Buscar usuario';

  @override
  String get noUsersFound => 'No se encontraron usuarios';

  @override
  String get noUsers => 'Sin usuarios';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get saveButtonLabel => 'Guardar';

  @override
  String get logoutButtonLabel => 'Cerrar sesión';

  @override
  String get retryButtonLabel => 'Reintentar';

  @override
  String get updateAvailableTitle => 'Actualización disponible';

  @override
  String get updateLaterButtonLabel => 'Actualizar después';

  @override
  String get updateNowButtonLabel => 'Actualizar ahora';

  @override
  String get updateToContinueButtonLabel => 'Actualizar para continuar';

  @override
  String get defaultUpdateMessage =>
      'Una nueva versión de la aplicación está disponible. Por favor, actualiza para continuar.';

  @override
  String get confirmDialogTitle => 'Confirmar';

  @override
  String get okButtonLabel => 'Aceptar';

  @override
  String get cancelButtonLabel => 'Cancelar';

  @override
  String get generalErrorMessage => '¡Algo salió mal!';

  @override
  String get networkErrorMessage => 'Error de red. Por favor, intenta de nuevo';

  @override
  String get settingsButtonTooltip => 'Configuración';

  @override
  String get loadingLabel => 'Cargando...';

  @override
  String get syncingLabel => 'Sincronizando...';

  @override
  String get syncingMessagesLabel => 'Sincronizando los últimos mensajes...';

  @override
  String get typingLabel => 'Escribiendo...';

  @override
  String get messageHint => 'Mensaje';

  @override
  String get showPasswordTooltip => 'Mostrar contraseña';

  @override
  String get hidePasswordTooltip => 'Ocultar contraseña';

  @override
  String get unknownRouteMessage => 'Página no encontrada';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get registerTitle => 'Registrarse';

  @override
  String get registerSuccessTitle => 'Registro exitoso';

  @override
  String get goToHomeButtonLabel => 'Ir a la pantalla de inicio';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get noAccountPrompt => '¿No tienes una cuenta?';

  @override
  String get haveAccountPrompt => '¿Ya tienes una cuenta?';

  @override
  String get forgotPasswordLabel => '¿Olvidaste tu contraseña?';

  @override
  String get featureInProgressMessage => '¡Función en desarrollo!';

  @override
  String get pickProfileImageLabel => 'Elegir una foto de perfil';

  @override
  String get selectLanguageHint => 'Seleccionar idioma';

  @override
  String get todayLabel => 'Hoy';

  @override
  String get yesterdayLabel => 'Ayer';

  @override
  String get confirmDialogMessage =>
      '¿Seguro que quieres realizar esta acción?';

  @override
  String get messageNotSentLabel => 'No enviado. Toca para reintentar';

  @override
  String get retrySendHint => 'Reintentar envío';

  @override
  String unreadMessagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes no leídos',
      one: '1 mensaje no leído',
    );
    return '$_temp0';
  }
}
