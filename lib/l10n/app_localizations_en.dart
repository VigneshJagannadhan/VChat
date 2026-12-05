// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'VChat';

  @override
  String get appName => 'VChat';

  @override
  String get chatListTitle => 'VChat';

  @override
  String get searchLabel => 'Search';

  @override
  String get noChatMessage => 'No Chats';

  @override
  String get sendMessagePlaceholder => 'Send a message to get started!';

  @override
  String get userProfileTitle => 'User Profile';

  @override
  String get userListTitle => 'User List';

  @override
  String get searchUserLabel => 'Search user';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get noUsers => 'No Users';

  @override
  String get nameLabel => 'Name';

  @override
  String get emailLabel => 'Email';

  @override
  String get saveButtonLabel => 'Save';

  @override
  String get logoutButtonLabel => 'Logout';

  @override
  String get retryButtonLabel => 'Retry';

  @override
  String get updateAvailableTitle => 'Update Available';

  @override
  String get updateLaterButtonLabel => 'Update Later';

  @override
  String get updateNowButtonLabel => 'Update Now';

  @override
  String get updateToContinueButtonLabel => 'Update to continue';

  @override
  String get defaultUpdateMessage =>
      'A new version of the app is available. Please update to continue.';

  @override
  String get confirmDialogTitle => 'Confirm';

  @override
  String get okButtonLabel => 'OK';

  @override
  String get cancelButtonLabel => 'Cancel';

  @override
  String get settingsButtonTooltip => 'Settings';

  @override
  String get loadingLabel => 'Loading...';

  @override
  String get syncingLabel => 'Syncing...';

  @override
  String get syncingMessagesLabel => 'Syncing latest messages...';

  @override
  String get typingLabel => 'Typing...';

  @override
  String get messageHint => 'Message';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get unknownRouteMessage => 'Page not found';

  @override
  String get loginTitle => 'Login';

  @override
  String get registerTitle => 'Register';

  @override
  String get registerSuccessTitle => 'Successfully registered';

  @override
  String get goToHomeButtonLabel => 'Go to Home screen';

  @override
  String get passwordLabel => 'Password';

  @override
  String get noAccountPrompt => 'Do not have an account?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get forgotPasswordLabel => 'Forgot Password?';

  @override
  String get featureInProgressMessage => 'Feature in progress!';

  @override
  String get pickProfileImageLabel => 'Pick a profile image';

  @override
  String get selectLanguageHint => 'Select language';

  @override
  String get todayLabel => 'Today';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get confirmDialogMessage =>
      'Are you sure you want to perform this action?';

  @override
  String get messageNotSentLabel => 'Not sent. Tap to retry';

  @override
  String get retrySendHint => 'Retry sending';

  @override
  String get profileUpdatedMessage => 'Profile updated';

  @override
  String unreadMessagesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout =>
      'This is taking longer than usual. Please try again.';

  @override
  String get errorInvalidResponse =>
      'We couldn\'t read the server\'s response. Please try again.';

  @override
  String get errorRecordingFailed =>
      'We couldn\'t record audio. Please try again.';

  @override
  String get errorInternalServerError =>
      'Something went wrong on our end. Please try again in a moment.';

  @override
  String get errorRouteNotFound =>
      'This feature isn\'t available right now. Try updating the app.';

  @override
  String get errorRequestInvalidJson =>
      'We couldn\'t process that request. Please try again.';

  @override
  String get errorValidationMissingFields =>
      'Please fill in all required fields.';

  @override
  String get errorValidationInvalidId =>
      'We couldn\'t find what you were looking for.';

  @override
  String get errorValidationFailed =>
      'Some details aren\'t valid. Please check them and try again.';

  @override
  String get errorResourceConflict =>
      'This was changed elsewhere. Refresh and try again.';

  @override
  String get errorAuthInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorAuthUserAlreadyExists =>
      'An account with this email or name already exists. Try logging in.';

  @override
  String get errorAuthTokenMissing => 'Please log in to continue.';

  @override
  String get errorAuthTokenInvalid =>
      'Your session is no longer valid. Please log in again.';

  @override
  String get errorAuthTokenExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get errorAuthUserNotFound =>
      'We couldn\'t find your account. Please log in again.';

  @override
  String get errorAuthAdminRequired => 'You don\'t have permission to do that.';

  @override
  String get errorUserNotFound => 'We couldn\'t find that user.';

  @override
  String get errorUserEmailImmutable => 'Your email address can\'t be changed.';

  @override
  String get errorUserInvalidUsername =>
      'That username isn\'t allowed. Please try a different one.';

  @override
  String get errorUserUsernameTaken => 'That username is already taken.';

  @override
  String get errorChatNotFound => 'We couldn\'t find this chat.';

  @override
  String get errorChatNotParticipant => 'You\'re not part of this chat.';

  @override
  String get errorChatSelfMessage => 'You can\'t start a chat with yourself.';

  @override
  String get errorAppVersionNotFound =>
      'We couldn\'t check for app updates right now.';

  @override
  String get serverWakingUpMessage =>
      'Waking up the server. This can take up to a minute after a period of inactivity.';

  @override
  String get serverWakeFailedMessage =>
      'The server is taking too long to start. Please try again.';
}
