import 'package:vchat/core/exceptions/api_error_code.dart';
import 'package:vchat/core/exceptions/failure.dart';
import 'package:vchat/l10n/app_localizations.dart';

/// The only place an error becomes user-facing text.
extension ApiErrorL10n on AppLocalizations {
  /// What to show the user for [failure].
  String failureMessage(Failure failure) =>
      apiErrorMessage(failure.code, serverMessage: failure.serverMessage);

  /// Localized text for [code]. For [ApiErrorCode.unknown], falls back to
  /// the backend's [serverMessage] (English, but better than nothing for a
  /// code this app version doesn't know), then to [errorUnknown].
  String apiErrorMessage(ApiErrorCode code, {String? serverMessage}) =>
      switch (code) {
        ApiErrorCode.internalServerError => errorInternalServerError,
        ApiErrorCode.routeNotFound => errorRouteNotFound,
        ApiErrorCode.requestInvalidJson => errorRequestInvalidJson,
        ApiErrorCode.validationMissingFields => errorValidationMissingFields,
        ApiErrorCode.validationInvalidId => errorValidationInvalidId,
        ApiErrorCode.validationFailed => errorValidationFailed,
        ApiErrorCode.resourceConflict => errorResourceConflict,
        ApiErrorCode.authInvalidCredentials => errorAuthInvalidCredentials,
        ApiErrorCode.authUserAlreadyExists => errorAuthUserAlreadyExists,
        ApiErrorCode.authTokenMissing => errorAuthTokenMissing,
        ApiErrorCode.authTokenInvalid => errorAuthTokenInvalid,
        ApiErrorCode.authTokenExpired => errorAuthTokenExpired,
        ApiErrorCode.authUserNotFound => errorAuthUserNotFound,
        ApiErrorCode.authAdminRequired => errorAuthAdminRequired,
        ApiErrorCode.userNotFound => errorUserNotFound,
        ApiErrorCode.userEmailImmutable => errorUserEmailImmutable,
        ApiErrorCode.userInvalidUsername => errorUserInvalidUsername,
        ApiErrorCode.userUsernameTaken => errorUserUsernameTaken,
        ApiErrorCode.chatNotFound => errorChatNotFound,
        ApiErrorCode.chatNotParticipant => errorChatNotParticipant,
        ApiErrorCode.chatSelfMessage => errorChatSelfMessage,
        ApiErrorCode.appVersionNotFound => errorAppVersionNotFound,
        ApiErrorCode.noInternet => errorNoInternet,
        ApiErrorCode.timeout => errorTimeout,
        ApiErrorCode.invalidResponse => errorInvalidResponse,
        ApiErrorCode.recordingFailed => errorRecordingFailed,
        ApiErrorCode.unknown =>
          (serverMessage == null || serverMessage.trim().isEmpty)
              ? errorUnknown
              : serverMessage,
      };
}
