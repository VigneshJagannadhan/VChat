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
  String get profileUpdatedMessage => 'Perfil actualizado';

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

  @override
  String get errorUnknown => 'Algo salió mal. Por favor, inténtalo de nuevo.';

  @override
  String get errorNoInternet =>
      'Sin conexión a internet. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get errorTimeout =>
      'Esto está tardando más de lo normal. Por favor, inténtalo de nuevo.';

  @override
  String get errorInvalidResponse =>
      'No pudimos leer la respuesta del servidor. Por favor, inténtalo de nuevo.';

  @override
  String get errorRecordingFailed =>
      'No pudimos grabar el audio. Por favor, inténtalo de nuevo.';

  @override
  String get errorInternalServerError =>
      'Algo salió mal por nuestra parte. Inténtalo de nuevo en un momento.';

  @override
  String get errorRouteNotFound =>
      'Esta función no está disponible ahora. Prueba a actualizar la aplicación.';

  @override
  String get errorRequestInvalidJson =>
      'No pudimos procesar esa solicitud. Por favor, inténtalo de nuevo.';

  @override
  String get errorValidationMissingFields =>
      'Por favor, completa todos los campos obligatorios.';

  @override
  String get errorValidationInvalidId => 'No encontramos lo que buscabas.';

  @override
  String get errorValidationFailed =>
      'Algunos datos no son válidos. Revísalos e inténtalo de nuevo.';

  @override
  String get errorResourceConflict =>
      'Esto se modificó en otro lugar. Actualiza e inténtalo de nuevo.';

  @override
  String get errorAuthInvalidCredentials =>
      'Correo electrónico o contraseña incorrectos.';

  @override
  String get errorAuthUserAlreadyExists =>
      'Ya existe una cuenta con este correo electrónico o nombre. Intenta iniciar sesión.';

  @override
  String get errorAuthTokenMissing => 'Inicia sesión para continuar.';

  @override
  String get errorAuthTokenInvalid =>
      'Tu sesión ya no es válida. Vuelve a iniciar sesión.';

  @override
  String get errorAuthTokenExpired =>
      'Tu sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get errorAuthUserNotFound =>
      'No encontramos tu cuenta. Vuelve a iniciar sesión.';

  @override
  String get errorAuthAdminRequired => 'No tienes permiso para hacer eso.';

  @override
  String get errorUserNotFound => 'No encontramos a ese usuario.';

  @override
  String get errorUserEmailImmutable =>
      'Tu correo electrónico no se puede cambiar.';

  @override
  String get errorUserInvalidUsername =>
      'Ese nombre de usuario no está permitido. Prueba con otro.';

  @override
  String get errorUserUsernameTaken => 'Ese nombre de usuario ya está en uso.';

  @override
  String get errorChatNotFound => 'No encontramos este chat.';

  @override
  String get errorChatNotParticipant => 'No formas parte de este chat.';

  @override
  String get errorChatSelfMessage => 'No puedes iniciar un chat contigo mismo.';

  @override
  String get errorAppVersionNotFound =>
      'No pudimos buscar actualizaciones de la aplicación ahora.';

  @override
  String get serverWakingUpMessage =>
      'Despertando el servidor. Puede tardar hasta un minuto tras un periodo de inactividad.';

  @override
  String get serverWakeFailedMessage =>
      'El servidor está tardando demasiado en iniciarse. Por favor, inténtalo de nuevo.';
}
