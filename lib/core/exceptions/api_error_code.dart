/// Why a request failed.
///
/// Most values mirror the backend's stable `code` field, which is what the
/// app branches on. The client-only values at the end never come from the
/// server: they describe failures where no usable response arrived.
enum ApiErrorCode {
  internalServerError('INTERNAL_SERVER_ERROR'),
  routeNotFound('ROUTE_NOT_FOUND'),
  requestInvalidJson('REQUEST_INVALID_JSON'),
  validationMissingFields('VALIDATION_MISSING_FIELDS'),
  validationInvalidId('VALIDATION_INVALID_ID'),
  validationFailed('VALIDATION_FAILED'),
  resourceConflict('RESOURCE_CONFLICT'),
  authInvalidCredentials('AUTH_INVALID_CREDENTIALS'),
  authUserAlreadyExists('AUTH_USER_ALREADY_EXISTS'),
  authTokenMissing('AUTH_TOKEN_MISSING'),
  authTokenInvalid('AUTH_TOKEN_INVALID'),
  authTokenExpired('AUTH_TOKEN_EXPIRED'),
  authUserNotFound('AUTH_USER_NOT_FOUND'),
  authAdminRequired('AUTH_ADMIN_REQUIRED'),
  userNotFound('USER_NOT_FOUND'),
  userEmailImmutable('USER_EMAIL_IMMUTABLE'),
  userInvalidUsername('USER_INVALID_USERNAME'),
  userUsernameTaken('USER_USERNAME_TAKEN'),
  chatNotFound('CHAT_NOT_FOUND'),
  chatNotParticipant('CHAT_NOT_PARTICIPANT'),
  chatSelfMessage('CHAT_SELF_MESSAGE'),
  appVersionNotFound('APP_VERSION_NOT_FOUND'),

  // Client-only.

  /// The server could not be reached.
  noInternet(null),

  /// The server was reached but did not answer in time.
  timeout(null),

  /// A response arrived but could not be read (e.g. an HTML error page
  /// from a proxy, or a success body that doesn't match the model).
  invalidResponse(null),

  /// Recording audio on the device failed (mic busy, hardware error).
  recordingFailed(null),

  /// A code this app version doesn't know, or no code at all.
  unknown(null);

  const ApiErrorCode(this.wireValue);

  /// The backend's `code` string, or null for client-only values.
  final String? wireValue;

  static final Map<String, ApiErrorCode> _byWireValue = {
    for (final code in values) ?code.wireValue: code,
  };

  /// Maps the backend's `code` to a value. Unrecognised or null codes map
  /// to [unknown]; client-only values can never be produced from a string.
  static ApiErrorCode fromString(String? value) =>
      _byWireValue[value] ?? unknown;
}
