import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'VChat'**
  String get appTitle;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'VChat'**
  String get appName;

  /// No description provided for @chatListTitle.
  ///
  /// In en, this message translates to:
  /// **'VChat'**
  String get chatListTitle;

  /// No description provided for @searchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchLabel;

  /// No description provided for @noChatMessage.
  ///
  /// In en, this message translates to:
  /// **'No Chats'**
  String get noChatMessage;

  /// No description provided for @sendMessagePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Send a message to get started!'**
  String get sendMessagePlaceholder;

  /// No description provided for @userProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfileTitle;

  /// No description provided for @userListTitle.
  ///
  /// In en, this message translates to:
  /// **'User List'**
  String get userListTitle;

  /// No description provided for @searchUserLabel.
  ///
  /// In en, this message translates to:
  /// **'Search user'**
  String get searchUserLabel;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No Users'**
  String get noUsers;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @saveButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButtonLabel;

  /// No description provided for @logoutButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButtonLabel;

  /// No description provided for @retryButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButtonLabel;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get updateAvailableTitle;

  /// No description provided for @updateLaterButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Update Later'**
  String get updateLaterButtonLabel;

  /// No description provided for @updateNowButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get updateNowButtonLabel;

  /// No description provided for @updateToContinueButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Update to continue'**
  String get updateToContinueButtonLabel;

  /// No description provided for @defaultUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of the app is available. Please update to continue.'**
  String get defaultUpdateMessage;

  /// No description provided for @confirmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmDialogTitle;

  /// No description provided for @okButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okButtonLabel;

  /// No description provided for @cancelButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButtonLabel;

  /// No description provided for @settingsButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsButtonTooltip;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingLabel;

  /// No description provided for @syncingLabel.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncingLabel;

  /// No description provided for @syncingMessagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Syncing latest messages...'**
  String get syncingMessagesLabel;

  /// No description provided for @typingLabel.
  ///
  /// In en, this message translates to:
  /// **'Typing...'**
  String get typingLabel;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageHint;

  /// No description provided for @showPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// No description provided for @hidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// No description provided for @unknownRouteMessage.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get unknownRouteMessage;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerTitle;

  /// No description provided for @registerSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Successfully registered'**
  String get registerSuccessTitle;

  /// No description provided for @goToHomeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Go to Home screen'**
  String get goToHomeButtonLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do not have an account?'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @forgotPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordLabel;

  /// No description provided for @featureInProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'Feature in progress!'**
  String get featureInProgressMessage;

  /// No description provided for @pickProfileImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Pick a profile image'**
  String get pickProfileImageLabel;

  /// No description provided for @selectLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguageHint;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// No description provided for @confirmDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to perform this action?'**
  String get confirmDialogMessage;

  /// No description provided for @messageNotSentLabel.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry'**
  String get messageNotSentLabel;

  /// No description provided for @retrySendHint.
  ///
  /// In en, this message translates to:
  /// **'Retry sending'**
  String get retrySendHint;

  /// No description provided for @profileUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdatedMessage;

  /// Unread divider in a chat, and the screen reader label of a chat list unread badge
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{count} unread messages}}'**
  String unreadMessagesLabel(int count);

  /// Fallback for any error the app can't describe more specifically
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking longer than usual. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t read the server\'s response. Please try again.'**
  String get errorInvalidResponse;

  /// Shown when recording a voice message fails on the device
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t record audio. Please try again.'**
  String get errorRecordingFailed;

  /// No description provided for @errorInternalServerError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Please try again in a moment.'**
  String get errorInternalServerError;

  /// No description provided for @errorRouteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This feature isn\'t available right now. Try updating the app.'**
  String get errorRouteNotFound;

  /// No description provided for @errorRequestInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t process that request. Please try again.'**
  String get errorRequestInvalidJson;

  /// No description provided for @errorValidationMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields.'**
  String get errorValidationMissingFields;

  /// No description provided for @errorValidationInvalidId.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorValidationInvalidId;

  /// No description provided for @errorValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Some details aren\'t valid. Please check them and try again.'**
  String get errorValidationFailed;

  /// No description provided for @errorResourceConflict.
  ///
  /// In en, this message translates to:
  /// **'This was changed elsewhere. Refresh and try again.'**
  String get errorResourceConflict;

  /// No description provided for @errorAuthInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errorAuthInvalidCredentials;

  /// No description provided for @errorAuthUserAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email or name already exists. Try logging in.'**
  String get errorAuthUserAlreadyExists;

  /// No description provided for @errorAuthTokenMissing.
  ///
  /// In en, this message translates to:
  /// **'Please log in to continue.'**
  String get errorAuthTokenMissing;

  /// No description provided for @errorAuthTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'Your session is no longer valid. Please log in again.'**
  String get errorAuthTokenInvalid;

  /// No description provided for @errorAuthTokenExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errorAuthTokenExpired;

  /// No description provided for @errorAuthUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your account. Please log in again.'**
  String get errorAuthUserNotFound;

  /// No description provided for @errorAuthAdminRequired.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorAuthAdminRequired;

  /// No description provided for @errorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that user.'**
  String get errorUserNotFound;

  /// No description provided for @errorUserEmailImmutable.
  ///
  /// In en, this message translates to:
  /// **'Your email address can\'t be changed.'**
  String get errorUserEmailImmutable;

  /// No description provided for @errorUserInvalidUsername.
  ///
  /// In en, this message translates to:
  /// **'That username isn\'t allowed. Please try a different one.'**
  String get errorUserInvalidUsername;

  /// No description provided for @errorUserUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get errorUserUsernameTaken;

  /// No description provided for @errorChatNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this chat.'**
  String get errorChatNotFound;

  /// No description provided for @errorChatNotParticipant.
  ///
  /// In en, this message translates to:
  /// **'You\'re not part of this chat.'**
  String get errorChatNotParticipant;

  /// No description provided for @errorChatSelfMessage.
  ///
  /// In en, this message translates to:
  /// **'You can\'t start a chat with yourself.'**
  String get errorChatSelfMessage;

  /// No description provided for @errorAppVersionNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t check for app updates right now.'**
  String get errorAppVersionNotFound;

  /// No description provided for @serverWakingUpMessage.
  ///
  /// In en, this message translates to:
  /// **'Waking up the server. This can take up to a minute after a period of inactivity.'**
  String get serverWakingUpMessage;

  /// No description provided for @serverWakeFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to start. Please try again.'**
  String get serverWakeFailedMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
