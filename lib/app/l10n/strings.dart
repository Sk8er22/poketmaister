// The Flutter l10n generator emits legacy compatibility delegates.
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'strings_en.dart';
import 'strings_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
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
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings? of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings);
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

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

  /// Title shown in the app bar of the main screen
  ///
  /// In en, this message translates to:
  /// **'Pocketmaister'**
  String get appTitle;

  /// Label of the bottom navigation tab that shows the articles list
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get bottomNavigationArticles;

  /// Label of the bottom navigation tab that shows the blank page
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get bottomNavigationBlank;

  /// Title for the app update dialog
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get dialogAppUpdateTitle;

  /// Description for the app update dialog
  ///
  /// In en, this message translates to:
  /// **'A new version of Pocketmaister is available. Please update now.'**
  String get dialogAppUpdateDescription;

  /// Button to confirm the app update
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get dialogAppUpdateConfirmationButton;

  /// Button to dismiss the app update
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get dialogAppUpdateDismissButton;

  /// Default error text for an unknown error
  ///
  /// In en, this message translates to:
  /// **'Woops something went wrong, please try again later.'**
  String get defaultErrorMessage;

  /// Text for an unexpected error
  ///
  /// In en, this message translates to:
  /// **'Let\'s help get you back'**
  String get defaultErrorPageDescription;

  /// Text for an unexpected empty page
  ///
  /// In en, this message translates to:
  /// **'Nothing to see here'**
  String get defaultEmptyPageTitle;

  /// Text for an unexpected empty page
  ///
  /// In en, this message translates to:
  /// **'It seems this page has no content...'**
  String get defaultEmptyPageDescription;

  /// Text for a page that failed to load due to no internet connection
  ///
  /// In en, this message translates to:
  /// **'Whoops!'**
  String get defaultNoInternetPageTitle;

  /// Text for a page that failed to load due to no internet connection
  ///
  /// In en, this message translates to:
  /// **'Slow or no internet connection.\nPlease check your internet settings.'**
  String get defaultNoInternetPageDescription;

  /// Generic title for an error
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Text for a button that refreshes the page
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Text for a button that takes the user back to the previous page
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get back;

  /// Error message for item not found on the server
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get networkErrorNotFound;

  /// Error message for no internet connection
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection\nPlease check your internet settings.'**
  String get networkErrorNoInternet;

  /// Error message for weak or limited internet connection
  ///
  /// In en, this message translates to:
  /// **'Slow or no internet connection\nPlease check your connection and try again.'**
  String get networkErrorBadInternet;

  /// Error message for when the server is overloaded
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond.\nPlease try again later.'**
  String get networkErrorServerTimeout;

  /// Error message caused by an incorrect server certificate
  ///
  /// In en, this message translates to:
  /// **'The server certificate is invalid.\nPlease try again later.'**
  String get networkErrorBadCertificate;

  /// Alert title for a forced logout
  ///
  /// In en, this message translates to:
  /// **'You have been logged out'**
  String get loggedOutAlertTitle;

  /// Alert description for a forced logout
  ///
  /// In en, this message translates to:
  /// **'Please login again with your credentials'**
  String get loggedOutAlertDescription;

  /// Alert message when push notifications are permanently disabled
  ///
  /// In en, this message translates to:
  /// **'Push notifications disabled. You can always enable them in your device settings.'**
  String get alertMessagePushNotificationPermanentlyDenied;

  /// Button to open the device's app settings
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettingsButton;

  /// Button to open a push notification deeplink when the app is foregrounded
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get pushNotificationDeeplinkButton;

  /// Label for a password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordField;

  /// Profile item that navigates to 3rd party licenses screen
  ///
  /// In en, this message translates to:
  /// **'Third Party Notices'**
  String get profileLegalLicenses;

  /// Button shown on web, where web pages cannot be embedded in the app, to open the page in a new browser tab
  ///
  /// In en, this message translates to:
  /// **'Open in a new tab'**
  String get webViewOpenInNewTabButton;

  /// No description provided for @poketmaister.
  ///
  /// In en, this message translates to:
  /// **'Pocketmaister'**
  String get poketmaister;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your next move starts here'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Meet Pocketmaister, your tiny guide to big ideas.'**
  String get welcomeBody;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @localNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account stays on this device.'**
  String get localNotice;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Username or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get usernameTaken;

  /// No description provided for @invalidInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a username and a password of at least 8 characters.'**
  String get invalidInput;

  /// No description provided for @storageError.
  ///
  /// In en, this message translates to:
  /// **'Your change could not be saved. Try again.'**
  String get storageError;

  /// No description provided for @tutorialOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Meet your professors'**
  String get tutorialOneTitle;

  /// No description provided for @tutorialOneBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a professor for board games, math, English, logic, geography, or physics.'**
  String get tutorialOneBody;

  /// No description provided for @tutorialTwoTitle.
  ///
  /// In en, this message translates to:
  /// **'Try it, then talk it through'**
  String get tutorialTwoTitle;

  /// No description provided for @tutorialTwoBody.
  ///
  /// In en, this message translates to:
  /// **'Make a move or solve a problem. Add a board or exercise to Chat and keep playing there.'**
  String get tutorialTwoBody;

  /// No description provided for @tutorialThreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get tutorialThreeTitle;

  /// No description provided for @tutorialThreeBody.
  ///
  /// In en, this message translates to:
  /// **'Enable on-device AI to talk with a professor or personalize Home. Your conversations stay on this device.'**
  String get tutorialThreeBody;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @letsPlay.
  ///
  /// In en, this message translates to:
  /// **'Let’s play'**
  String get letsPlay;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @useLightTheme.
  ///
  /// In en, this message translates to:
  /// **'Use light theme'**
  String get useLightTheme;

  /// No description provided for @useDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Use dark theme'**
  String get useDarkTheme;

  /// No description provided for @studioSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get studioSettings;

  /// No description provided for @modelChecking.
  ///
  /// In en, this message translates to:
  /// **'Preparing the on-device model…'**
  String get modelChecking;

  /// No description provided for @modelUnchecked.
  ///
  /// In en, this message translates to:
  /// **'The on-device coach is off.'**
  String get modelUnchecked;

  /// No description provided for @modelConnected.
  ///
  /// In en, this message translates to:
  /// **'The on-device coach is ready.'**
  String get modelConnected;

  /// No description provided for @modelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The model is unavailable. Check that this device supports on-device AI and has it enabled.'**
  String get modelUnavailable;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabBoard.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get tabBoard;

  /// No description provided for @tabChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get tabChat;

  /// No description provided for @studioGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}.'**
  String studioGreeting(String name);

  /// No description provided for @studioIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a tutor to open a practice conversation.'**
  String get studioIntro;

  /// No description provided for @openBoard.
  ///
  /// In en, this message translates to:
  /// **'Open board'**
  String get openBoard;

  /// No description provided for @resumeMatch.
  ///
  /// In en, this message translates to:
  /// **'Resume match'**
  String get resumeMatch;

  /// No description provided for @personalizeHome.
  ///
  /// In en, this message translates to:
  /// **'Home chat'**
  String get personalizeHome;

  /// No description provided for @personalizeHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about your subject or personalize your Home.'**
  String get personalizeHomeBody;

  /// No description provided for @boardTileBody.
  ///
  /// In en, this message translates to:
  /// **'Play a practice game or enter both sides.'**
  String get boardTileBody;

  /// No description provided for @coachTitle.
  ///
  /// In en, this message translates to:
  /// **'Chess coach'**
  String get coachTitle;

  /// No description provided for @coachTileBody.
  ///
  /// In en, this message translates to:
  /// **'Talk through the current position.'**
  String get coachTileBody;

  /// No description provided for @movesTitle.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get movesTitle;

  /// No description provided for @noMoves.
  ///
  /// In en, this message translates to:
  /// **'No moves yet.'**
  String get noMoves;

  /// No description provided for @sideWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get sideWhite;

  /// No description provided for @sideBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get sideBlack;

  /// No description provided for @pieceKing.
  ///
  /// In en, this message translates to:
  /// **'King'**
  String get pieceKing;

  /// No description provided for @pieceQueen.
  ///
  /// In en, this message translates to:
  /// **'Queen'**
  String get pieceQueen;

  /// No description provided for @pieceRook.
  ///
  /// In en, this message translates to:
  /// **'Rook'**
  String get pieceRook;

  /// No description provided for @pieceBishop.
  ///
  /// In en, this message translates to:
  /// **'Bishop'**
  String get pieceBishop;

  /// No description provided for @pieceKnight.
  ///
  /// In en, this message translates to:
  /// **'Knight'**
  String get pieceKnight;

  /// No description provided for @piecePawn.
  ///
  /// In en, this message translates to:
  /// **'Pawn'**
  String get piecePawn;

  /// No description provided for @boardSquare.
  ///
  /// In en, this message translates to:
  /// **'{square}, {side}, {piece}'**
  String boardSquare(String square, String side, String piece);

  /// No description provided for @boardPromote.
  ///
  /// In en, this message translates to:
  /// **'Choose a promotion'**
  String get boardPromote;

  /// No description provided for @boardWinner.
  ///
  /// In en, this message translates to:
  /// **'Checkmate. {side} wins.'**
  String boardWinner(String side);

  /// No description provided for @boardDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get boardDraw;

  /// No description provided for @boardCheck.
  ///
  /// In en, this message translates to:
  /// **'{side} in check'**
  String boardCheck(String side);

  /// No description provided for @boardTurn.
  ///
  /// In en, this message translates to:
  /// **'{side} to move'**
  String boardTurn(String side);

  /// No description provided for @boardUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo move'**
  String get boardUndo;

  /// No description provided for @boardFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip board'**
  String get boardFlip;

  /// No description provided for @boardNew.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get boardNew;

  /// No description provided for @newMatchStarted.
  ///
  /// In en, this message translates to:
  /// **'A new match has started.'**
  String get newMatchStarted;

  /// No description provided for @practiceMode.
  ///
  /// In en, this message translates to:
  /// **'Play the practice engine'**
  String get practiceMode;

  /// No description provided for @practiceModeBody.
  ///
  /// In en, this message translates to:
  /// **'You play White against a local opponent.'**
  String get practiceModeBody;

  /// No description provided for @twoPlayerMode.
  ///
  /// In en, this message translates to:
  /// **'Play both sides'**
  String get twoPlayerMode;

  /// No description provided for @twoPlayerModeBody.
  ///
  /// In en, this message translates to:
  /// **'Play together or enter a match for analysis.'**
  String get twoPlayerModeBody;

  /// No description provided for @liveCoach.
  ///
  /// In en, this message translates to:
  /// **'Live coach'**
  String get liveCoach;

  /// No description provided for @analysisReady.
  ///
  /// In en, this message translates to:
  /// **'Ask for a hint about the current position.'**
  String get analysisReady;

  /// No description provided for @analyzePosition.
  ///
  /// In en, this message translates to:
  /// **'Analyze position'**
  String get analyzePosition;

  /// No description provided for @reviewMatch.
  ///
  /// In en, this message translates to:
  /// **'Review match'**
  String get reviewMatch;

  /// No description provided for @reviewMatchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Review my match and give me one thing to practice.'**
  String get reviewMatchPrompt;

  /// No description provided for @playSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Play {move}'**
  String playSuggestion(String move);

  /// No description provided for @matchChatBody.
  ///
  /// In en, this message translates to:
  /// **'Ask about the position, add a playable board, or enter a move with /move.'**
  String get matchChatBody;

  /// No description provided for @addPracticeToChat.
  ///
  /// In en, this message translates to:
  /// **'Add practice to chat'**
  String get addPracticeToChat;

  /// No description provided for @homeChatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question or change your Home…'**
  String get homeChatHint;

  /// No description provided for @homeNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your app bar now shows {name}.'**
  String homeNameUpdated(String name);

  /// No description provided for @homeCardsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your Home cards are ordered {cards}.'**
  String homeCardsUpdated(String cards);

  /// No description provided for @homeCardsHidden.
  ///
  /// In en, this message translates to:
  /// **'All Home cards are hidden.'**
  String get homeCardsHidden;

  /// No description provided for @homeCoachCard.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get homeCoachCard;

  /// No description provided for @homeAlreadySet.
  ///
  /// In en, this message translates to:
  /// **'Home already matches your request.'**
  String get homeAlreadySet;

  /// No description provided for @homeLiveOn.
  ///
  /// In en, this message translates to:
  /// **'Live coaching is on.'**
  String get homeLiveOn;

  /// No description provided for @homeLiveOff.
  ///
  /// In en, this message translates to:
  /// **'Live coaching is off.'**
  String get homeLiveOff;

  /// No description provided for @homeThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light theme is on.'**
  String get homeThemeLight;

  /// No description provided for @homeThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark theme is on.'**
  String get homeThemeDark;

  /// No description provided for @homeThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Your theme follows the device settings.'**
  String get homeThemeSystem;

  /// No description provided for @matchChatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about the match…'**
  String get matchChatHint;

  /// No description provided for @exampleName.
  ///
  /// In en, this message translates to:
  /// **'Set my app bar name to Alex'**
  String get exampleName;

  /// No description provided for @exampleReorder.
  ///
  /// In en, this message translates to:
  /// **'Put the moves card first'**
  String get exampleReorder;

  /// No description provided for @exampleHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the coach card'**
  String get exampleHide;

  /// No description provided for @exampleDarkAppearance.
  ///
  /// In en, this message translates to:
  /// **'Use dark mode'**
  String get exampleDarkAppearance;

  /// No description provided for @exampleLightAppearance.
  ///
  /// In en, this message translates to:
  /// **'Use light mode'**
  String get exampleLightAppearance;

  /// No description provided for @newerAppearance.
  ///
  /// In en, this message translates to:
  /// **'A newer theme choice took priority.'**
  String get newerAppearance;

  /// No description provided for @exampleNextMove.
  ///
  /// In en, this message translates to:
  /// **'What should I play next?'**
  String get exampleNextMove;

  /// No description provided for @examplePlan.
  ///
  /// In en, this message translates to:
  /// **'What is the plan here?'**
  String get examplePlan;

  /// No description provided for @examplePlayMove.
  ///
  /// In en, this message translates to:
  /// **'/move e4'**
  String get examplePlayMove;

  /// No description provided for @kingThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get kingThinking;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatSend;

  /// No description provided for @matchOlderPosition.
  ///
  /// In en, this message translates to:
  /// **'This advice is for an earlier step.'**
  String get matchOlderPosition;

  /// No description provided for @matchLegalMove.
  ///
  /// In en, this message translates to:
  /// **'That move is legal in this position.'**
  String get matchLegalMove;

  /// No description provided for @matchIllegalMove.
  ///
  /// In en, this message translates to:
  /// **'That move isn’t legal. Check the current board and use its move notation.'**
  String get matchIllegalMove;

  /// No description provided for @matchMovePlayed.
  ///
  /// In en, this message translates to:
  /// **'Move played.'**
  String get matchMovePlayed;

  /// No description provided for @topicChess.
  ///
  /// In en, this message translates to:
  /// **'Chess'**
  String get topicChess;

  /// No description provided for @topicDamas.
  ///
  /// In en, this message translates to:
  /// **'Damas'**
  String get topicDamas;

  /// No description provided for @topicMath.
  ///
  /// In en, this message translates to:
  /// **'Basic Math'**
  String get topicMath;

  /// No description provided for @topicEnglish.
  ///
  /// In en, this message translates to:
  /// **'Everyday English'**
  String get topicEnglish;

  /// No description provided for @topicLogic.
  ///
  /// In en, this message translates to:
  /// **'Logic'**
  String get topicLogic;

  /// No description provided for @topicGeography.
  ///
  /// In en, this message translates to:
  /// **'Geography'**
  String get topicGeography;

  /// No description provided for @topicPhysics.
  ///
  /// In en, this message translates to:
  /// **'Everyday Physics'**
  String get topicPhysics;

  /// No description provided for @lessonOpenPractice.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get lessonOpenPractice;

  /// No description provided for @lessonPracticeBody.
  ///
  /// In en, this message translates to:
  /// **'Answer short questions and learn why each answer works.'**
  String get lessonPracticeBody;

  /// No description provided for @lessonChatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about this subject…'**
  String get lessonChatHint;

  /// No description provided for @lessonEnglishExample.
  ///
  /// In en, this message translates to:
  /// **'When do I use much or many?'**
  String get lessonEnglishExample;

  /// No description provided for @lessonLogicExample.
  ///
  /// In en, this message translates to:
  /// **'If the ground is wet, does that prove it rained?'**
  String get lessonLogicExample;

  /// No description provided for @lessonGeographyExample.
  ///
  /// In en, this message translates to:
  /// **'What does 20° S mean on a map?'**
  String get lessonGeographyExample;

  /// No description provided for @lessonPhysicsExample.
  ///
  /// In en, this message translates to:
  /// **'Can an object move if the net force is zero?'**
  String get lessonPhysicsExample;

  /// No description provided for @lessonPracticeInChat.
  ///
  /// In en, this message translates to:
  /// **'Open a practice card in this chat.'**
  String get lessonPracticeInChat;

  /// No description provided for @lessonCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get lessonCorrect;

  /// No description provided for @topicalQuizInstruction.
  ///
  /// In en, this message translates to:
  /// **'Complete each statement. The on-device model wrote these statements. Check unfamiliar facts against your course material.'**
  String get topicalQuizInstruction;

  /// No description provided for @lessonIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get lessonIncorrect;

  /// No description provided for @lessonNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get lessonNextQuestion;

  /// No description provided for @lessonRestartPractice.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get lessonRestartPractice;

  /// No description provided for @lessonQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String lessonQuestionProgress(int current, int total);

  /// No description provided for @lessonNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No questions answered yet.'**
  String get lessonNoActivity;

  /// No description provided for @lessonActivity.
  ///
  /// In en, this message translates to:
  /// **'{correct} correct out of {total} answered'**
  String lessonActivity(int correct, int total);

  /// No description provided for @tabPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get tabPractice;

  /// No description provided for @openDamas.
  ///
  /// In en, this message translates to:
  /// **'Open Damas board'**
  String get openDamas;

  /// No description provided for @openMath.
  ///
  /// In en, this message translates to:
  /// **'Start math practice'**
  String get openMath;

  /// No description provided for @resumeMath.
  ///
  /// In en, this message translates to:
  /// **'Resume math practice'**
  String get resumeMath;

  /// No description provided for @damasTileBody.
  ///
  /// In en, this message translates to:
  /// **'Play Spanish draughts against the practice engine or with a friend.'**
  String get damasTileBody;

  /// No description provided for @mathTileBody.
  ///
  /// In en, this message translates to:
  /// **'Practice addition, subtraction, multiplication, and division.'**
  String get mathTileBody;

  /// No description provided for @topicCoach.
  ///
  /// In en, this message translates to:
  /// **'{topic} coach'**
  String topicCoach(String topic);

  /// No description provided for @topicCoachTileBody.
  ///
  /// In en, this message translates to:
  /// **'Ask about your current practice.'**
  String get topicCoachTileBody;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @mathProgress.
  ///
  /// In en, this message translates to:
  /// **'Solved {solved} · Attempts {attempts}'**
  String mathProgress(int solved, int attempts);

  /// No description provided for @damasChatBody.
  ///
  /// In en, this message translates to:
  /// **'Ask about the Damas board, captures, or rules.'**
  String get damasChatBody;

  /// No description provided for @mathChatBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for a hint or a worked example for your current problem.'**
  String get mathChatBody;

  /// No description provided for @damasChatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about Damas…'**
  String get damasChatHint;

  /// No description provided for @mathChatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about this problem…'**
  String get mathChatHint;

  /// No description provided for @damasExample.
  ///
  /// In en, this message translates to:
  /// **'What captures are available?'**
  String get damasExample;

  /// No description provided for @damasRulesExample.
  ///
  /// In en, this message translates to:
  /// **'How does a dama move?'**
  String get damasRulesExample;

  /// No description provided for @damasUnrecordedMove.
  ///
  /// In en, this message translates to:
  /// **'That move isn\'t in the current match record.'**
  String get damasUnrecordedMove;

  /// No description provided for @damasRecordedMove.
  ///
  /// In en, this message translates to:
  /// **'Move {moveNumber} · {path}'**
  String damasRecordedMove(int moveNumber, String path);

  /// No description provided for @damasRecordedCapture.
  ///
  /// In en, this message translates to:
  /// **'Captured on {squares}.'**
  String damasRecordedCapture(String squares);

  /// No description provided for @damasRecordedQuiet.
  ///
  /// In en, this message translates to:
  /// **'No pieces were captured.'**
  String get damasRecordedQuiet;

  /// No description provided for @damasRecordedLanding.
  ///
  /// In en, this message translates to:
  /// **'Landed on {square}.'**
  String damasRecordedLanding(String square);

  /// No description provided for @damasCoachQuiet.
  ///
  /// In en, this message translates to:
  /// **'Move to {square} without capturing.'**
  String damasCoachQuiet(String square);

  /// No description provided for @damasCoachCapture.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {This move captures one piece.} other {This move captures {count} pieces.}}'**
  String damasCoachCapture(int count);

  /// No description provided for @damasCoachPromotion.
  ///
  /// In en, this message translates to:
  /// **'It also promotes your piece to a king.'**
  String get damasCoachPromotion;

  /// No description provided for @damasCoachWin.
  ///
  /// In en, this message translates to:
  /// **'{side} wins. The other side has no legal move.'**
  String damasCoachWin(String side);

  /// No description provided for @mathDivisionByZero.
  ///
  /// In en, this message translates to:
  /// **'Division by zero is undefined.'**
  String get mathDivisionByZero;

  /// No description provided for @mathExample.
  ///
  /// In en, this message translates to:
  /// **'Give me a hint without the answer.'**
  String get mathExample;

  /// No description provided for @mathExplainExample.
  ///
  /// In en, this message translates to:
  /// **'Show me a similar example.'**
  String get mathExplainExample;

  /// No description provided for @mathHintReady.
  ///
  /// In en, this message translates to:
  /// **'Get a hint for the problem on screen.'**
  String get mathHintReady;

  /// No description provided for @mathHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Get a hint'**
  String get mathHintTitle;

  /// No description provided for @modelDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'The coach runs on this device. You can practice while the system model is unavailable or downloading.'**
  String get modelDeviceBody;

  /// No description provided for @modelEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable on-device AI'**
  String get modelEnable;

  /// No description provided for @modelAvailable.
  ///
  /// In en, this message translates to:
  /// **'The model is available. Enable it to start coaching.'**
  String get modelAvailable;

  /// No description provided for @modelDownloadRequired.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to download the model for first use.'**
  String get modelDownloadRequired;

  /// No description provided for @modelDownloading.
  ///
  /// In en, this message translates to:
  /// **'The on-device model is downloading. You can keep practicing.'**
  String get modelDownloading;

  /// No description provided for @modelDownload.
  ///
  /// In en, this message translates to:
  /// **'Download on-device AI'**
  String get modelDownload;

  /// No description provided for @modelRetry.
  ///
  /// In en, this message translates to:
  /// **'Check model status'**
  String get modelRetry;

  /// No description provided for @modelAppleDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on Apple Intelligence in Settings to use the coach.'**
  String get modelAppleDisabled;

  /// No description provided for @modelAppleWaiting.
  ///
  /// In en, this message translates to:
  /// **'Apple Intelligence is preparing its model. Check again when it is ready.'**
  String get modelAppleWaiting;

  /// No description provided for @modelWebUnavailable.
  ///
  /// In en, this message translates to:
  /// **'On-device AI needs a supported desktop version of Chrome and a compatible device.'**
  String get modelWebUnavailable;

  /// No description provided for @modelConfigurationRequired.
  ///
  /// In en, this message translates to:
  /// **'This build needs Firebase app and App Check configuration.'**
  String get modelConfigurationRequired;

  /// No description provided for @modelNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'The coach needs an available on-device model. You can keep practicing.'**
  String get modelNotEnabled;

  /// No description provided for @modelReplyFailed.
  ///
  /// In en, this message translates to:
  /// **'The coach couldn’t answer. Try asking a shorter question.'**
  String get modelReplyFailed;

  /// No description provided for @firebaseEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get firebaseEmail;

  /// No description provided for @firebaseNotice.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account. Chats and AI replies stay on this device.'**
  String get firebaseNotice;

  /// No description provided for @firebaseInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get firebaseInvalidCredentials;

  /// No description provided for @firebaseEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account already uses that email. Sign in or reset your password.'**
  String get firebaseEmailTaken;

  /// No description provided for @firebaseInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the email address and password, then try again.'**
  String get firebaseInvalidInput;

  /// No description provided for @firebaseAccessError.
  ///
  /// In en, this message translates to:
  /// **'Sign-in service unavailable. Check your connection and try again.'**
  String get firebaseAccessError;

  /// No description provided for @firebasePasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get firebasePasswordReset;

  /// No description provided for @firebaseResetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account uses this email, a password reset link will arrive shortly.'**
  String get firebaseResetSent;

  /// No description provided for @firebaseGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get firebaseGoogle;

  /// No description provided for @firebaseApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get firebaseApple;

  /// No description provided for @workbenchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which choices are you still considering?'**
  String get workbenchPrompt;

  /// No description provided for @workbenchInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap a choice to set it aside. Tap again to bring it back. This does not submit an answer.'**
  String get workbenchInstruction;

  /// No description provided for @workbenchKept.
  ///
  /// In en, this message translates to:
  /// **'Still considering'**
  String get workbenchKept;

  /// No description provided for @workbenchAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get workbenchAside;

  /// No description provided for @lessonReturnQuestions.
  ///
  /// In en, this message translates to:
  /// **'Back to my exercise'**
  String get lessonReturnQuestions;

  /// No description provided for @lessonHideHelp.
  ///
  /// In en, this message translates to:
  /// **'Hide question help'**
  String get lessonHideHelp;

  /// No description provided for @lessonExploreQuestion.
  ///
  /// In en, this message translates to:
  /// **'Explore this question'**
  String get lessonExploreQuestion;

  /// No description provided for @lessonExploreFallback.
  ///
  /// In en, this message translates to:
  /// **'Look for clues in the question and compare the choices.'**
  String get lessonExploreFallback;

  /// No description provided for @questionCancelForces.
  ///
  /// In en, this message translates to:
  /// **'Slide to cancel equal pushes on both sides.'**
  String get questionCancelForces;

  /// No description provided for @questionTraceMap.
  ///
  /// In en, this message translates to:
  /// **'Trace the route one centimetre at a time.'**
  String get questionTraceMap;

  /// No description provided for @questionTraceJourney.
  ///
  /// In en, this message translates to:
  /// **'Move through time to trace the journey at a steady pace.'**
  String get questionTraceJourney;

  /// No description provided for @questionExtraExample.
  ///
  /// In en, this message translates to:
  /// **'Try a separate example'**
  String get questionExtraExample;

  /// No description provided for @lessonCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get lessonCheckAnswer;

  /// No description provided for @lessonYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Choose your answer'**
  String get lessonYourAnswer;

  /// No description provided for @lessonExampleNotice.
  ///
  /// In en, this message translates to:
  /// **'Try this example to explore the idea. Its numbers may differ from your question.'**
  String get lessonExampleNotice;

  /// No description provided for @lessonMoreTools.
  ///
  /// In en, this message translates to:
  /// **'More learning tools'**
  String get lessonMoreTools;

  /// No description provided for @lessonDrillTab.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get lessonDrillTab;

  /// No description provided for @lessonExploreTab.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get lessonExploreTab;

  /// No description provided for @importDeviceProfile.
  ///
  /// In en, this message translates to:
  /// **'Import a previous device profile'**
  String get importDeviceProfile;

  /// No description provided for @importProfileInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter the username and password you used on this device to restore your chats and progress.'**
  String get importProfileInstructions;

  /// No description provided for @importProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Import profile'**
  String get importProfileAction;

  /// No description provided for @importProfileDone.
  ///
  /// In en, this message translates to:
  /// **'Your device profile is ready.'**
  String get importProfileDone;

  /// No description provided for @practiceConversation.
  ///
  /// In en, this message translates to:
  /// **'Coach conversation'**
  String get practiceConversation;

  /// No description provided for @practiceContinueInChat.
  ///
  /// In en, this message translates to:
  /// **'Continue in chat'**
  String get practiceContinueInChat;

  /// No description provided for @practiceCoachReady.
  ///
  /// In en, this message translates to:
  /// **'Try the activity or ask a question.'**
  String get practiceCoachReady;

  /// No description provided for @lessonWelcome.
  ///
  /// In en, this message translates to:
  /// **'Pick an answer and I’ll explain it. Explore the question for help along the way.'**
  String get lessonWelcome;

  /// No description provided for @lessonQuizSelected.
  ///
  /// In en, this message translates to:
  /// **'Back to the quiz'**
  String get lessonQuizSelected;

  /// No description provided for @lessonExploreSelected.
  ///
  /// In en, this message translates to:
  /// **'Open the lab'**
  String get lessonExploreSelected;

  /// No description provided for @lessonRoundStarted.
  ///
  /// In en, this message translates to:
  /// **'Start the next quiz'**
  String get lessonRoundStarted;

  /// No description provided for @lessonRoundComplete.
  ///
  /// In en, this message translates to:
  /// **'Nice work. You finished the round!'**
  String get lessonRoundComplete;

  /// No description provided for @lessonRoundScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} answers correct'**
  String lessonRoundScore(int correct, int total);

  /// No description provided for @lessonNewQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start next quiz'**
  String get lessonNewQuiz;

  /// No description provided for @lessonScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz complete'**
  String get lessonScoreTitle;

  /// No description provided for @lessonHintRequest.
  ///
  /// In en, this message translates to:
  /// **'Give me one hint for what I’m working on.'**
  String get lessonHintRequest;

  /// No description provided for @lessonActivityChanged.
  ///
  /// In en, this message translates to:
  /// **'This reply is about the previous activity.'**
  String get lessonActivityChanged;

  /// No description provided for @sessionConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get sessionConversation;

  /// No description provided for @sessionFocusActivity.
  ///
  /// In en, this message translates to:
  /// **'Focus activity'**
  String get sessionFocusActivity;

  /// No description provided for @sessionHomeContext.
  ///
  /// In en, this message translates to:
  /// **'Home chat topic'**
  String get sessionHomeContext;

  /// No description provided for @sessionAskCoach.
  ///
  /// In en, this message translates to:
  /// **'Ask your professor…'**
  String get sessionAskCoach;

  /// No description provided for @sessionOpenChess.
  ///
  /// In en, this message translates to:
  /// **'Look at the position and pick a piece to see where it can move. Play a move or ask me what to look for.'**
  String get sessionOpenChess;

  /// No description provided for @sessionOpenDamas.
  ///
  /// In en, this message translates to:
  /// **'Select a piece and look for a capture. The board highlights the legal routes. Play a move or ask me why a capture is required.'**
  String get sessionOpenDamas;

  /// No description provided for @sessionOpenMath.
  ///
  /// In en, this message translates to:
  /// **'Try the problem on the card. For addition and subtraction, use the number line to count the steps. I’ll check your answer here.'**
  String get sessionOpenMath;

  /// No description provided for @sessionOpenEnglish.
  ///
  /// In en, this message translates to:
  /// **'Build an English sentence from the chips. Keep the subject, verb and object together, with time at the beginning or end. Tap Check and I’ll explain how it reads.'**
  String get sessionOpenEnglish;

  /// No description provided for @sessionOpenLogic.
  ///
  /// In en, this message translates to:
  /// **'Find the rule linking the numbers on the card. Pick what comes next and I’ll explain what fits.'**
  String get sessionOpenLogic;

  /// No description provided for @sessionOpenGeography.
  ///
  /// In en, this message translates to:
  /// **'The route on this map measures 4 cm. Change the scale and see how the real distance changes.'**
  String get sessionOpenGeography;

  /// No description provided for @sessionOpenPhysics.
  ///
  /// In en, this message translates to:
  /// **'This race is 100 metres. Set a speed and start, or step forward one second at a time. We can compare the distance and time as you go.'**
  String get sessionOpenPhysics;

  /// No description provided for @sessionOpenQuiz.
  ///
  /// In en, this message translates to:
  /// **'Choose an answer on the card. I’ll explain the reasoning, and you can ask for a hint whenever you need one.'**
  String get sessionOpenQuiz;

  /// No description provided for @sessionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undid {moves}. The board now shows the earlier position.'**
  String sessionUndo(String moves);

  /// No description provided for @visualMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion track'**
  String get visualMotion;

  /// No description provided for @visualForce.
  ///
  /// In en, this message translates to:
  /// **'Forces'**
  String get visualForce;

  /// No description provided for @visualHeat.
  ///
  /// In en, this message translates to:
  /// **'Heat flow'**
  String get visualHeat;

  /// No description provided for @visualMapScale.
  ///
  /// In en, this message translates to:
  /// **'Map scale'**
  String get visualMapScale;

  /// No description provided for @visualLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get visualLatitude;

  /// No description provided for @visualSentence.
  ///
  /// In en, this message translates to:
  /// **'Sentence builder'**
  String get visualSentence;

  /// No description provided for @practiceMathInstruction.
  ///
  /// In en, this message translates to:
  /// **'Calculate the result and check your answer.'**
  String get practiceMathInstruction;

  /// No description provided for @practicePatternInstruction.
  ///
  /// In en, this message translates to:
  /// **'Find the rule, then choose the next number.'**
  String get practicePatternInstruction;

  /// No description provided for @visualPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern puzzle'**
  String get visualPattern;

  /// No description provided for @visualNumberLine.
  ///
  /// In en, this message translates to:
  /// **'Number line'**
  String get visualNumberLine;

  /// No description provided for @openCoachVisual.
  ///
  /// In en, this message translates to:
  /// **'Show {name}'**
  String openCoachVisual(String name);

  /// No description provided for @coachHighlightLeftForce.
  ///
  /// In en, this message translates to:
  /// **'Left force arrow'**
  String get coachHighlightLeftForce;

  /// No description provided for @coachHighlightRightForce.
  ///
  /// In en, this message translates to:
  /// **'Right force arrow'**
  String get coachHighlightRightForce;

  /// No description provided for @coachHighlightNetForce.
  ///
  /// In en, this message translates to:
  /// **'Net force'**
  String get coachHighlightNetForce;

  /// No description provided for @coachHighlightLeftHeatBlock.
  ///
  /// In en, this message translates to:
  /// **'Left temperature block'**
  String get coachHighlightLeftHeatBlock;

  /// No description provided for @coachHighlightRightHeatBlock.
  ///
  /// In en, this message translates to:
  /// **'Right temperature block'**
  String get coachHighlightRightHeatBlock;

  /// No description provided for @coachHighlightHeatTransfer.
  ///
  /// In en, this message translates to:
  /// **'Heat transfer arrow'**
  String get coachHighlightHeatTransfer;

  /// No description provided for @coachHighlightEquator.
  ///
  /// In en, this message translates to:
  /// **'Equator line'**
  String get coachHighlightEquator;

  /// No description provided for @coachHighlightLatitudeMarker.
  ///
  /// In en, this message translates to:
  /// **'Latitude point'**
  String get coachHighlightLatitudeMarker;

  /// No description provided for @coachHighlighted.
  ///
  /// In en, this message translates to:
  /// **'Highlighted: {name}'**
  String coachHighlighted(String name);

  /// No description provided for @chessLiveAfter.
  ///
  /// In en, this message translates to:
  /// **'After {lastMove}, {side} is to move.'**
  String chessLiveAfter(String lastMove, String side);

  /// No description provided for @chessLiveCheck.
  ///
  /// In en, this message translates to:
  /// **'{move} gets the king out of check.'**
  String chessLiveCheck(String move);

  /// No description provided for @chessLiveMate.
  ///
  /// In en, this message translates to:
  /// **'{move} gives checkmate.'**
  String chessLiveMate(String move);

  /// No description provided for @chessLiveCapture.
  ///
  /// In en, this message translates to:
  /// **'Consider {move} to capture on {square}.'**
  String chessLiveCapture(String move, String square);

  /// No description provided for @chessLiveCastle.
  ///
  /// In en, this message translates to:
  /// **'Consider {move} to castle and bring the rook into play.'**
  String chessLiveCastle(String move);

  /// No description provided for @chessLiveGivesCheck.
  ///
  /// In en, this message translates to:
  /// **'Consider {move}, which gives check.'**
  String chessLiveGivesCheck(String move);

  /// No description provided for @chessLiveCenter.
  ///
  /// In en, this message translates to:
  /// **'Consider {move} to occupy the center on {square}.'**
  String chessLiveCenter(String move, String square);

  /// No description provided for @chessLiveTry.
  ///
  /// In en, this message translates to:
  /// **'Consider {move}, from {fromSquare} to {toSquare}. Check what your opponent can do next.'**
  String chessLiveTry(String move, String fromSquare, String toSquare);

  /// No description provided for @chessLiveExchange.
  ///
  /// In en, this message translates to:
  /// **'You played {playerMove}. Your opponent replied with {opponentMove}.'**
  String chessLiveExchange(String playerMove, String opponentMove);

  /// No description provided for @chessLivePromote.
  ///
  /// In en, this message translates to:
  /// **'{move} promotes the pawn on {square}.'**
  String chessLivePromote(String move, String square);

  /// No description provided for @chessLiveDevelop.
  ///
  /// In en, this message translates to:
  /// **'Consider {move} to develop the piece off the back rank onto {square}.'**
  String chessLiveDevelop(String move, String square);

  /// No description provided for @tutorNewExercise.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get tutorNewExercise;

  /// No description provided for @tutorNewExerciseReady.
  ///
  /// In en, this message translates to:
  /// **'Your new exercise is ready in Practice.'**
  String get tutorNewExerciseReady;

  /// No description provided for @tutorResumeMatch.
  ///
  /// In en, this message translates to:
  /// **'Resume original match'**
  String get tutorResumeMatch;

  /// No description provided for @labSentenceOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Keep the subject, verb and object together. Put the time phrase first or last. Tap a chosen tile to remove it.'**
  String get labSentenceOrderHint;

  /// No description provided for @labSentenceVerified.
  ///
  /// In en, this message translates to:
  /// **'Correct. You built “{sentence}” with every word in order.'**
  String labSentenceVerified(String sentence);

  /// No description provided for @englishReasonGoBase.
  ///
  /// In en, this message translates to:
  /// **'“Go” lacks the third-person singular ending needed with “she”.'**
  String get englishReasonGoBase;

  /// No description provided for @englishReasonGoing.
  ///
  /// In en, this message translates to:
  /// **'“Going” requires a form of “be” for the continuous tense; the everyday routine uses the present simple.'**
  String get englishReasonGoing;

  /// No description provided for @englishReasonWarm.
  ///
  /// In en, this message translates to:
  /// **'“Warm” describes a fairly high temperature, rather than the opposite of hot.'**
  String get englishReasonWarm;

  /// No description provided for @englishReasonBright.
  ///
  /// In en, this message translates to:
  /// **'“Bright” describes light, not temperature.'**
  String get englishReasonBright;

  /// No description provided for @englishReasonArticleA.
  ///
  /// In en, this message translates to:
  /// **'“A” precedes a consonant sound; “elephant” starts with a vowel sound.'**
  String get englishReasonArticleA;

  /// No description provided for @englishReasonArticleThe.
  ///
  /// In en, this message translates to:
  /// **'“The” identifies a particular elephant; the exercise asks for the indefinite article.'**
  String get englishReasonArticleThe;

  /// No description provided for @englishReasonArticleSome.
  ///
  /// In en, this message translates to:
  /// **'“Some” does not fit the singular countable noun “elephant” here.'**
  String get englishReasonArticleSome;

  /// No description provided for @englishReasonPastPlay.
  ///
  /// In en, this message translates to:
  /// **'“Play” is present tense, but “yesterday” locates this completed action in the past.'**
  String get englishReasonPastPlay;

  /// No description provided for @englishReasonFuturePlay.
  ///
  /// In en, this message translates to:
  /// **'“Will play” describes the future and conflicts with “yesterday”.'**
  String get englishReasonFuturePlay;

  /// No description provided for @englishReasonImperative.
  ///
  /// In en, this message translates to:
  /// **'This is a direct command; the question asks for a more polite request.'**
  String get englishReasonImperative;

  /// No description provided for @englishReasonBookshop.
  ///
  /// In en, this message translates to:
  /// **'A bookshop sells books; the question asks where books are borrowed.'**
  String get englishReasonBookshop;

  /// No description provided for @englishReasonStationery.
  ///
  /// In en, this message translates to:
  /// **'A stationery shop sells writing supplies, rather than lending books.'**
  String get englishReasonStationery;

  /// No description provided for @englishReasonMany.
  ///
  /// In en, this message translates to:
  /// **'“How many” asks for a count, not a price.'**
  String get englishReasonMany;

  /// No description provided for @englishReasonOld.
  ///
  /// In en, this message translates to:
  /// **'“How old” asks about age, not price.'**
  String get englishReasonOld;

  /// No description provided for @englishReasonAgeHave.
  ///
  /// In en, this message translates to:
  /// **'English uses a form of “be”, rather than “have”, to state age.'**
  String get englishReasonAgeHave;

  /// No description provided for @englishReasonAgeDo.
  ///
  /// In en, this message translates to:
  /// **'“Do” does not express age; English uses a form of “be”.'**
  String get englishReasonAgeDo;

  /// No description provided for @englishReasonPluralIs.
  ///
  /// In en, this message translates to:
  /// **'“Is” is singular, while the subject is plural.'**
  String get englishReasonPluralIs;

  /// No description provided for @englishReasonPluralAm.
  ///
  /// In en, this message translates to:
  /// **'“Am” goes with “I”, not this plural subject.'**
  String get englishReasonPluralAm;

  /// No description provided for @englishReasonModalCans.
  ///
  /// In en, this message translates to:
  /// **'Modal “can” does not take an -s ending with “he”.'**
  String get englishReasonModalCans;

  /// No description provided for @englishReasonModalTo.
  ///
  /// In en, this message translates to:
  /// **'After “can”, use the base verb directly without “to”.'**
  String get englishReasonModalTo;

  /// No description provided for @englishReasonContinuousEats.
  ///
  /// In en, this message translates to:
  /// **'“Eats” is simple present and also does not agree with “we”; “now” calls for the continuous here.'**
  String get englishReasonContinuousEats;

  /// No description provided for @englishReasonContinuousIs.
  ///
  /// In en, this message translates to:
  /// **'“Is” does not agree with “we”; use “are” with the -ing form.'**
  String get englishReasonContinuousIs;

  /// No description provided for @englishReasonComparativeHeavy.
  ///
  /// In en, this message translates to:
  /// **'“Than” compares two things, so use a comparative form rather than “heavy”.'**
  String get englishReasonComparativeHeavy;

  /// No description provided for @englishReasonComparativeHeaviest.
  ///
  /// In en, this message translates to:
  /// **'“Heaviest” is superlative; “than” compares two things using a comparative.'**
  String get englishReasonComparativeHeaviest;

  /// No description provided for @englishReasonSoon.
  ///
  /// In en, this message translates to:
  /// **'“Soon” means in a short time, not the opposite of early.'**
  String get englishReasonSoon;

  /// No description provided for @englishReasonQuick.
  ///
  /// In en, this message translates to:
  /// **'“Quick” describes speed rather than the opposite of early.'**
  String get englishReasonQuick;

  /// No description provided for @englishReasonPupil.
  ///
  /// In en, this message translates to:
  /// **'A pupil learns from a teacher; the question asks for the person who teaches.'**
  String get englishReasonPupil;

  /// No description provided for @englishReasonDriver.
  ///
  /// In en, this message translates to:
  /// **'A driver operates a vehicle; the question asks for the person who teaches.'**
  String get englishReasonDriver;

  /// No description provided for @englishReasonBakery.
  ///
  /// In en, this message translates to:
  /// **'A bakery sells baked goods, not loans of books.'**
  String get englishReasonBakery;

  /// No description provided for @englishReasonStation.
  ///
  /// In en, this message translates to:
  /// **'A station is a transport location, not a place that lends books.'**
  String get englishReasonStation;

  /// No description provided for @englishReasonOpen.
  ///
  /// In en, this message translates to:
  /// **'“Open” describes access, not the opposite of empty.'**
  String get englishReasonOpen;

  /// No description provided for @englishReasonSmall.
  ///
  /// In en, this message translates to:
  /// **'“Small” describes size, not the opposite of empty.'**
  String get englishReasonSmall;

  /// No description provided for @englishReasonDinner.
  ///
  /// In en, this message translates to:
  /// **'“Dinner” generally names a later main meal rather than the morning meal.'**
  String get englishReasonDinner;

  /// No description provided for @englishReasonSupper.
  ///
  /// In en, this message translates to:
  /// **'“Supper” generally names an evening meal rather than the morning meal.'**
  String get englishReasonSupper;

  /// No description provided for @englishReasonLoud.
  ///
  /// In en, this message translates to:
  /// **'“Loud” is close in meaning to “noisy”, not its opposite.'**
  String get englishReasonLoud;

  /// No description provided for @englishReasonBusy.
  ///
  /// In en, this message translates to:
  /// **'“Busy” describes activity rather than the opposite of noisy.'**
  String get englishReasonBusy;

  /// No description provided for @englishReasonKitten.
  ///
  /// In en, this message translates to:
  /// **'A kitten is a young cat, not a young dog.'**
  String get englishReasonKitten;

  /// No description provided for @englishReasonCalf.
  ///
  /// In en, this message translates to:
  /// **'A calf is a young cow or other large mammal, not a young dog.'**
  String get englishReasonCalf;

  /// No description provided for @lessonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get lessonTryAgain;

  /// No description provided for @englishWrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'You chose “{selected}”. {reason} Choose “{answer}” instead.'**
  String englishWrongAnswer(String selected, String reason, String answer);

  /// No description provided for @labSentenceMisplaced.
  ///
  /// In en, this message translates to:
  /// **'“{actual}” is in position {index}. {reason} Put “{expected}” there, then arrange the remaining chunks.'**
  String labSentenceMisplaced(
    String actual,
    int index,
    String reason,
    String expected,
  );

  /// No description provided for @labSentenceSubjectReason.
  ///
  /// In en, this message translates to:
  /// **'The subject tells us who does the action. Put it before the verb.'**
  String get labSentenceSubjectReason;

  /// No description provided for @labSentenceVerbReason.
  ///
  /// In en, this message translates to:
  /// **'The verb follows the subject and describes its action.'**
  String get labSentenceVerbReason;

  /// No description provided for @labSentenceObjectReason.
  ///
  /// In en, this message translates to:
  /// **'The phrase after the verb completes the action in this sentence.'**
  String get labSentenceObjectReason;

  /// No description provided for @labSentenceTimeReason.
  ///
  /// In en, this message translates to:
  /// **'The time phrase can go at the beginning or the end. Keep the verb and its object together.'**
  String get labSentenceTimeReason;

  /// No description provided for @labSentenceTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Look at chunk {index}, “{chunk}”. Check its place relative to the subject and the verb.'**
  String labSentenceTryAgain(int index, String chunk);

  /// No description provided for @labSequenceVerified.
  ///
  /// In en, this message translates to:
  /// **'Correct. Add {step} each time: {last} + {step} = {answer}.'**
  String labSequenceVerified(int last, int step, int answer);

  /// No description provided for @labSequenceTryAgain.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. Compare {first} and {second} to find the step, then use it on the last number.'**
  String labSequenceTryAgain(int choice, int first, int second);

  /// No description provided for @damasAfterMove.
  ///
  /// In en, this message translates to:
  /// **'After {last}, consider {next}. {detail}'**
  String damasAfterMove(String last, String next, String detail);

  /// No description provided for @mathMarkerMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved the marker to {position}.'**
  String mathMarkerMoved(int position);

  /// No description provided for @mathMarkerPosition.
  ///
  /// In en, this message translates to:
  /// **'You are at {position}. Compare it with your starting point, {start}.'**
  String mathMarkerPosition(int position, int start);

  /// No description provided for @tutorChessTactics.
  ///
  /// In en, this message translates to:
  /// **'Look for a check or capture. Then ask what your opponent could play in reply.'**
  String get tutorChessTactics;

  /// No description provided for @tutorChessOpening.
  ///
  /// In en, this message translates to:
  /// **'Pick a move that develops a piece or contests the centre in this position.'**
  String get tutorChessOpening;

  /// No description provided for @tutorDamasCapture.
  ///
  /// In en, this message translates to:
  /// **'A capture is mandatory here. Find a complete legal capture path.'**
  String get tutorDamasCapture;

  /// No description provided for @tutorDamasOpening.
  ///
  /// In en, this message translates to:
  /// **'Look at the pieces you can move. Pick a square that keeps your pieces working together.'**
  String get tutorDamasOpening;

  /// No description provided for @mathMarkerLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get mathMarkerLeft;

  /// No description provided for @mathMarkerRight.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get mathMarkerRight;

  /// No description provided for @mathMarkerGoal.
  ///
  /// In en, this message translates to:
  /// **'You reached {position} after {steps} steps. That landing point is your answer.'**
  String mathMarkerGoal(int position, int steps);

  /// No description provided for @mathMarkerRemaining.
  ///
  /// In en, this message translates to:
  /// **'You are at {position}. Move {steps} more steps to the {direction}.'**
  String mathMarkerRemaining(int position, int steps, String direction);

  /// No description provided for @mathMarkerOvershot.
  ///
  /// In en, this message translates to:
  /// **'You went past the target at {position}. Move {steps} steps back to the {direction}.'**
  String mathMarkerOvershot(int position, int steps, String direction);

  /// No description provided for @labForcesBalancedNext.
  ///
  /// In en, this message translates to:
  /// **'Try increasing one force by 1 N. Predict the direction before you move the slider.'**
  String get labForcesBalancedNext;

  /// No description provided for @labHeatBalancedNext.
  ///
  /// In en, this message translates to:
  /// **'The blocks are at the same temperature. Warm one block to restart the transfer.'**
  String get labHeatBalancedNext;

  /// No description provided for @labEquatorNext.
  ///
  /// In en, this message translates to:
  /// **'Move the marker to either side of the equator and compare the latitude labels.'**
  String get labEquatorNext;

  /// No description provided for @labForcesNext.
  ///
  /// In en, this message translates to:
  /// **'Increase the weaker force by {gap} N to see whether the arrows balance.'**
  String labForcesNext(int gap);

  /// No description provided for @labHeatNext.
  ///
  /// In en, this message translates to:
  /// **'The blocks differ by {gap} °C. Transfer one step and check whether that gap shrinks.'**
  String labHeatNext(int gap);

  /// No description provided for @labMapNext.
  ///
  /// In en, this message translates to:
  /// **'Each centimetre currently represents {scale} km. Increase the scale and predict what happens to the same route.'**
  String labMapNext(String scale);

  /// No description provided for @labLatitudeNext.
  ///
  /// In en, this message translates to:
  /// **'The marker is {degrees}° from the equator. Move it toward 0° and watch the hemisphere label.'**
  String labLatitudeNext(int degrees);

  /// No description provided for @labMotionNext.
  ///
  /// In en, this message translates to:
  /// **'At {speed} m/s, predict how much farther the cart will travel in one more second.'**
  String labMotionNext(String speed);

  /// No description provided for @mathRetryHigher.
  ///
  /// In en, this message translates to:
  /// **'{answer} is too low. Try {expression} again with a larger result.'**
  String mathRetryHigher(int answer, String expression);

  /// No description provided for @mathRetryLower.
  ///
  /// In en, this message translates to:
  /// **'{answer} is too high. Try {expression} again with a smaller result.'**
  String mathRetryLower(int answer, String expression);

  /// No description provided for @exerciseModelNeeded.
  ///
  /// In en, this message translates to:
  /// **'A new exercise needs the on-device tutor. Check the model status, then select New exercise again.'**
  String get exerciseModelNeeded;

  /// No description provided for @exerciseGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'The tutor couldn’t create a fresh, usable exercise. Select New exercise to try again, or ask for a specific topic in chat.'**
  String get exerciseGenerationFailed;

  /// No description provided for @exerciseTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The local tutor ran out of time. Your exercise is saved on screen. Select New exercise to try again.'**
  String get exerciseTimedOut;

  /// No description provided for @exerciseGenerating.
  ///
  /// In en, this message translates to:
  /// **'Creating your exercise…'**
  String get exerciseGenerating;

  /// No description provided for @boardPracticeCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture an opposing piece.'**
  String get boardPracticeCapture;

  /// No description provided for @boardPracticeCheck.
  ///
  /// In en, this message translates to:
  /// **'Give check to the opposing king.'**
  String get boardPracticeCheck;

  /// No description provided for @boardPracticeDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Develop a knight or bishop from its starting rank.'**
  String get boardPracticeDevelopment;

  /// No description provided for @boardPracticeEvasion.
  ///
  /// In en, this message translates to:
  /// **'Get your king out of check.'**
  String get boardPracticeEvasion;

  /// No description provided for @boardPracticeQuiet.
  ///
  /// In en, this message translates to:
  /// **'Play a move without capturing.'**
  String get boardPracticeQuiet;

  /// No description provided for @boardPracticeCentral.
  ///
  /// In en, this message translates to:
  /// **'Play a non-capturing move to the central area (files c–f, ranks 3–6).'**
  String get boardPracticeCentral;

  /// No description provided for @boardPracticePromotion.
  ///
  /// In en, this message translates to:
  /// **'Promote a piece.'**
  String get boardPracticePromotion;

  /// No description provided for @boardPracticeMet.
  ///
  /// In en, this message translates to:
  /// **'{move} meets the goal.'**
  String boardPracticeMet(String move);

  /// No description provided for @boardPracticeMissed.
  ///
  /// In en, this message translates to:
  /// **'{move} is legal, but does not meet the goal. For example, {target} does.'**
  String boardPracticeMissed(String move, String target);

  /// No description provided for @exerciseBoardGoal.
  ///
  /// In en, this message translates to:
  /// **'For this exercise, play {target}.'**
  String exerciseBoardGoal(String target);

  /// No description provided for @exerciseTargetMatched.
  ///
  /// In en, this message translates to:
  /// **'You played {move} and met the exercise goal.'**
  String exerciseTargetMatched(String move);

  /// No description provided for @exerciseTargetMissed.
  ///
  /// In en, this message translates to:
  /// **'You played {move}. The exercise asked for {target}.'**
  String exerciseTargetMissed(String move, String target);

  /// Feedback when a learner omits an article from a sentence tile.
  ///
  /// In en, this message translates to:
  /// **'Add the missing article: {phrase}.'**
  String labSentenceMissingArticle(String phrase);

  /// No description provided for @labSentenceQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Place the auxiliary before the subject and verb. The time phrase can go first or last.'**
  String get labSentenceQuestionHint;

  /// No description provided for @labSentenceQuestionAuxiliaryHint.
  ///
  /// In en, this message translates to:
  /// **'Place the auxiliary before the subject. A time phrase may come first.'**
  String get labSentenceQuestionAuxiliaryHint;

  /// No description provided for @labSentenceQuestionSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Put the subject after the auxiliary verb.'**
  String get labSentenceQuestionSubjectHint;

  /// No description provided for @labSentenceQuestionVerbObjectHint.
  ///
  /// In en, this message translates to:
  /// **'Put the verb and its object after the subject.'**
  String get labSentenceQuestionVerbObjectHint;

  /// No description provided for @labSentenceQuestionTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Place the time phrase at the beginning or end of the question.'**
  String get labSentenceQuestionTimeHint;

  /// No description provided for @labSequenceGenericCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct: the next number is {answer}.'**
  String labSequenceGenericCorrect(int answer);

  /// No description provided for @labSequenceGenericRetry.
  ///
  /// In en, this message translates to:
  /// **'{choice} does not follow the pattern. Try again.'**
  String labSequenceGenericRetry(int choice);

  /// No description provided for @grammarQuizStructurePrompt.
  ///
  /// In en, this message translates to:
  /// **'Which sentence uses the correct verb phrase?'**
  String get grammarQuizStructurePrompt;

  /// No description provided for @grammarTargetPast.
  ///
  /// In en, this message translates to:
  /// **'affirmative simple past'**
  String get grammarTargetPast;

  /// No description provided for @grammarTargetPresent.
  ///
  /// In en, this message translates to:
  /// **'affirmative simple present'**
  String get grammarTargetPresent;

  /// No description provided for @grammarTimeYesterday.
  ///
  /// In en, this message translates to:
  /// **'The day before today'**
  String get grammarTimeYesterday;

  /// No description provided for @grammarTimeLastWeek.
  ///
  /// In en, this message translates to:
  /// **'The previous week'**
  String get grammarTimeLastWeek;

  /// No description provided for @grammarTimeToday.
  ///
  /// In en, this message translates to:
  /// **'On this day'**
  String get grammarTimeToday;

  /// No description provided for @grammarTimeNow.
  ///
  /// In en, this message translates to:
  /// **'At this moment'**
  String get grammarTimeNow;

  /// No description provided for @grammarTimeEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Each day'**
  String get grammarTimeEveryDay;

  /// No description provided for @grammarTimeEveryMorning.
  ///
  /// In en, this message translates to:
  /// **'Each morning'**
  String get grammarTimeEveryMorning;

  /// No description provided for @grammarTimeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'The day after today'**
  String get grammarTimeTomorrow;

  /// No description provided for @grammarTimeNextWeek.
  ///
  /// In en, this message translates to:
  /// **'The following week'**
  String get grammarTimeNextWeek;

  /// No description provided for @grammarQuizMeaningPrompt.
  ///
  /// In en, this message translates to:
  /// **'Read the sentence. When does it describe the action? {sentence}'**
  String grammarQuizMeaningPrompt(String sentence);

  /// No description provided for @grammarQuizMeaningCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct. The time phrase means {meaning}.'**
  String grammarQuizMeaningCorrect(String meaning);

  /// No description provided for @grammarQuizMeaningWrong.
  ///
  /// In en, this message translates to:
  /// **'That means {choice}. Here the time phrase means {meaning}.'**
  String grammarQuizMeaningWrong(String choice, String meaning);

  /// No description provided for @grammarAskHint.
  ///
  /// In en, this message translates to:
  /// **'Give me a hint'**
  String get grammarAskHint;

  /// No description provided for @grammarQuizMeaningHint.
  ///
  /// In en, this message translates to:
  /// **'Look at the time phrase: {time}.'**
  String grammarQuizMeaningHint(String time);

  /// No description provided for @grammarQuizGapHint.
  ///
  /// In en, this message translates to:
  /// **'Check the subject “{subject}” and the requested form.'**
  String grammarQuizGapHint(String subject);

  /// No description provided for @grammarQuizTransformHint.
  ///
  /// In en, this message translates to:
  /// **'Keep the action and subject; change the verb to the requested form.'**
  String get grammarQuizTransformHint;

  /// No description provided for @grammarTargetPastNegative.
  ///
  /// In en, this message translates to:
  /// **'past negative'**
  String get grammarTargetPastNegative;

  /// No description provided for @grammarTargetPresentNegative.
  ///
  /// In en, this message translates to:
  /// **'present negative'**
  String get grammarTargetPresentNegative;

  /// No description provided for @grammarTargetPastProgressive.
  ///
  /// In en, this message translates to:
  /// **'past progressive'**
  String get grammarTargetPastProgressive;

  /// No description provided for @grammarTargetPresentProgressive.
  ///
  /// In en, this message translates to:
  /// **'present progressive'**
  String get grammarTargetPresentProgressive;

  /// No description provided for @grammarTargetModal.
  ///
  /// In en, this message translates to:
  /// **'a sentence with can'**
  String get grammarTargetModal;

  /// No description provided for @grammarTargetFuture.
  ///
  /// In en, this message translates to:
  /// **'future with will'**
  String get grammarTargetFuture;

  /// No description provided for @grammarQuizGapPrompt.
  ///
  /// In en, this message translates to:
  /// **'Complete the sentence using {target}: {sentence}'**
  String grammarQuizGapPrompt(String target, String sentence);

  /// No description provided for @grammarQuizTransformPrompt.
  ///
  /// In en, this message translates to:
  /// **'Rewrite “{sentence}” using {target} and the time phrase “{time}”.'**
  String grammarQuizTransformPrompt(
    String sentence,
    String target,
    String time,
  );

  /// No description provided for @grammarQuizChoiceCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct: use “{verb}” for the requested form.'**
  String grammarQuizChoiceCorrect(String verb);

  /// No description provided for @grammarQuizChoiceWrong.
  ///
  /// In en, this message translates to:
  /// **'“{choice}” does not use the requested form. Use “{verb}”.'**
  String grammarQuizChoiceWrong(String choice, String verb);

  /// Explains the correct verb phrase in a grammar quiz.
  ///
  /// In en, this message translates to:
  /// **'The correct verb phrase is “{verb}”.'**
  String grammarQuizStructureCorrect(String verb);

  /// No description provided for @grammarQuizPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which sentence uses the correct present-tense verb for its subject?'**
  String get grammarQuizPrompt;

  /// No description provided for @grammarQuizPastPrompt.
  ///
  /// In en, this message translates to:
  /// **'Which sentence uses the correct past-tense verb for its subject?'**
  String get grammarQuizPastPrompt;

  /// No description provided for @grammarQuizTimePrompt.
  ///
  /// In en, this message translates to:
  /// **'Which sentence is grammatical and places the time phrase correctly?'**
  String get grammarQuizTimePrompt;

  /// No description provided for @grammarQuizCorrect.
  ///
  /// In en, this message translates to:
  /// **'The verb agrees with the subject.'**
  String get grammarQuizCorrect;

  /// No description provided for @grammarQuizWrong.
  ///
  /// In en, this message translates to:
  /// **'Use “{verb}” with “{subject}” for this sentence.'**
  String grammarQuizWrong(String verb, String subject);

  /// No description provided for @grammarQuizMissingVerb.
  ///
  /// In en, this message translates to:
  /// **'This sentence needs a finite verb.'**
  String get grammarQuizMissingVerb;

  /// No description provided for @grammarQuizTimeCorrect.
  ///
  /// In en, this message translates to:
  /// **'This position for the time phrase is correct.'**
  String get grammarQuizTimeCorrect;

  /// No description provided for @articleQuizIndefinitePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the indefinite article to complete the sentence. {sentence}'**
  String articleQuizIndefinitePrompt(String sentence);

  /// No description provided for @articleQuizDefinitePrompt.
  ///
  /// In en, this message translates to:
  /// **'Complete the second sentence about the same item. {sentence}'**
  String articleQuizDefinitePrompt(String sentence);

  /// No description provided for @articleQuizZeroPrompt.
  ///
  /// In en, this message translates to:
  /// **'Complete the general statement. {sentence}'**
  String articleQuizZeroPrompt(String sentence);

  /// No description provided for @articleVowelReason.
  ///
  /// In en, this message translates to:
  /// **'Use “an” before the vowel sound in “{noun}”.'**
  String articleVowelReason(String noun);

  /// No description provided for @articleConsonantReason.
  ///
  /// In en, this message translates to:
  /// **'Use “a” before the consonant sound in “{noun}”.'**
  String articleConsonantReason(String noun);

  /// No description provided for @articleDefiniteReason.
  ///
  /// In en, this message translates to:
  /// **'Use “the” because “{noun}” refers to the same one mentioned earlier.'**
  String articleDefiniteReason(String noun);

  /// No description provided for @articleZeroReason.
  ///
  /// In en, this message translates to:
  /// **'Use no article when “{noun}” refers to the substance in general.'**
  String articleZeroReason(String noun);

  /// No description provided for @articleNoArticle.
  ///
  /// In en, this message translates to:
  /// **'No article'**
  String get articleNoArticle;

  /// No description provided for @subjectQuizNumericFeedback.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. The correct answer is {answer}: {reason}'**
  String subjectQuizNumericFeedback(
    String choice,
    String answer,
    String reason,
  );

  /// No description provided for @subjectQuizSpeedReason.
  ///
  /// In en, this message translates to:
  /// **'average speed is distance divided by time ({distance} ÷ {b} = {answer}).'**
  String subjectQuizSpeedReason(String distance, String b, String answer);

  /// No description provided for @subjectQuizDistanceReason.
  ///
  /// In en, this message translates to:
  /// **'distance is speed multiplied by time ({a} × {b} = {answer}).'**
  String subjectQuizDistanceReason(String a, String b, String answer);

  /// No description provided for @subjectQuizForceReason.
  ///
  /// In en, this message translates to:
  /// **'opposite forces subtract ({sum} − {b} = {answer}).'**
  String subjectQuizForceReason(String sum, String b, String answer);

  /// No description provided for @subjectQuizScaleReason.
  ///
  /// In en, this message translates to:
  /// **'1 cm represents {b} km at this scale, so {a} cm represents {answer} km.'**
  String subjectQuizScaleReason(String a, String b, String answer);

  /// No description provided for @subjectQuizPatternReason.
  ///
  /// In en, this message translates to:
  /// **'add {b} to {third}, giving {answer}.'**
  String subjectQuizPatternReason(String b, String third, String answer);

  /// No description provided for @subjectQuiz_physics_speed0.
  ///
  /// In en, this message translates to:
  /// **'A cyclist covers @distance@ km in @b@ hours. What is the average speed?'**
  String get subjectQuiz_physics_speed0;

  /// No description provided for @subjectQuiz_physics_speed1.
  ///
  /// In en, this message translates to:
  /// **'A train travels @distance@ km in @b@ hours. Find its average speed.'**
  String get subjectQuiz_physics_speed1;

  /// No description provided for @subjectQuiz_physics_speed2.
  ///
  /// In en, this message translates to:
  /// **'A boat covers @distance@ km over @b@ hours. How many kilometres per hour on average?'**
  String get subjectQuiz_physics_speed2;

  /// No description provided for @subjectQuiz_physics_distance0.
  ///
  /// In en, this message translates to:
  /// **'A runner maintains @a@ m/s for @b@ s. How far do they travel?'**
  String get subjectQuiz_physics_distance0;

  /// No description provided for @subjectQuiz_physics_distance1.
  ///
  /// In en, this message translates to:
  /// **'A cart moves at @a@ m/s for @b@ s. Find the distance travelled.'**
  String get subjectQuiz_physics_distance1;

  /// No description provided for @subjectQuiz_physics_distance2.
  ///
  /// In en, this message translates to:
  /// **'A swimmer moves at @a@ m/s for @b@ s. What distance is covered?'**
  String get subjectQuiz_physics_distance2;

  /// No description provided for @subjectQuiz_physics_force0.
  ///
  /// In en, this message translates to:
  /// **'A cart is pushed right with @sum@ N and left with @b@ N. What is the net force to the right?'**
  String get subjectQuiz_physics_force0;

  /// No description provided for @subjectQuiz_physics_force1.
  ///
  /// In en, this message translates to:
  /// **'A box experiences @sum@ N east and @b@ N west. What is the net force east?'**
  String get subjectQuiz_physics_force1;

  /// No description provided for @subjectQuiz_physics_force2.
  ///
  /// In en, this message translates to:
  /// **'Two horizontal forces push a sled right: @sum@ N and @b@ N. What is their combined force right?'**
  String get subjectQuiz_physics_force2;

  /// No description provided for @subjectQuiz_geography_scale0.
  ///
  /// In en, this message translates to:
  /// **'A map scale is 1:@scale@. Two villages are @a@ cm apart on the map. What is the real distance in km?'**
  String get subjectQuiz_geography_scale0;

  /// No description provided for @subjectQuiz_geography_scale1.
  ///
  /// In en, this message translates to:
  /// **'On a 1:@scale@ map, a trail measures @a@ cm. What distance does it represent in km?'**
  String get subjectQuiz_geography_scale1;

  /// No description provided for @subjectQuiz_geography_scale2.
  ///
  /// In en, this message translates to:
  /// **'A map at 1:@scale@ shows two landmarks @a@ cm apart. Find their real distance in km.'**
  String get subjectQuiz_geography_scale2;

  /// No description provided for @subjectQuiz_logic_pattern0.
  ///
  /// In en, this message translates to:
  /// **'Each term increases by @b@. What follows @a@, @sum@, @third@?'**
  String get subjectQuiz_logic_pattern0;

  /// No description provided for @subjectQuiz_logic_pattern1.
  ///
  /// In en, this message translates to:
  /// **'Continue this pattern, adding @b@ each time: @a@, @sum@, @third@, …'**
  String get subjectQuiz_logic_pattern1;

  /// No description provided for @subjectQuiz_logic_pattern2.
  ///
  /// In en, this message translates to:
  /// **'A sequence starts @a@, @sum@, @third@. If the same increase continues, what comes next?'**
  String get subjectQuiz_logic_pattern2;

  /// No description provided for @subjectQuiz_geography_direction0.
  ///
  /// In en, this message translates to:
  /// **'A town is east of the lake. Where is the lake relative to the town? | West | East | North | The reverse of east is west. | East describes the town from the lake; reverse it to west. | North is perpendicular to east, not its reverse.'**
  String get subjectQuiz_geography_direction0;

  /// No description provided for @subjectQuiz_geography_direction1.
  ///
  /// In en, this message translates to:
  /// **'A station is north of the park. Where is the park relative to the station? | South | North | East | The reverse of north is south. | North describes the station from the park; reverse it to south. | East is perpendicular to north, not its reverse.'**
  String get subjectQuiz_geography_direction1;

  /// No description provided for @subjectQuiz_geography_direction2.
  ///
  /// In en, this message translates to:
  /// **'A beach is west of the hotel. Where is the hotel relative to the beach? | East | West | South | The reverse of west is east. | West describes the beach from the hotel; reverse it to east. | South is perpendicular to west, not its reverse.'**
  String get subjectQuiz_geography_direction2;

  /// No description provided for @subjectQuiz_geography_hemisphere0.
  ///
  /// In en, this message translates to:
  /// **'A location is at @a@° S latitude. Which hemisphere contains it? | Southern | Northern | On the equator | S means south of the equator. | S means south, not north. | The equator is 0° latitude, not @a@° S.'**
  String get subjectQuiz_geography_hemisphere0;

  /// No description provided for @subjectQuiz_geography_hemisphere1.
  ///
  /// In en, this message translates to:
  /// **'A location is at @b@° N latitude. Which hemisphere contains it? | Northern | Southern | On the equator | N means north of the equator. | N means north, not south. | The equator is 0° latitude, not @b@° N.'**
  String get subjectQuiz_geography_hemisphere1;

  /// No description provided for @subjectQuiz_geography_hemisphere2.
  ///
  /// In en, this message translates to:
  /// **'A place lies at @sum@° S latitude. Where is it? | South of the equator | North of the equator | On the equator | S means south of the equator. | S denotes south, not north. | The equator is 0° latitude, not @sum@° S.'**
  String get subjectQuiz_geography_hemisphere2;

  /// No description provided for @subjectQuiz_logic_conditional0.
  ///
  /// In en, this message translates to:
  /// **'If the score is at least @a@, a student passes. A student scores @sum@. What must follow? | The student passes. | The student fails. | The score is below @a@. | @sum@ is at least @a@, so the stated condition guarantees a pass. | A score of @sum@ meets the stated pass condition. | @sum@ is greater than @a@.'**
  String get subjectQuiz_logic_conditional0;

  /// No description provided for @subjectQuiz_logic_conditional1.
  ///
  /// In en, this message translates to:
  /// **'If a tank has at least @a@ litres, a light turns on. It contains @sum@ litres. What must follow? | The light is on. | The light is off. | The tank has less than @a@ litres. | @sum@ litres meets the stated condition, so the light is on. | @sum@ litres meets the condition for the light to turn on. | @sum@ is greater than @a@.'**
  String get subjectQuiz_logic_conditional1;

  /// No description provided for @subjectQuiz_logic_conditional2.
  ///
  /// In en, this message translates to:
  /// **'If at least @a@ tickets sell, the show runs. The organisers sell @sum@ tickets. What must follow? | The show runs. | The show is cancelled. | Fewer than @a@ tickets sell. | @sum@ is at least @a@, so the stated rule guarantees the show runs. | The stated threshold is met. | @sum@ is greater than @a@.'**
  String get subjectQuiz_logic_conditional2;

  /// No description provided for @subjectQuiz_logic_converse0.
  ///
  /// In en, this message translates to:
  /// **'If a score is at least @a@, a student passes. A student passes. Must the score be at least @a@? | Not necessarily | Yes, always | The score must be below @a@ | The stated rule does not rule out a pass with a lower score. | The rule does not say a lower score cannot pass. | A score of @sum@ meets the rule and could pass.'**
  String get subjectQuiz_logic_converse0;

  /// No description provided for @subjectQuiz_logic_converse1.
  ///
  /// In en, this message translates to:
  /// **'If a tank has at least @a@ litres, its light is on. The light is on. Must it contain at least @a@ litres? | Not necessarily | Yes, always | It must contain less than @a@ litres | The light could be on for another reason at a lower level. | The rule does not exclude other reasons for the light. | A level of @sum@ litres also satisfies the stated rule.'**
  String get subjectQuiz_logic_converse1;

  /// No description provided for @subjectQuiz_logic_converse2.
  ///
  /// In en, this message translates to:
  /// **'If at least @a@ tickets sell, a show runs. The show runs. Must at least @a@ tickets have sold? | Not necessarily | Yes, always | Fewer than @a@ must have sold | The show might run even if fewer tickets sold. | The rule does not exclude running with fewer tickets. | The show can also run after @sum@ tickets sell.'**
  String get subjectQuiz_logic_converse2;

  /// No description provided for @subjectQuizDirection0.
  ///
  /// In en, this message translates to:
  /// **'A walker faces {direction} and turns {degrees}° clockwise. Which direction are they facing?'**
  String subjectQuizDirection0(String direction, String degrees);

  /// No description provided for @subjectQuizDirection1.
  ///
  /// In en, this message translates to:
  /// **'A boat initially heads {direction}. After a {degrees}° clockwise turn, which direction does it head?'**
  String subjectQuizDirection1(String direction, String degrees);

  /// No description provided for @subjectQuizDirection2.
  ///
  /// In en, this message translates to:
  /// **'A compass arrow points {direction}. Rotate it {degrees}° clockwise. Where does it point?'**
  String subjectQuizDirection2(String direction, String degrees);

  /// No description provided for @subjectQuizDirectionFeedback.
  ///
  /// In en, this message translates to:
  /// **'A {degrees}° clockwise turn from {start} ends at {answer}. {choice} is {verdict}.'**
  String subjectQuizDirectionFeedback(
    String degrees,
    String start,
    String answer,
    String choice,
    String verdict,
  );

  /// No description provided for @subjectQuizDirectionCorrect.
  ///
  /// In en, this message translates to:
  /// **'correct'**
  String get subjectQuizDirectionCorrect;

  /// No description provided for @subjectQuizDirectionWrong.
  ///
  /// In en, this message translates to:
  /// **'not the resulting direction'**
  String get subjectQuizDirectionWrong;

  /// No description provided for @subjectQuizNorth.
  ///
  /// In en, this message translates to:
  /// **'north'**
  String get subjectQuizNorth;

  /// No description provided for @subjectQuizEast.
  ///
  /// In en, this message translates to:
  /// **'east'**
  String get subjectQuizEast;

  /// No description provided for @subjectQuizSouth.
  ///
  /// In en, this message translates to:
  /// **'south'**
  String get subjectQuizSouth;

  /// No description provided for @subjectQuizWest.
  ///
  /// In en, this message translates to:
  /// **'west'**
  String get subjectQuizWest;

  /// No description provided for @subjectQuizForceSameReason.
  ///
  /// In en, this message translates to:
  /// **'forces in the same direction add ({sum} + {b} = {answer}).'**
  String subjectQuizForceSameReason(String sum, String b, String answer);

  /// No description provided for @patternDescCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct. Subtract {step} each time: {last} − {step} = {answer}.'**
  String patternDescCorrect(int step, int last, int answer);

  /// No description provided for @patternDescRetry.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. Subtract {step} each time; apply that to {last} and try again.'**
  String patternDescRetry(int choice, int step, int last);

  /// No description provided for @patternGeoCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct. Multiply by {ratio} each time: {last} × {ratio} = {answer}.'**
  String patternGeoCorrect(int ratio, int last, int answer);

  /// No description provided for @patternGeoRetry.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. Multiply by {ratio} each time; apply that to {last} and try again.'**
  String patternGeoRetry(int choice, int ratio, int last);

  /// No description provided for @patternAltCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct. The changes alternate between {first} and {second}; apply {second} to {last} to get {answer}.'**
  String patternAltCorrect(String first, String second, int last, int answer);

  /// No description provided for @patternAltRetry.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. The changes alternate between {first} and {second}; apply {second} to {last} and try again.'**
  String patternAltRetry(int choice, String first, String second, int last);

  /// No description provided for @mathRetryInverse.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. Check: {check} should equal {expected}. Try again.'**
  String mathRetryInverse(int choice, String check, int expected);

  /// No description provided for @mathRetryZeroProduct.
  ///
  /// In en, this message translates to:
  /// **'You chose {choice}. Check what happens when you multiply by zero, then try again.'**
  String mathRetryZeroProduct(int choice);

  /// No description provided for @englishPastQuestionInstruction.
  ///
  /// In en, this message translates to:
  /// **'Ask what someone did yesterday.'**
  String get englishPastQuestionInstruction;

  /// No description provided for @englishPoliteRequestInstruction.
  ///
  /// In en, this message translates to:
  /// **'Make a polite request.'**
  String get englishPoliteRequestInstruction;

  /// No description provided for @labPredictMap.
  ///
  /// In en, this message translates to:
  /// **'Predict: after changing the scale, will the real distance increase, decrease or stay the same?'**
  String get labPredictMap;

  /// No description provided for @labPredictForce.
  ///
  /// In en, this message translates to:
  /// **'Predict: after changing the forces, which way will the net force point?'**
  String get labPredictForce;

  /// No description provided for @labIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get labIncrease;

  /// No description provided for @labDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get labDecrease;

  /// No description provided for @labSame.
  ///
  /// In en, this message translates to:
  /// **'Stay the same'**
  String get labSame;

  /// No description provided for @labLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get labLeft;

  /// No description provided for @labRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get labRight;

  /// No description provided for @labBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get labBalanced;

  /// No description provided for @labPredictionCorrect.
  ///
  /// In en, this message translates to:
  /// **'Your prediction matched the result.'**
  String get labPredictionCorrect;

  /// No description provided for @labPredictionIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your prediction did not match the result.'**
  String get labPredictionIncorrect;

  /// No description provided for @labPredictionPending.
  ///
  /// In en, this message translates to:
  /// **'Now change a control to test your prediction.'**
  String get labPredictionPending;

  /// No description provided for @labWrongTransition.
  ///
  /// In en, this message translates to:
  /// **'The last transition is {actual}; the rule requires {expected}.'**
  String labWrongTransition(String actual, String expected);

  /// No description provided for @moveChangeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Play a move first, then I can explain what changed.'**
  String get moveChangeEmpty;

  /// No description provided for @moveChangeMoved.
  ///
  /// In en, this message translates to:
  /// **'Your move went from {fromSquare} to {toSquare}.'**
  String moveChangeMoved(String fromSquare, String toSquare);

  /// No description provided for @moveChangeCapture.
  ///
  /// In en, this message translates to:
  /// **'It captured a piece on {square}.'**
  String moveChangeCapture(String square);

  /// No description provided for @moveChangePromotion.
  ///
  /// In en, this message translates to:
  /// **'It promoted on {square}.'**
  String moveChangePromotion(String square);

  /// No description provided for @moveChangeCastle.
  ///
  /// In en, this message translates to:
  /// **'The rook also moved from {fromSquare} to {toSquare}.'**
  String moveChangeCastle(String fromSquare, String toSquare);

  /// No description provided for @moveChangeCheck.
  ///
  /// In en, this message translates to:
  /// **'That move gave check.'**
  String get moveChangeCheck;

  /// No description provided for @moveChangeReply.
  ///
  /// In en, this message translates to:
  /// **'The opponent then played {move}.'**
  String moveChangeReply(String move);

  /// No description provided for @practiceSolvedWithHelp.
  ///
  /// In en, this message translates to:
  /// **'You solved this one with help. Try a fresh example of the same skill.'**
  String get practiceSolvedWithHelp;

  /// No description provided for @practiceIndependentReview.
  ///
  /// In en, this message translates to:
  /// **'You solved a fresh example independently.'**
  String get practiceIndependentReview;

  /// No description provided for @practiceRevisitOpening.
  ///
  /// In en, this message translates to:
  /// **'Let’s revisit an earlier example of this skill.'**
  String get practiceRevisitOpening;

  /// No description provided for @practiceReviewMistake.
  ///
  /// In en, this message translates to:
  /// **'Practise this mistake'**
  String get practiceReviewMistake;

  /// No description provided for @englishCorrectionDidBaseReason.
  ///
  /// In en, this message translates to:
  /// **'After did, use the base form of the verb. For example, ask “Did she go?”'**
  String get englishCorrectionDidBaseReason;

  /// No description provided for @englishCorrectionPastReason.
  ///
  /// In en, this message translates to:
  /// **'Use the past form for an action completed yesterday or last week.'**
  String get englishCorrectionPastReason;

  /// No description provided for @practiceCurrentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Here’s your current question. {prompt}'**
  String practiceCurrentQuestion(String prompt);

  /// No description provided for @practiceReviewOpening.
  ///
  /// In en, this message translates to:
  /// **'Try this one on your own. It uses the skill you just practised.'**
  String get practiceReviewOpening;

  /// No description provided for @topicQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'{topic} · {count, plural, one {1 question} other {{count} questions}}'**
  String topicQuizTitle(String topic, int count);

  /// No description provided for @topicQuizNeedsModel.
  ///
  /// In en, this message translates to:
  /// **'Enable on-device AI to create a quiz about {topic}, then repeat your request.'**
  String topicQuizNeedsModel(String topic);

  /// No description provided for @topicQuizFailed.
  ///
  /// In en, this message translates to:
  /// **'I couldn’t put together a new quiz about {topic} from this response. Try a narrower topic.'**
  String topicQuizFailed(String topic);

  /// No description provided for @practiceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'I can discuss that topic in chat. Choose a supported practice skill for an exercise I can check.'**
  String get practiceUnsupported;

  /// No description provided for @practiceHintAdd.
  ///
  /// In en, this message translates to:
  /// **'Start at {left} and count forward {right}. What number do you reach?'**
  String practiceHintAdd(int left, int right);

  /// No description provided for @practiceHintSubtract.
  ///
  /// In en, this message translates to:
  /// **'Start at {left} and count back {right}.'**
  String practiceHintSubtract(int left, int right);

  /// No description provided for @practiceHintMultiply.
  ///
  /// In en, this message translates to:
  /// **'Think of {left} groups of {right}. Add the groups together.'**
  String practiceHintMultiply(int left, int right);

  /// No description provided for @practiceHintDivide.
  ///
  /// In en, this message translates to:
  /// **'How many groups of {right} fit into {left}?'**
  String practiceHintDivide(int right, int left);

  /// No description provided for @patternRuleSubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract {amount} each time.'**
  String patternRuleSubtract(int amount);

  /// No description provided for @patternRuleUnverified.
  ///
  /// In en, this message translates to:
  /// **'I can’t verify a constant step, whole-number multiplier, or repeating pair of steps across those terms. What rule is the exercise asking you to use?'**
  String get patternRuleUnverified;

  /// No description provided for @logicLetterPatternHint.
  ///
  /// In en, this message translates to:
  /// **'Count how many alphabet positions separate each pair of letters. Apply that jump to the final letter.'**
  String get logicLetterPatternHint;

  /// No description provided for @practiceHintPattern.
  ///
  /// In en, this message translates to:
  /// **'Compare {first} with {second} and look at the next jump. Does the same operation repeat or alternate?'**
  String practiceHintPattern(int first, int second);

  /// No description provided for @practiceHintCombinedForces.
  ///
  /// In en, this message translates to:
  /// **'Check the direction of each push. Forces in the same direction add. Opposing forces subtract.'**
  String get practiceHintCombinedForces;

  /// No description provided for @practiceHintForce.
  ///
  /// In en, this message translates to:
  /// **'Compare the two force arrows. Which is longer, or are they equal?'**
  String get practiceHintForce;

  /// No description provided for @practiceHintScale.
  ///
  /// In en, this message translates to:
  /// **'Read how many kilometres one centimetre represents. Multiply that by the route length on the map.'**
  String get practiceHintScale;

  /// No description provided for @practiceHintSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed is distance divided by elapsed time. Keep the distance and time units consistent.'**
  String get practiceHintSpeed;

  /// No description provided for @practiceHintDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance is speed multiplied by elapsed time. Match the units before multiplying.'**
  String get practiceHintDistance;

  /// No description provided for @practiceHintDirection.
  ///
  /// In en, this message translates to:
  /// **'Trace the turn one quarter-turn at a time on a compass.'**
  String get practiceHintDirection;

  /// No description provided for @practiceHintHemisphere.
  ///
  /// In en, this message translates to:
  /// **'Check which side of zero the coordinate falls on and which axis it measures.'**
  String get practiceHintHemisphere;

  /// No description provided for @practiceHintConditional.
  ///
  /// In en, this message translates to:
  /// **'Identify the condition first. Which conclusion does the rule guarantee when that condition holds?'**
  String get practiceHintConditional;

  /// No description provided for @practiceHintConverse.
  ///
  /// In en, this message translates to:
  /// **'Consider whether a different condition could also produce the same result.'**
  String get practiceHintConverse;

  /// No description provided for @practiceHintBoard.
  ///
  /// In en, this message translates to:
  /// **'Look for a legal move that meets this goal: {goal}'**
  String practiceHintBoard(String goal);

  /// No description provided for @netForcePrompt.
  ///
  /// In en, this message translates to:
  /// **'Opposing forces act on an object: ← {left} N | {right} N →. What is the net force?'**
  String netForcePrompt(int left, int right);

  /// No description provided for @netForceLeft.
  ///
  /// In en, this message translates to:
  /// **'{value} N left'**
  String netForceLeft(int value);

  /// No description provided for @netForceRight.
  ///
  /// In en, this message translates to:
  /// **'{value} N right'**
  String netForceRight(int value);

  /// No description provided for @netForceZero.
  ///
  /// In en, this message translates to:
  /// **'0 N (balanced)'**
  String get netForceZero;

  /// No description provided for @netForceFeedback.
  ///
  /// In en, this message translates to:
  /// **'You chose {chosen}. Opposing forces subtract: {left} N left and {right} N right give {actual}.'**
  String netForceFeedback(String chosen, int left, int right, String actual);

  /// No description provided for @patternRuleAlternating.
  ///
  /// In en, this message translates to:
  /// **'Rule: alternate {first}, then {second}.'**
  String patternRuleAlternating(String first, String second);

  /// No description provided for @patternRuleArithmetic.
  ///
  /// In en, this message translates to:
  /// **'Rule: change by {step} each time.'**
  String patternRuleArithmetic(String step);

  /// No description provided for @patternRuleGeometric.
  ///
  /// In en, this message translates to:
  /// **'Rule: multiply by {ratio} each time.'**
  String patternRuleGeometric(int ratio);

  /// No description provided for @stockReview_logic_disjunction.
  ///
  /// In en, this message translates to:
  /// **'A card is red or blue. It is not blue. What follows? | It is red | It is green | Its color is unknown | Only red and blue are possible, so excluding blue leaves red. | The switch is either on or off. It is not on. What follows? | It is off | It is broken | It must be on | The stated alternatives are on and off; excluding on leaves off.'**
  String get stockReview_logic_disjunction;

  /// No description provided for @stockReview_logic_letters.
  ///
  /// In en, this message translates to:
  /// **'Continue the alphabet pattern: B, D, F, H, … | J | I | K | Skip one letter each time. | Continue the alphabet pattern: C, E, G, I, … | K | J | L | Each term is two alphabet positions after the previous one.'**
  String get stockReview_logic_letters;

  /// No description provided for @stockReview_logic_doubling.
  ///
  /// In en, this message translates to:
  /// **'Continue the same rule: 5, 10, 20, 40, … | 80 | 60 | 50 | Each term is twice the previous term. | Continue the same rule: 4, 8, 16, 32, … | 64 | 48 | 40 | Each term is multiplied by two.'**
  String get stockReview_logic_doubling;

  /// No description provided for @stockReview_logic_shape.
  ///
  /// In en, this message translates to:
  /// **'How many sides does a quadrilateral have? | Four | Three | Five | A quadrilateral is defined as a four-sided polygon. | How many sides does a pentagon have? | Five | Four | Six | A pentagon is defined as a five-sided polygon.'**
  String get stockReview_logic_shape;

  /// No description provided for @stockReview_logic_order.
  ///
  /// In en, this message translates to:
  /// **'Mia arrived before Leo, and Leo before Ava. Who arrived last? | Ava | Mia | Leo | The stated order is Mia, Leo, Ava. | A is taller than B, and B is taller than C. Who is shortest? | C | A | B | The order from tallest to shortest is A, B, C.'**
  String get stockReview_logic_order;

  /// No description provided for @stockReview_geography_ocean.
  ///
  /// In en, this message translates to:
  /// **'Which ocean lies between Asia and the Americas? | Pacific Ocean | Indian Ocean | Arctic Ocean | The Pacific Ocean lies between Asia and the Americas. | Which ocean borders the eastern coast of Africa? | Indian Ocean | Arctic Ocean | Southern Ocean | The Indian Ocean borders eastern Africa.'**
  String get stockReview_geography_ocean;

  /// No description provided for @stockReview_geography_capital.
  ///
  /// In en, this message translates to:
  /// **'Which city is the capital of France? | Paris | Lyon | Marseille | Paris is the capital of France. | Which city is the capital of Italy? | Rome | Milan | Naples | Rome is the capital of Italy.'**
  String get stockReview_geography_capital;

  /// No description provided for @stockReview_geography_continent.
  ///
  /// In en, this message translates to:
  /// **'On which continent is the Gobi Desert? | Asia | Africa | Europe | The Gobi Desert is in Asia. | On which continent is the Atacama Desert? | South America | Africa | Europe | The Atacama Desert is in South America.'**
  String get stockReview_geography_continent;

  /// No description provided for @stockReview_geography_contours.
  ///
  /// In en, this message translates to:
  /// **'On a contour map, widely spaced contour lines generally indicate what? | A gentle slope | A steep slope | A river boundary | A small elevation change over a long horizontal distance indicates a gentle slope. | On a contour map, a steep slope usually has what? | Closely spaced contour lines | Widely spaced contour lines | No contour lines | Close contours show elevation changing quickly over horizontal distance.'**
  String get stockReview_geography_contours;

  /// No description provided for @stockReview_geography_climate.
  ///
  /// In en, this message translates to:
  /// **'Which describes climate? | The region usually has cold winters | Snow is falling right now | It rained yesterday | Climate describes typical conditions over a long period. | Which is a weather observation? | It is windy this afternoon | The region has dry summers on average | Winters are typically mild | Weather describes conditions at a particular time.'**
  String get stockReview_geography_climate;

  /// No description provided for @stockReview_physics_gravity.
  ///
  /// In en, this message translates to:
  /// **'What causes an unsupported apple to fall toward Earth? | Gravity | Magnetism | Sound | Earth’s gravitational attraction pulls the apple toward Earth. | What holds the Moon in orbit around Earth? | Gravity | Friction | Sound | Earth’s gravity provides the attraction needed for the Moon’s orbit.'**
  String get stockReview_physics_gravity;

  /// No description provided for @stockReview_physics_force_unit.
  ///
  /// In en, this message translates to:
  /// **'Which quantity is measured in newtons? | Force | Time | Temperature | The newton is the SI unit of force. | A push is measured as 3 N. What does N measure? | Force | Power | Distance | N stands for newtons, the SI unit of force.'**
  String get stockReview_physics_force_unit;

  /// No description provided for @stockReview_physics_elastic.
  ///
  /// In en, this message translates to:
  /// **'What energy is stored in a compressed spring? | Elastic potential energy | Sound energy | Nuclear energy | A compressed spring stores elastic potential energy. | What energy does a stretched elastic band store? | Elastic potential energy | Nuclear energy | Sound energy | Stretching an elastic band stores elastic potential energy.'**
  String get stockReview_physics_elastic;

  /// No description provided for @stockReview_physics_velocity.
  ///
  /// In en, this message translates to:
  /// **'A car turns while its speed stays constant. What changes? | Its velocity direction | Its mass | Its speed | Velocity includes direction; turning changes it even when speed stays constant. | A runner moves at the same speed around a bend. What changes? | Direction of velocity | Mass | Speed | Velocity changes when direction changes, even at constant speed.'**
  String get stockReview_physics_velocity;

  /// No description provided for @stockReview_physics_conduction.
  ///
  /// In en, this message translates to:
  /// **'A metal pan handle and a wooden handle are equally hot. Which normally transfers heat to your hand faster? | The metal handle | The wooden handle | Both necessarily transfer heat equally fast | Metal generally conducts heat faster than wood. | Why does a metal surface feel colder than a wooden surface at the same temperature below skin temperature? | Metal draws heat from your hand faster | Metal must be at a lower temperature | Wood generates heat | Metal generally conducts heat away from skin faster.'**
  String get stockReview_physics_conduction;

  /// No description provided for @stockReview_physics_inertia.
  ///
  /// In en, this message translates to:
  /// **'An object moves in a straight line at constant velocity. What is its net force? | Zero | A force in the direction of motion | A force opposite the motion | Constant velocity means zero acceleration, hence zero net force. | A puck slides with zero net force. How does its velocity change? | It stays constant | It must slow down | It must speed up | Zero net force means zero acceleration, so velocity remains constant.'**
  String get stockReview_physics_inertia;

  /// No description provided for @stockReview_english_agreement.
  ///
  /// In en, this message translates to:
  /// **'Complete the habitual action: She ___ to work every day. | walks | walk | walking | Use walks with she when talking about a daily habit. | Complete the habitual action: He ___ breakfast at seven every morning. | eats | eat | eating | Use eats with he when talking about a daily habit.'**
  String get stockReview_english_agreement;

  /// No description provided for @stockReview_english_opposites.
  ///
  /// In en, this message translates to:
  /// **'Which word is the opposite of “large”? | Small | Huge | Wide | Small is the opposite of large. | Which word is the opposite of “early”? | Late | Soon | Quick | Late is the opposite of early.'**
  String get stockReview_english_opposites;

  /// No description provided for @stockReview_english_article.
  ///
  /// In en, this message translates to:
  /// **'Choose the indefinite article: “I saw ___ orange.” | an | a | the | Use an before the vowel sound in orange. | Choose the indefinite article: “She found ___ book.” | a | an | the | Use a before the consonant sound in book.'**
  String get stockReview_english_article;

  /// No description provided for @stockReview_english_past.
  ///
  /// In en, this message translates to:
  /// **'Complete the finished action: “Yesterday, we ___ football.” | played | play | will play | Played is the past form and yesterday marks a finished past time. | Complete the finished action: “Last week, she ___ her friend.” | visited | visits | will visit | Visited is the past form and last week marks a finished past time.'**
  String get stockReview_english_past;

  /// No description provided for @stockReview_english_polite.
  ///
  /// In en, this message translates to:
  /// **'Which is the most polite request for a pen? | Could I borrow a pen, please? | Give me a pen now. | Pen. Now. | Could I borrow …, please? is a polite request. | Which is the most polite request for help? | Could you help me, please? | Help me now. | You. Help. | Could you …, please? is a polite request.'**
  String get stockReview_english_polite;

  /// No description provided for @stockReview_english_library.
  ///
  /// In en, this message translates to:
  /// **'Where can you usually borrow a book and return it later? | A library | A bookshop | A bakery | Libraries lend books; bookshops usually sell them. | Which place usually sells books rather than lending them? | A bookshop | A library | A swimming pool | Bookshops sell books; libraries lend them.'**
  String get stockReview_english_library;

  /// No description provided for @stockReview_english_price.
  ///
  /// In en, this message translates to:
  /// **'Which question asks the price of a ticket? | How much is the ticket? | How old is the ticket? | Where is the ticket? | How much asks for the price. | Which question asks the price of a bag? | How much does the bag cost? | How old is the bag? | Where is the bag? | How much does it cost asks for the price.'**
  String get stockReview_english_price;

  /// No description provided for @stockReview_english_age.
  ///
  /// In en, this message translates to:
  /// **'Complete: “She ___ ten years old.” | is | has | does | English uses the verb be to express age: she is ten. | Complete: “They ___ nine years old.” | are | have | do | English uses the verb be to express age: they are nine.'**
  String get stockReview_english_age;

  /// Ask for the plural form of an English noun
  ///
  /// In en, this message translates to:
  /// **'What is the plural of “{noun}”?'**
  String nounPluralPrompt(String noun);

  /// Explain the correct plural of an English noun
  ///
  /// In en, this message translates to:
  /// **'The plural of “{noun}” is “{plural}”.'**
  String nounPluralFeedback(String noun, String plural);

  /// No description provided for @starTrailTitle.
  ///
  /// In en, this message translates to:
  /// **'My star trail'**
  String get starTrailTitle;

  /// Number of stars earned in a subject
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String starTrailCount(int count);

  /// No description provided for @starTrailHomeAction.
  ///
  /// In en, this message translates to:
  /// **'Open my star trail'**
  String get starTrailHomeAction;

  /// No description provided for @starTrailEarned.
  ///
  /// In en, this message translates to:
  /// **'Star earned!'**
  String get starTrailEarned;

  /// No description provided for @starTrailBadgeEarned.
  ///
  /// In en, this message translates to:
  /// **'Badge earned!'**
  String get starTrailBadgeEarned;

  /// No description provided for @starTrailChooseSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject'**
  String get starTrailChooseSubject;

  /// No description provided for @starTrailJourney.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get starTrailJourney;

  /// No description provided for @starTrailIntro.
  ///
  /// In en, this message translates to:
  /// **'Solve a new challenge to light a star. Hints are welcome!'**
  String get starTrailIntro;

  /// Stars needed to reach the next badge
  ///
  /// In en, this message translates to:
  /// **'Next badge at {count} stars'**
  String starTrailNextBadge(int count);

  /// No description provided for @starTrailComplete.
  ///
  /// In en, this message translates to:
  /// **'Amazing! You reached every badge!'**
  String get starTrailComplete;

  /// A milestone badge on the star trail
  ///
  /// In en, this message translates to:
  /// **'Badge at {count} stars'**
  String starTrailBadge(int count);

  /// No description provided for @starTrailBadgeUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get starTrailBadgeUnlocked;

  /// No description provided for @starTrailBadgeLocked.
  ///
  /// In en, this message translates to:
  /// **'Not yet earned'**
  String get starTrailBadgeLocked;

  /// No description provided for @starTrailPlay.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing'**
  String get starTrailPlay;

  /// No description provided for @starTrailStargazer.
  ///
  /// In en, this message translates to:
  /// **'Stargazer'**
  String get starTrailStargazer;

  /// No description provided for @starTrailMoonWalker.
  ///
  /// In en, this message translates to:
  /// **'Moon Walker'**
  String get starTrailMoonWalker;

  /// No description provided for @starTrailStarCaptain.
  ///
  /// In en, this message translates to:
  /// **'Star Captain'**
  String get starTrailStarCaptain;

  /// Accessible status of a star on the trail
  ///
  /// In en, this message translates to:
  /// **'Star {number}: {status}'**
  String starTrailStop(int number, String status);

  /// No description provided for @trailSkill_development.
  ///
  /// In en, this message translates to:
  /// **'Move a knight or bishop'**
  String get trailSkill_development;

  /// No description provided for @trailSkill_capture.
  ///
  /// In en, this message translates to:
  /// **'Capture a piece'**
  String get trailSkill_capture;

  /// No description provided for @trailSkill_check.
  ///
  /// In en, this message translates to:
  /// **'Put the king in check'**
  String get trailSkill_check;

  /// No description provided for @trailSkill_evasion.
  ///
  /// In en, this message translates to:
  /// **'Escape check'**
  String get trailSkill_evasion;

  /// No description provided for @trailSkill_quiet.
  ///
  /// In en, this message translates to:
  /// **'Make a move without capturing'**
  String get trailSkill_quiet;

  /// No description provided for @trailSkill_central.
  ///
  /// In en, this message translates to:
  /// **'Move towards the center'**
  String get trailSkill_central;

  /// No description provided for @trailSkill_promotion.
  ///
  /// In en, this message translates to:
  /// **'Promote a piece'**
  String get trailSkill_promotion;

  /// No description provided for @trailSkill_addition.
  ///
  /// In en, this message translates to:
  /// **'Put two groups together'**
  String get trailSkill_addition;

  /// No description provided for @trailSkill_subtraction.
  ///
  /// In en, this message translates to:
  /// **'Take away'**
  String get trailSkill_subtraction;

  /// No description provided for @trailSkill_multiplication.
  ///
  /// In en, this message translates to:
  /// **'Multiply groups'**
  String get trailSkill_multiplication;

  /// No description provided for @trailSkill_division.
  ///
  /// In en, this message translates to:
  /// **'Divide into groups'**
  String get trailSkill_division;

  /// No description provided for @trailSkill_addition_carry.
  ///
  /// In en, this message translates to:
  /// **'Add with carrying'**
  String get trailSkill_addition_carry;

  /// No description provided for @trailSkill_subtraction_borrow.
  ///
  /// In en, this message translates to:
  /// **'Subtract with borrowing'**
  String get trailSkill_subtraction_borrow;

  /// No description provided for @trailSkill_english_opposites.
  ///
  /// In en, this message translates to:
  /// **'Spot opposite words'**
  String get trailSkill_english_opposites;

  /// No description provided for @trailSkill_english_article.
  ///
  /// In en, this message translates to:
  /// **'Choose a or an'**
  String get trailSkill_english_article;

  /// No description provided for @trailSkill_english_agreement.
  ///
  /// In en, this message translates to:
  /// **'Choose the right verb'**
  String get trailSkill_english_agreement;

  /// No description provided for @trailSkill_english_past.
  ///
  /// In en, this message translates to:
  /// **'Talk about the past'**
  String get trailSkill_english_past;

  /// No description provided for @trailSkill_english_polite.
  ///
  /// In en, this message translates to:
  /// **'Choose a polite request'**
  String get trailSkill_english_polite;

  /// No description provided for @trailSkill_english_price.
  ///
  /// In en, this message translates to:
  /// **'Ask about a price'**
  String get trailSkill_english_price;

  /// No description provided for @trailSkill_logic_shape.
  ///
  /// In en, this message translates to:
  /// **'Count sides of shapes'**
  String get trailSkill_logic_shape;

  /// No description provided for @trailSkill_logic_order.
  ///
  /// In en, this message translates to:
  /// **'Work out the order'**
  String get trailSkill_logic_order;

  /// No description provided for @trailSkill_logic_letters.
  ///
  /// In en, this message translates to:
  /// **'Continue a letter pattern'**
  String get trailSkill_logic_letters;

  /// No description provided for @trailSkill_logic_doubling.
  ///
  /// In en, this message translates to:
  /// **'Double the number'**
  String get trailSkill_logic_doubling;

  /// No description provided for @trailSkill_logic_pattern.
  ///
  /// In en, this message translates to:
  /// **'Continue a number pattern'**
  String get trailSkill_logic_pattern;

  /// No description provided for @trailSkill_logic_conditional.
  ///
  /// In en, this message translates to:
  /// **'Follow an if-then rule'**
  String get trailSkill_logic_conditional;

  /// No description provided for @trailSkill_logic_converse.
  ///
  /// In en, this message translates to:
  /// **'Check what a rule proves'**
  String get trailSkill_logic_converse;

  /// No description provided for @trailSkill_logic_disjunction.
  ///
  /// In en, this message translates to:
  /// **'Choose between two options'**
  String get trailSkill_logic_disjunction;

  /// No description provided for @trailSkill_geography_continent.
  ///
  /// In en, this message translates to:
  /// **'Find a desert’s continent'**
  String get trailSkill_geography_continent;

  /// No description provided for @trailSkill_geography_ocean.
  ///
  /// In en, this message translates to:
  /// **'Find the right ocean'**
  String get trailSkill_geography_ocean;

  /// No description provided for @trailSkill_geography_direction.
  ///
  /// In en, this message translates to:
  /// **'Find the opposite direction'**
  String get trailSkill_geography_direction;

  /// No description provided for @trailSkill_geography_capital.
  ///
  /// In en, this message translates to:
  /// **'Find the capital city'**
  String get trailSkill_geography_capital;

  /// No description provided for @trailSkill_geography_climate.
  ///
  /// In en, this message translates to:
  /// **'Tell climate from weather'**
  String get trailSkill_geography_climate;

  /// No description provided for @trailSkill_geography_scale.
  ///
  /// In en, this message translates to:
  /// **'Work out distance on a map'**
  String get trailSkill_geography_scale;

  /// No description provided for @trailSkill_geography_contours.
  ///
  /// In en, this message translates to:
  /// **'Read a contour map'**
  String get trailSkill_geography_contours;

  /// No description provided for @trailSkill_geography_hemisphere.
  ///
  /// In en, this message translates to:
  /// **'Find the hemisphere'**
  String get trailSkill_geography_hemisphere;

  /// No description provided for @trailSkill_physics_gravity.
  ///
  /// In en, this message translates to:
  /// **'Explore gravity'**
  String get trailSkill_physics_gravity;

  /// No description provided for @trailSkill_physics_elastic.
  ///
  /// In en, this message translates to:
  /// **'Explore energy in springs'**
  String get trailSkill_physics_elastic;

  /// No description provided for @trailSkill_physics_force.
  ///
  /// In en, this message translates to:
  /// **'Work out combined forces'**
  String get trailSkill_physics_force;

  /// No description provided for @trailSkill_physics_force_unit.
  ///
  /// In en, this message translates to:
  /// **'Measure force in newtons'**
  String get trailSkill_physics_force_unit;

  /// No description provided for @trailSkill_physics_speed.
  ///
  /// In en, this message translates to:
  /// **'Work out average speed'**
  String get trailSkill_physics_speed;

  /// No description provided for @trailSkill_physics_inertia.
  ///
  /// In en, this message translates to:
  /// **'Explore motion and force'**
  String get trailSkill_physics_inertia;

  /// No description provided for @trailSkill_physics_net_force.
  ///
  /// In en, this message translates to:
  /// **'Work out net force'**
  String get trailSkill_physics_net_force;

  /// No description provided for @trailSkill_physics_velocity.
  ///
  /// In en, this message translates to:
  /// **'Explore speed and direction'**
  String get trailSkill_physics_velocity;

  /// No description provided for @trailSkill_physics_conduction.
  ///
  /// In en, this message translates to:
  /// **'Explore how heat travels'**
  String get trailSkill_physics_conduction;

  /// No description provided for @skillTrailTitle.
  ///
  /// In en, this message translates to:
  /// **'Your skill trail'**
  String get skillTrailTitle;

  /// No description provided for @skillTrailChooseAge.
  ///
  /// In en, this message translates to:
  /// **'Choose your age group'**
  String get skillTrailChooseAge;

  /// No description provided for @skillTrailAgeEarly.
  ///
  /// In en, this message translates to:
  /// **'Ages 4–6'**
  String get skillTrailAgeEarly;

  /// No description provided for @skillTrailAgeMiddle.
  ///
  /// In en, this message translates to:
  /// **'Ages 7–9'**
  String get skillTrailAgeMiddle;

  /// No description provided for @skillTrailAgeOlder.
  ///
  /// In en, this message translates to:
  /// **'Ages 10–12'**
  String get skillTrailAgeOlder;

  /// No description provided for @skillTrailChooseAgeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an age group to see your skills. You can change it anytime.'**
  String get skillTrailChooseAgeHint;

  /// No description provided for @skillTrailAllSubjects.
  ///
  /// In en, this message translates to:
  /// **'Your subjects'**
  String get skillTrailAllSubjects;

  /// No description provided for @skillTrailNoSkills.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get skillTrailNoSkills;

  /// Number of learned skills in a subject
  ///
  /// In en, this message translates to:
  /// **'{learned} of {total} learned'**
  String skillTrailProgress(int learned, int total);

  /// No description provided for @skillTrailEmptyBand.
  ///
  /// In en, this message translates to:
  /// **'Skills for this age group are coming soon.'**
  String get skillTrailEmptyBand;

  /// No description provided for @skillTrailBandComplete.
  ///
  /// In en, this message translates to:
  /// **'You learned every skill on this path!'**
  String get skillTrailBandComplete;

  /// No description provided for @skillTrailLearningNow.
  ///
  /// In en, this message translates to:
  /// **'Learning now'**
  String get skillTrailLearningNow;

  /// No description provided for @skillTrailNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get skillTrailNext;

  /// No description provided for @skillTrailLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get skillTrailLearned;

  /// No description provided for @skillTrailNoneLearned.
  ///
  /// In en, this message translates to:
  /// **'Your learned skills will appear here.'**
  String get skillTrailNoneLearned;

  /// Number of distinct examples checked toward learning a skill
  ///
  /// In en, this message translates to:
  /// **'{count} of 2 examples solved'**
  String skillTrailExamples(int count);

  /// Professor introduces the current skill
  ///
  /// In en, this message translates to:
  /// **'Let’s {skill}.'**
  String trailGoalOpening(String skill);

  /// No description provided for @trailSkill_logic_simple_shapes.
  ///
  /// In en, this message translates to:
  /// **'Find simple shapes'**
  String get trailSkill_logic_simple_shapes;

  /// No description provided for @stockReview_logic_simple_shapes.
  ///
  /// In en, this message translates to:
  /// **'Which shape is round? | Circle | Square | Triangle | A circle is round. | Which shape has three sides? | 🔺 Triangle | ⚪ Circle | 🟦 Square | A triangle has three sides. | Which shape has four equal sides? | Square | Circle | Triangle | A square has four equal sides.'**
  String get stockReview_logic_simple_shapes;

  /// No description provided for @trailSkill_logic_before_after.
  ///
  /// In en, this message translates to:
  /// **'Find what comes next'**
  String get trailSkill_logic_before_after;

  /// No description provided for @stockReview_logic_before_after.
  ///
  /// In en, this message translates to:
  /// **'What comes after 1? | 2 | 3 | 4 | Two comes after one. | What comes before 3? | 2 | 4 | 5 | Two comes before three. | What comes after A? | B | C | D | B comes after A.'**
  String get stockReview_logic_before_after;

  /// No description provided for @trailSkill_logic_simple_patterns.
  ///
  /// In en, this message translates to:
  /// **'Continue a simple pattern'**
  String get trailSkill_logic_simple_patterns;

  /// No description provided for @stockReview_logic_simple_patterns.
  ///
  /// In en, this message translates to:
  /// **'What comes next: 🔴 🔵 🔴 🔵 …? | 🔴 | 🔵 | 🟢 | Red and blue take turns. | What comes next: ⭐ 🌙 ⭐ 🌙 …? | ⭐ | 🌙 | ☀️ | Star and moon take turns. | What comes next: 🐱 🐶 🐱 🐶 …? | 🐱 | 🐶 | 🐰 | Cat and dog take turns.'**
  String get stockReview_logic_simple_patterns;

  /// No description provided for @trailSkill_geography_land_water.
  ///
  /// In en, this message translates to:
  /// **'Spot land and water'**
  String get trailSkill_geography_land_water;

  /// No description provided for @stockReview_geography_land_water.
  ///
  /// In en, this message translates to:
  /// **'Which is water? | Ocean | Mountain | Field | An ocean is a large body of water. | Which is land? | Mountain | Ocean | Lake | A mountain is on land. | Which place holds water? | Lake | Hill | Forest | A lake is water surrounded by land.'**
  String get stockReview_geography_land_water;

  /// No description provided for @trailSkill_geography_map_pictures.
  ///
  /// In en, this message translates to:
  /// **'Read a picture map'**
  String get trailSkill_geography_map_pictures;

  /// No description provided for @stockReview_geography_map_pictures.
  ///
  /// In en, this message translates to:
  /// **'On a map, 🌳 means a tree. What does 🌳 show? | Tree | House | River | The map says 🌳 means a tree. | On a map, 🏠 means a house. What does 🏠 show? | House | Tree | Lake | The map says 🏠 means a house. | On a map, ⭐ means a playground. What does ⭐ show? | Playground | School | Shop | The map says ⭐ means a playground.'**
  String get stockReview_geography_map_pictures;

  /// No description provided for @trailSkill_geography_near_far.
  ///
  /// In en, this message translates to:
  /// **'Compare near and far'**
  String get trailSkill_geography_near_far;

  /// No description provided for @stockReview_geography_near_far.
  ///
  /// In en, this message translates to:
  /// **'A tree is next to you. A hill is far away. What is nearer? | Tree | Hill | Both are equally near | The tree is next to you. | A shop is across the street. A lake is far away. What is farther? | Lake | Shop | Both are equally far | The lake is far away. | A ball is at your feet. A house is far away. What is nearer? | Ball | House | Both are equally near | The ball is at your feet.'**
  String get stockReview_geography_near_far;

  /// No description provided for @trailSkill_physics_push_pull.
  ///
  /// In en, this message translates to:
  /// **'Spot pushes and pulls'**
  String get trailSkill_physics_push_pull;

  /// No description provided for @stockReview_physics_push_pull.
  ///
  /// In en, this message translates to:
  /// **'You move a toy car away with your hand. Push or pull? | Push | Pull | Neither | You push the car away. | A wagon rolls toward you as you tug its rope. Push or pull? | Pull | Push | Neither | You pull the wagon towards you. | You press a door with your hands. It opens away from you. Push or pull? | Push | Pull | Neither | You push the door away.'**
  String get stockReview_physics_push_pull;

  /// No description provided for @trailSkill_physics_falling.
  ///
  /// In en, this message translates to:
  /// **'See what falls'**
  String get trailSkill_physics_falling;

  /// No description provided for @stockReview_physics_falling.
  ///
  /// In en, this message translates to:
  /// **'You let go of a ball. Where does it go? | Down | Up | Sideways only | The ball falls towards the ground. | A leaf falls from a tree. Where does it go? | Down | Up | Into space | The leaf falls towards the ground. | A toy drops from a table. Where does it go? | Down | Up | Through the ceiling | The toy falls towards the ground.'**
  String get stockReview_physics_falling;

  /// No description provided for @trailSkill_physics_motion.
  ///
  /// In en, this message translates to:
  /// **'Explore bouncing and rolling'**
  String get trailSkill_physics_motion;

  /// No description provided for @stockReview_physics_motion.
  ///
  /// In en, this message translates to:
  /// **'What can a round ball do on the floor? | Roll | Grow wings | Turn into a tree | A round ball can roll. | A bouncy ball hits the floor. What can it do? | Bounce up | Fly to the Moon | Turn into water | A bouncy ball can bounce back up. | What can a toy car with wheels do on the floor? | Roll | Grow leaves | Melt into juice | Its wheels can roll on the floor.'**
  String get stockReview_physics_motion;

  /// No description provided for @trailSkill_english_colors.
  ///
  /// In en, this message translates to:
  /// **'Name colors in English'**
  String get trailSkill_english_colors;

  /// No description provided for @stockReview_english_colors.
  ///
  /// In en, this message translates to:
  /// **'Which word names this color: 🔴? | Red | Blue | Green | Red is the English word for this color. | Which word names this color: 🔵? | Blue | Red | Green | Blue is the English word for this color. | Which word names this color: 🟢? | Green | Red | Blue | Green is the English word for this color.'**
  String get stockReview_english_colors;

  /// No description provided for @trailSkill_english_animals.
  ///
  /// In en, this message translates to:
  /// **'Name animals in English'**
  String get trailSkill_english_animals;

  /// No description provided for @stockReview_english_animals.
  ///
  /// In en, this message translates to:
  /// **'Which word names this animal: 🐱? | Cat | Dog | Fish | Cat is the English word for this animal. | Which word names this animal: 🐶? | Dog | Cat | Fish | Dog is the English word for this animal. | Which word names this animal: 🐟? | Fish | Cat | Dog | Fish is the English word for this animal.'**
  String get stockReview_english_animals;

  /// No description provided for @trailSkill_english_greetings.
  ///
  /// In en, this message translates to:
  /// **'Choose English greetings'**
  String get trailSkill_english_greetings;

  /// No description provided for @stockReview_english_greetings.
  ///
  /// In en, this message translates to:
  /// **'What can you say to greet someone? | Hello | Goodbye | Night | Hello is a greeting. | What can you say when leaving? | Goodbye | Hello | Morning | Goodbye is a way to say you are leaving. | What can you say to greet someone in the morning? | Good morning | Good night | Goodbye | Good morning is a morning greeting.'**
  String get stockReview_english_greetings;

  /// Professor feedback after demonstrating a skill
  ///
  /// In en, this message translates to:
  /// **'You learned to {skill}! Next, let’s {next}.'**
  String trailMasteredNext(String skill, String next);

  /// Professor feedback after demonstrating a skill
  ///
  /// In en, this message translates to:
  /// **'You learned to {skill}! You finished this path.'**
  String trailMasteredComplete(String skill);

  /// No description provided for @trailSkillClue.
  ///
  /// In en, this message translates to:
  /// **'Look closely at each choice.'**
  String get trailSkillClue;

  /// No description provided for @trailHint_english_colors.
  ///
  /// In en, this message translates to:
  /// **'Think of the color named in each choice.'**
  String get trailHint_english_colors;

  /// No description provided for @trailHint_english_animals.
  ///
  /// In en, this message translates to:
  /// **'Think about what kind of animal the question describes.'**
  String get trailHint_english_animals;

  /// No description provided for @trailHint_english_greetings.
  ///
  /// In en, this message translates to:
  /// **'Think about what you say when you meet someone.'**
  String get trailHint_english_greetings;

  /// No description provided for @trailHint_english_article.
  ///
  /// In en, this message translates to:
  /// **'Listen to the first sound of the word after the gap.'**
  String get trailHint_english_article;

  /// No description provided for @trailHint_english_agreement.
  ///
  /// In en, this message translates to:
  /// **'Look at who does the action, then compare the verb endings.'**
  String get trailHint_english_agreement;

  /// No description provided for @trailHint_english_past.
  ///
  /// In en, this message translates to:
  /// **'Look for a word that tells you when the action happened.'**
  String get trailHint_english_past;

  /// No description provided for @trailHint_english_polite.
  ///
  /// In en, this message translates to:
  /// **'Look for a request that sounds kind and respectful.'**
  String get trailHint_english_polite;

  /// No description provided for @trailHint_english_price.
  ///
  /// In en, this message translates to:
  /// **'Find the question that asks about money.'**
  String get trailHint_english_price;

  /// No description provided for @trailHint_logic_simple_shapes.
  ///
  /// In en, this message translates to:
  /// **'Look at the shape and count its sides or corners.'**
  String get trailHint_logic_simple_shapes;

  /// No description provided for @trailHint_logic_before_after.
  ///
  /// In en, this message translates to:
  /// **'Put the items in the order described, one at a time.'**
  String get trailHint_logic_before_after;

  /// No description provided for @trailHint_logic_simple_patterns.
  ///
  /// In en, this message translates to:
  /// **'Look at what repeats, then continue the same order.'**
  String get trailHint_logic_simple_patterns;

  /// No description provided for @trailHint_logic_letters.
  ///
  /// In en, this message translates to:
  /// **'Look at how many alphabet positions separate the letters.'**
  String get trailHint_logic_letters;

  /// No description provided for @trailHint_logic_doubling.
  ///
  /// In en, this message translates to:
  /// **'Compare each number with the one before it.'**
  String get trailHint_logic_doubling;

  /// No description provided for @trailHint_logic_pattern.
  ///
  /// In en, this message translates to:
  /// **'Compare neighboring terms to find a repeating rule.'**
  String get trailHint_logic_pattern;

  /// No description provided for @trailHint_logic_conditional.
  ///
  /// In en, this message translates to:
  /// **'Find the condition and what follows from it.'**
  String get trailHint_logic_conditional;

  /// No description provided for @trailHint_logic_converse.
  ///
  /// In en, this message translates to:
  /// **'Check which part is the condition and which part follows.'**
  String get trailHint_logic_converse;

  /// No description provided for @trailHint_logic_disjunction.
  ///
  /// In en, this message translates to:
  /// **'List the possible choices, then eliminate the one ruled out.'**
  String get trailHint_logic_disjunction;

  /// No description provided for @trailHint_geography_land_water.
  ///
  /// In en, this message translates to:
  /// **'Think about whether the place is dry land or covered by water.'**
  String get trailHint_geography_land_water;

  /// No description provided for @trailHint_geography_map_pictures.
  ///
  /// In en, this message translates to:
  /// **'Look at the picture and consider what it represents on a map.'**
  String get trailHint_geography_map_pictures;

  /// No description provided for @trailHint_geography_near_far.
  ///
  /// In en, this message translates to:
  /// **'Compare the distances from the starting place.'**
  String get trailHint_geography_near_far;

  /// No description provided for @trailHint_geography_ocean.
  ///
  /// In en, this message translates to:
  /// **'Picture the places named on a world map.'**
  String get trailHint_geography_ocean;

  /// No description provided for @trailHint_geography_capital.
  ///
  /// In en, this message translates to:
  /// **'Think about which city is the country’s seat of government.'**
  String get trailHint_geography_capital;

  /// No description provided for @trailHint_geography_climate.
  ///
  /// In en, this message translates to:
  /// **'Think about whether the question describes a long period or one day.'**
  String get trailHint_geography_climate;

  /// No description provided for @trailHint_geography_scale.
  ///
  /// In en, this message translates to:
  /// **'Use the map scale to connect map distance with real distance.'**
  String get trailHint_geography_scale;

  /// No description provided for @trailHint_geography_contours.
  ///
  /// In en, this message translates to:
  /// **'Compare how close together the contour lines are.'**
  String get trailHint_geography_contours;

  /// No description provided for @trailHint_geography_hemisphere.
  ///
  /// In en, this message translates to:
  /// **'Find the equator and consider which side the place is on.'**
  String get trailHint_geography_hemisphere;

  /// No description provided for @trailHint_physics_push_pull.
  ///
  /// In en, this message translates to:
  /// **'Think about whether the force moves the object away or toward you.'**
  String get trailHint_physics_push_pull;

  /// No description provided for @trailHint_physics_falling.
  ///
  /// In en, this message translates to:
  /// **'Think about what happens when an object is not held up.'**
  String get trailHint_physics_falling;

  /// No description provided for @trailHint_physics_motion.
  ///
  /// In en, this message translates to:
  /// **'Look for a change in where the object is.'**
  String get trailHint_physics_motion;

  /// No description provided for @trailHint_physics_force_unit.
  ///
  /// In en, this message translates to:
  /// **'Look for the quantity being measured, not its number.'**
  String get trailHint_physics_force_unit;

  /// No description provided for @trailHint_physics_speed.
  ///
  /// In en, this message translates to:
  /// **'Compare the distance traveled with the time taken.'**
  String get trailHint_physics_speed;

  /// No description provided for @trailHint_physics_inertia.
  ///
  /// In en, this message translates to:
  /// **'Think about whether the motion changes when the net force is zero.'**
  String get trailHint_physics_inertia;

  /// No description provided for @trailHint_physics_net_force.
  ///
  /// In en, this message translates to:
  /// **'Consider the direction and size of each force.'**
  String get trailHint_physics_net_force;

  /// No description provided for @trailHint_physics_velocity.
  ///
  /// In en, this message translates to:
  /// **'Think about direction as well as speed.'**
  String get trailHint_physics_velocity;

  /// No description provided for @trailHint_physics_conduction.
  ///
  /// In en, this message translates to:
  /// **'Compare how quickly heat travels through the materials.'**
  String get trailHint_physics_conduction;

  /// No description provided for @homeSyllabusTitle.
  ///
  /// In en, this message translates to:
  /// **'My syllabus'**
  String get homeSyllabusTitle;

  /// Syllabus for one school subject
  ///
  /// In en, this message translates to:
  /// **'{subject} syllabus'**
  String subjectSyllabusTitle(String subject);

  /// No description provided for @syllabusPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview for ages 4–6. Choose your age group for your own path.'**
  String get syllabusPreview;

  /// No description provided for @syllabusPreviewShort.
  ///
  /// In en, this message translates to:
  /// **'Preview for ages 4–6'**
  String get syllabusPreviewShort;

  /// No description provided for @syllabusViewSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose a syllabus'**
  String get syllabusViewSubject;

  /// No description provided for @syllabusStartPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice this subject'**
  String get syllabusStartPractice;

  /// No description provided for @syllabusComplete.
  ///
  /// In en, this message translates to:
  /// **'You learned every skill on this path!'**
  String get syllabusComplete;

  /// No description provided for @syllabusCurrentSummary.
  ///
  /// In en, this message translates to:
  /// **'Now: {current}'**
  String syllabusCurrentSummary(String current);

  /// No description provided for @syllabusCurrentNextSummary.
  ///
  /// In en, this message translates to:
  /// **'Now: {current} · Next: {next}'**
  String syllabusCurrentNextSummary(String current, String next);

  /// No description provided for @syllabusEarned.
  ///
  /// In en, this message translates to:
  /// **'You learned this!'**
  String get syllabusEarned;

  /// No description provided for @syllabusCurrent.
  ///
  /// In en, this message translates to:
  /// **'Learning now'**
  String get syllabusCurrent;

  /// No description provided for @syllabusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get syllabusUpcoming;

  /// No description provided for @syllabusExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get syllabusExercise;

  /// No description provided for @syllabusExerciseDone.
  ///
  /// In en, this message translates to:
  /// **'Exercise {number} done: {exercise}'**
  String syllabusExerciseDone(String exercise, int number);

  /// No description provided for @syllabusPracticeNext.
  ///
  /// In en, this message translates to:
  /// **'Exercise {number}: Practice next'**
  String syllabusPracticeNext(int number);

  /// No description provided for @syllabusExerciseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Exercise {number}: Coming up'**
  String syllabusExerciseUpcoming(int number);

  /// No description provided for @homeContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Your next lesson'**
  String get homeContinueTitle;

  /// No description provided for @homeSubjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject'**
  String get homeSubjectsTitle;

  /// No description provided for @homeContinuePractice.
  ///
  /// In en, this message translates to:
  /// **'Continue practice'**
  String get homeContinuePractice;

  /// Subject and professor guiding the Home lesson
  ///
  /// In en, this message translates to:
  /// **'{subject} with {professor}'**
  String homeLessonTutor(String subject, String professor);

  /// Position of the current learning goal along this subject's path
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String pathStepPosition(int step, int total);

  /// No description provided for @pathAnswerRetry.
  ///
  /// In en, this message translates to:
  /// **'Keep practicing how to {skill}.'**
  String pathAnswerRetry(String skill);

  /// No description provided for @pathAnswerFirst.
  ///
  /// In en, this message translates to:
  /// **'You showed you can {skill}. Solve one more example to learn this skill.'**
  String pathAnswerFirst(String skill);

  /// No description provided for @pathAnswerReview.
  ///
  /// In en, this message translates to:
  /// **'You’ve already used this example to practice how to {skill}.'**
  String pathAnswerReview(String skill);

  /// Mini lesson interface label
  ///
  /// In en, this message translates to:
  /// **'Mini lesson'**
  String get chapterTitle;

  /// Mini lesson interface label
  ///
  /// In en, this message translates to:
  /// **'Worked example'**
  String get chapterExample;

  /// Mini lesson interface label
  ///
  /// In en, this message translates to:
  /// **'Try another example'**
  String get chapterContinue;

  /// Mini lesson interface label
  ///
  /// In en, this message translates to:
  /// **'Read mini lesson'**
  String get chapterRead;

  /// Mini lesson explanation for chess development
  ///
  /// In en, this message translates to:
  /// **'Develop a piece by moving it from its starting square to a useful square.'**
  String get chapter_chess_developmentExplanation;

  /// Mini lesson example for chess development
  ///
  /// In en, this message translates to:
  /// **'A knight can move from g1 to f3, helping control the center.'**
  String get chapter_chess_developmentExample;

  /// Mini lesson explanation for chess capture
  ///
  /// In en, this message translates to:
  /// **'A chess piece captures by moving to a square occupied by an opposing piece, following its own movement rules. Pawns capture diagonally.'**
  String get chapter_chess_captureExplanation;

  /// Mini lesson example for chess capture
  ///
  /// In en, this message translates to:
  /// **'A white pawn on e4 can capture a black piece on d5.'**
  String get chapter_chess_captureExample;

  /// Mini lesson explanation for chess check
  ///
  /// In en, this message translates to:
  /// **'A king is in check when an opposing piece attacks its square. The player must respond to the check.'**
  String get chapter_chess_checkExplanation;

  /// Mini lesson example for chess check
  ///
  /// In en, this message translates to:
  /// **'A rook on e2 checks a king on e8 if the squares between them are empty.'**
  String get chapter_chess_checkExample;

  /// Mini lesson explanation for chess evasion
  ///
  /// In en, this message translates to:
  /// **'Escape check by moving the king, capturing the attacker, or blocking its line of attack when possible.'**
  String get chapter_chess_evasionExplanation;

  /// Mini lesson example for chess evasion
  ///
  /// In en, this message translates to:
  /// **'A rook checks along a file. Moving the king to a safe adjacent square escapes the check.'**
  String get chapter_chess_evasionExample;

  /// Mini lesson explanation for damas quiet
  ///
  /// In en, this message translates to:
  /// **'A quiet move goes to an empty diagonal square without a capture. A capture must be played when one is available.'**
  String get chapter_damas_quietExplanation;

  /// Mini lesson example for damas quiet
  ///
  /// In en, this message translates to:
  /// **'With no capture available, a white piece on b3 can move forward to empty a4.'**
  String get chapter_damas_quietExample;

  /// Mini lesson explanation for damas capture
  ///
  /// In en, this message translates to:
  /// **'A regular piece captures forward by jumping over an opposing piece into an empty square. Captures are required, and pieces are removed after the full turn.'**
  String get chapter_damas_captureExplanation;

  /// Mini lesson example for damas capture
  ///
  /// In en, this message translates to:
  /// **'A white piece on b3 can jump over an opponent on c4 to empty d5. If that is the only capture, remove the opponent after the turn.'**
  String get chapter_damas_captureExample;

  /// Mini lesson explanation for damas central
  ///
  /// In en, this message translates to:
  /// **'A piece near the center often has more diagonal routes than one at the edge.'**
  String get chapter_damas_centralExplanation;

  /// Mini lesson example for damas central
  ///
  /// In en, this message translates to:
  /// **'A white piece on d4 can move to empty c5 or e5 when no capture is available.'**
  String get chapter_damas_centralExample;

  /// Mini lesson explanation for damas promotion
  ///
  /// In en, this message translates to:
  /// **'An ordinary piece becomes a king when it reaches the farthest row and ends its turn.'**
  String get chapter_damas_promotionExplanation;

  /// Mini lesson example for damas promotion
  ///
  /// In en, this message translates to:
  /// **'With no capture available, a white piece on b7 moves to empty a8 and becomes a king.'**
  String get chapter_damas_promotionExample;

  /// Mini lesson explanation for math addition
  ///
  /// In en, this message translates to:
  /// **'Addition combines quantities to find a total.'**
  String get chapter_math_additionExplanation;

  /// Mini lesson example for math addition
  ///
  /// In en, this message translates to:
  /// **'Two apples and three apples make 2 + 3 = 5 apples.'**
  String get chapter_math_additionExample;

  /// Mini lesson explanation for math subtraction
  ///
  /// In en, this message translates to:
  /// **'Subtraction finds what remains after taking some away.'**
  String get chapter_math_subtractionExplanation;

  /// Mini lesson example for math subtraction
  ///
  /// In en, this message translates to:
  /// **'Start with 5 apples and take away 2. 5 − 2 = 3.'**
  String get chapter_math_subtractionExample;

  /// Mini lesson explanation for math addition carry
  ///
  /// In en, this message translates to:
  /// **'When a column totals ten or more, write the ones and carry the tens to the next column.'**
  String get chapter_math_addition_carryExplanation;

  /// Mini lesson example for math addition carry
  ///
  /// In en, this message translates to:
  /// **'In 27 + 15, 7 + 5 = 12. Write 2 and carry 1. Then 2 + 1 + 1 = 4, so the answer is 42.'**
  String get chapter_math_addition_carryExample;

  /// Mini lesson explanation for math subtraction borrow
  ///
  /// In en, this message translates to:
  /// **'If a digit is too small to subtract from, regroup one ten as ten ones.'**
  String get chapter_math_subtraction_borrowExplanation;

  /// Mini lesson example for math subtraction borrow
  ///
  /// In en, this message translates to:
  /// **'For 32 − 15, regroup 32 as 2 tens and 12 ones. 12 − 5 = 7 and 2 − 1 = 1, so the answer is 17.'**
  String get chapter_math_subtraction_borrowExample;

  /// Mini lesson explanation for math multiplication
  ///
  /// In en, this message translates to:
  /// **'Multiplication finds the total in equal groups.'**
  String get chapter_math_multiplicationExplanation;

  /// Mini lesson example for math multiplication
  ///
  /// In en, this message translates to:
  /// **'Three groups of 4 stars make 3 × 4 = 12 stars.'**
  String get chapter_math_multiplicationExample;

  /// Mini lesson explanation for math division
  ///
  /// In en, this message translates to:
  /// **'Division can split a total into equal groups.'**
  String get chapter_math_divisionExplanation;

  /// Mini lesson example for math division
  ///
  /// In en, this message translates to:
  /// **'Share 12 stars equally among 3 people. 12 ÷ 3 = 4 stars each.'**
  String get chapter_math_divisionExample;

  /// Mini lesson explanation for english english colors
  ///
  /// In en, this message translates to:
  /// **'Color words name what color something is.'**
  String get chapter_english_english_colorsExplanation;

  /// Mini lesson example for english english colors
  ///
  /// In en, this message translates to:
  /// **'A strawberry is red. If asked its color, answer “red”.'**
  String get chapter_english_english_colorsExample;

  /// Mini lesson explanation for english english animals
  ///
  /// In en, this message translates to:
  /// **'Animal words name different living creatures.'**
  String get chapter_english_english_animalsExplanation;

  /// Mini lesson example for english english animals
  ///
  /// In en, this message translates to:
  /// **'A creature that meows is a cat. Its English name is “cat”.'**
  String get chapter_english_english_animalsExample;

  /// Mini lesson explanation for english english greetings
  ///
  /// In en, this message translates to:
  /// **'A greeting is a friendly way to begin speaking to someone.'**
  String get chapter_english_english_greetingsExplanation;

  /// Mini lesson example for english english greetings
  ///
  /// In en, this message translates to:
  /// **'When you meet a friend, you can say “Hello!”'**
  String get chapter_english_english_greetingsExample;

  /// Mini lesson explanation for english english article
  ///
  /// In en, this message translates to:
  /// **'Use “a” before a consonant sound and “an” before a vowel sound.'**
  String get chapter_english_english_articleExplanation;

  /// Mini lesson example for english english article
  ///
  /// In en, this message translates to:
  /// **'Say “a cat” but “an apple”.'**
  String get chapter_english_english_articleExample;

  /// Mini lesson explanation for english english agreement
  ///
  /// In en, this message translates to:
  /// **'The verb should agree with its subject.'**
  String get chapter_english_english_agreementExplanation;

  /// Mini lesson example for english english agreement
  ///
  /// In en, this message translates to:
  /// **'Say “she walks” but “they walk”.'**
  String get chapter_english_english_agreementExample;

  /// Mini lesson explanation for english english past
  ///
  /// In en, this message translates to:
  /// **'The past tense tells about something that already happened. Many verbs add “-ed”.'**
  String get chapter_english_english_pastExplanation;

  /// Mini lesson example for english english past
  ///
  /// In en, this message translates to:
  /// **'“I play today” becomes “I played yesterday”.'**
  String get chapter_english_english_pastExample;

  /// Mini lesson explanation for english english polite
  ///
  /// In en, this message translates to:
  /// **'Polite requests often use “please” and a question.'**
  String get chapter_english_english_politeExplanation;

  /// Mini lesson example for english english polite
  ///
  /// In en, this message translates to:
  /// **'“Could you pass the pencil, please?” is a polite request.'**
  String get chapter_english_english_politeExample;

  /// Mini lesson explanation for english english price
  ///
  /// In en, this message translates to:
  /// **'Ask “How much?” to learn a price.'**
  String get chapter_english_english_priceExplanation;

  /// Mini lesson example for english english price
  ///
  /// In en, this message translates to:
  /// **'“How much is the book?” “It is five dollars.”'**
  String get chapter_english_english_priceExample;

  /// Mini lesson explanation for logic logic simple shapes
  ///
  /// In en, this message translates to:
  /// **'Shapes can be identified by properties such as their sides and corners.'**
  String get chapter_logic_logic_simple_shapesExplanation;

  /// Mini lesson example for logic logic simple shapes
  ///
  /// In en, this message translates to:
  /// **'A triangle has three sides and three corners.'**
  String get chapter_logic_logic_simple_shapesExample;

  /// Mini lesson explanation for logic logic before after
  ///
  /// In en, this message translates to:
  /// **'Before means earlier in an order. After means later.'**
  String get chapter_logic_logic_before_afterExplanation;

  /// Mini lesson example for logic logic before after
  ///
  /// In en, this message translates to:
  /// **'In 1, 2, 3, the number before 2 is 1 and the number after it is 3.'**
  String get chapter_logic_logic_before_afterExample;

  /// Mini lesson explanation for logic logic simple patterns
  ///
  /// In en, this message translates to:
  /// **'A repeating pattern follows the same sequence again and again.'**
  String get chapter_logic_logic_simple_patternsExplanation;

  /// Mini lesson example for logic logic simple patterns
  ///
  /// In en, this message translates to:
  /// **'In red, blue, red, blue, the next color is red.'**
  String get chapter_logic_logic_simple_patternsExample;

  /// Mini lesson explanation for logic logic letters
  ///
  /// In en, this message translates to:
  /// **'A letter sequence can follow the order of the alphabet.'**
  String get chapter_logic_logic_lettersExplanation;

  /// Mini lesson example for logic logic letters
  ///
  /// In en, this message translates to:
  /// **'A, B, C are consecutive letters, so D comes next.'**
  String get chapter_logic_logic_lettersExample;

  /// Mini lesson explanation for logic logic doubling
  ///
  /// In en, this message translates to:
  /// **'Doubling means multiplying a number by two.'**
  String get chapter_logic_logic_doublingExplanation;

  /// Mini lesson example for logic logic doubling
  ///
  /// In en, this message translates to:
  /// **'Starting at 3 and doubling gives 3, 6, 12, 24.'**
  String get chapter_logic_logic_doublingExample;

  /// Mini lesson explanation for logic logic pattern
  ///
  /// In en, this message translates to:
  /// **'Look for a rule that connects each item to the next.'**
  String get chapter_logic_logic_patternExplanation;

  /// Mini lesson example for logic logic pattern
  ///
  /// In en, this message translates to:
  /// **'In 2, 5, 8, 11, add 3 each time. The next number is 14.'**
  String get chapter_logic_logic_patternExample;

  /// Mini lesson explanation for logic logic conditional
  ///
  /// In en, this message translates to:
  /// **'An “if A, then B” rule says B follows whenever A is true.'**
  String get chapter_logic_logic_conditionalExplanation;

  /// Mini lesson example for logic logic conditional
  ///
  /// In en, this message translates to:
  /// **'If a shape is a square, then it has four sides. This square therefore has four sides.'**
  String get chapter_logic_logic_conditionalExample;

  /// Mini lesson explanation for logic logic converse
  ///
  /// In en, this message translates to:
  /// **'Reversing an “if A, then B” rule makes its converse. The converse may not be true.'**
  String get chapter_logic_logic_converseExplanation;

  /// Mini lesson example for logic logic converse
  ///
  /// In en, this message translates to:
  /// **'All squares have four sides, but a four-sided shape can be a rectangle that is not a square.'**
  String get chapter_logic_logic_converseExample;

  /// Mini lesson explanation for logic logic disjunction
  ///
  /// In en, this message translates to:
  /// **'In logic, “A or B” is true when at least one is true, including when both are true.'**
  String get chapter_logic_logic_disjunctionExplanation;

  /// Mini lesson example for logic logic disjunction
  ///
  /// In en, this message translates to:
  /// **'If a card is red or a circle, a red circle satisfies the rule too.'**
  String get chapter_logic_logic_disjunctionExample;

  /// Mini lesson explanation for geography geography land water
  ///
  /// In en, this message translates to:
  /// **'Land is solid ground. Oceans, lakes and rivers are water.'**
  String get chapter_geography_geography_land_waterExplanation;

  /// Mini lesson example for geography geography land water
  ///
  /// In en, this message translates to:
  /// **'An island is land surrounded by water.'**
  String get chapter_geography_geography_land_waterExample;

  /// Mini lesson explanation for geography geography map pictures
  ///
  /// In en, this message translates to:
  /// **'A map uses symbols to represent real places and features. Check its key to learn their meanings.'**
  String get chapter_geography_geography_map_picturesExplanation;

  /// Mini lesson example for geography geography map pictures
  ///
  /// In en, this message translates to:
  /// **'If the key shows a blue line for a river, a blue line on the map marks a river.'**
  String get chapter_geography_geography_map_picturesExample;

  /// Mini lesson explanation for geography geography near far
  ///
  /// In en, this message translates to:
  /// **'Near means a short distance away. Far means a longer distance away.'**
  String get chapter_geography_geography_near_farExplanation;

  /// Mini lesson example for geography geography near far
  ///
  /// In en, this message translates to:
  /// **'If the park is one block away and the lake is ten blocks away, the park is nearer.'**
  String get chapter_geography_geography_near_farExample;

  /// Mini lesson explanation for geography geography ocean
  ///
  /// In en, this message translates to:
  /// **'Oceans are very large bodies of salt water.'**
  String get chapter_geography_geography_oceanExplanation;

  /// Mini lesson example for geography geography ocean
  ///
  /// In en, this message translates to:
  /// **'The Pacific Ocean lies between Asia and the Americas.'**
  String get chapter_geography_geography_oceanExample;

  /// Mini lesson explanation for geography geography capital
  ///
  /// In en, this message translates to:
  /// **'A capital is a city where a country’s central government is based.'**
  String get chapter_geography_geography_capitalExplanation;

  /// Mini lesson example for geography geography capital
  ///
  /// In en, this message translates to:
  /// **'Madrid is the capital of Spain.'**
  String get chapter_geography_geography_capitalExample;

  /// Mini lesson explanation for geography geography climate
  ///
  /// In en, this message translates to:
  /// **'Climate describes usual weather patterns in a place over many years.'**
  String get chapter_geography_geography_climateExplanation;

  /// Mini lesson example for geography geography climate
  ///
  /// In en, this message translates to:
  /// **'A desert climate is generally dry, with little rainfall over time.'**
  String get chapter_geography_geography_climateExample;

  /// Mini lesson explanation for geography geography scale
  ///
  /// In en, this message translates to:
  /// **'A map scale relates distance on a map to distance in the real world.'**
  String get chapter_geography_geography_scaleExplanation;

  /// Mini lesson example for geography geography scale
  ///
  /// In en, this message translates to:
  /// **'If 1 cm represents 5 km, then 3 cm represents 15 km.'**
  String get chapter_geography_geography_scaleExample;

  /// Mini lesson explanation for geography geography contours
  ///
  /// In en, this message translates to:
  /// **'Contour lines join places at the same elevation. Close lines usually mean a steeper slope.'**
  String get chapter_geography_geography_contoursExplanation;

  /// Mini lesson example for geography geography contours
  ///
  /// In en, this message translates to:
  /// **'Two contour lines close together show a steeper hillside than lines far apart on the same map.'**
  String get chapter_geography_geography_contoursExample;

  /// Mini lesson explanation for geography geography hemisphere
  ///
  /// In en, this message translates to:
  /// **'The equator divides Earth into northern and southern hemispheres.'**
  String get chapter_geography_geography_hemisphereExplanation;

  /// Mini lesson example for geography geography hemisphere
  ///
  /// In en, this message translates to:
  /// **'Spain is north of the equator, in the Northern Hemisphere.'**
  String get chapter_geography_geography_hemisphereExample;

  /// Mini lesson explanation for physics physics push pull
  ///
  /// In en, this message translates to:
  /// **'A push or a pull is a force that can change an object’s motion.'**
  String get chapter_physics_physics_push_pullExplanation;

  /// Mini lesson example for physics physics push pull
  ///
  /// In en, this message translates to:
  /// **'Push a door away to open it, or pull it toward you if it opens that way.'**
  String get chapter_physics_physics_push_pullExample;

  /// Mini lesson explanation for physics physics falling
  ///
  /// In en, this message translates to:
  /// **'Gravity pulls objects toward Earth.'**
  String get chapter_physics_physics_fallingExplanation;

  /// Mini lesson example for physics physics falling
  ///
  /// In en, this message translates to:
  /// **'A dropped ball falls toward the ground.'**
  String get chapter_physics_physics_fallingExample;

  /// Mini lesson explanation for physics physics motion
  ///
  /// In en, this message translates to:
  /// **'Something is moving when its position changes over time compared with a reference point.'**
  String get chapter_physics_physics_motionExplanation;

  /// Mini lesson example for physics physics motion
  ///
  /// In en, this message translates to:
  /// **'A rolling ball changes its position relative to a chair.'**
  String get chapter_physics_physics_motionExample;

  /// Mini lesson explanation for physics physics force unit
  ///
  /// In en, this message translates to:
  /// **'Force is a push or pull measured in newtons, written N.'**
  String get chapter_physics_physics_force_unitExplanation;

  /// Mini lesson example for physics physics force unit
  ///
  /// In en, this message translates to:
  /// **'A scale shows a 5 N pull. That means the force is five newtons.'**
  String get chapter_physics_physics_force_unitExample;

  /// Mini lesson explanation for physics physics speed
  ///
  /// In en, this message translates to:
  /// **'Speed is distance traveled divided by time taken.'**
  String get chapter_physics_physics_speedExplanation;

  /// Mini lesson example for physics physics speed
  ///
  /// In en, this message translates to:
  /// **'Traveling 12 meters in 3 seconds gives a speed of 4 meters per second.'**
  String get chapter_physics_physics_speedExample;

  /// Mini lesson explanation for physics physics inertia
  ///
  /// In en, this message translates to:
  /// **'Inertia is an object’s tendency to resist changes in its motion.'**
  String get chapter_physics_physics_inertiaExplanation;

  /// Mini lesson example for physics physics inertia
  ///
  /// In en, this message translates to:
  /// **'When a moving bus stops suddenly, a passenger keeps moving forward until another force slows them.'**
  String get chapter_physics_physics_inertiaExample;

  /// Mini lesson explanation for physics physics net force
  ///
  /// In en, this message translates to:
  /// **'Net force is the combined effect of all forces, including their directions.'**
  String get chapter_physics_physics_net_forceExplanation;

  /// Mini lesson example for physics physics net force
  ///
  /// In en, this message translates to:
  /// **'A 5 N push right and a 2 N push left give a net force of 3 N right.'**
  String get chapter_physics_physics_net_forceExample;

  /// Mini lesson explanation for physics physics velocity
  ///
  /// In en, this message translates to:
  /// **'Velocity describes speed and direction together.'**
  String get chapter_physics_physics_velocityExplanation;

  /// Mini lesson example for physics physics velocity
  ///
  /// In en, this message translates to:
  /// **'A bicycle moving at 5 meters per second east has a velocity of 5 m/s east.'**
  String get chapter_physics_physics_velocityExample;

  /// Mini lesson explanation for physics physics conduction
  ///
  /// In en, this message translates to:
  /// **'Conduction transfers heat through contact between materials or particles.'**
  String get chapter_physics_physics_conductionExplanation;

  /// Mini lesson example for physics physics conduction
  ///
  /// In en, this message translates to:
  /// **'A metal spoon in hot soup warms as heat travels through the spoon.'**
  String get chapter_physics_physics_conductionExample;

  /// No description provided for @chessGeometryKnight.
  ///
  /// In en, this message translates to:
  /// **'A knight moves two squares in one direction and one perpendicular, and can jump over pieces.'**
  String get chessGeometryKnight;

  /// No description provided for @chessGeometryBishop.
  ///
  /// In en, this message translates to:
  /// **'A bishop moves diagonally and cannot jump over pieces.'**
  String get chessGeometryBishop;

  /// No description provided for @chessGeometryRook.
  ///
  /// In en, this message translates to:
  /// **'A rook moves along a rank or file and cannot jump over pieces.'**
  String get chessGeometryRook;

  /// No description provided for @chessGeometryQueen.
  ///
  /// In en, this message translates to:
  /// **'A queen moves along a rank, file, or diagonal and cannot jump over pieces.'**
  String get chessGeometryQueen;

  /// No description provided for @chessGeometryKing.
  ///
  /// In en, this message translates to:
  /// **'A king moves one square in any direction; castling has additional rules.'**
  String get chessGeometryKing;

  /// No description provided for @chessGeometrySquares.
  ///
  /// In en, this message translates to:
  /// **'From {source}, its geometric destinations on an otherwise empty board are: {destinations}. Occupied squares, check and other rules determine which moves are legal.'**
  String chessGeometrySquares(String source, String destinations);

  /// No description provided for @chessGeometryTargetYes.
  ///
  /// In en, this message translates to:
  /// **'From {source} to {target} matches that movement pattern.'**
  String chessGeometryTargetYes(String source, String target);

  /// No description provided for @chessGeometryTargetNo.
  ///
  /// In en, this message translates to:
  /// **'From {source} to {target} does not match that movement pattern.'**
  String chessGeometryTargetNo(String source, String target);

  /// No description provided for @chessLegalNeedPosition.
  ///
  /// In en, this message translates to:
  /// **'I need the board position and side to move to determine legal moves.'**
  String get chessLegalNeedPosition;

  /// No description provided for @chessLegalWrongPiece.
  ///
  /// In en, this message translates to:
  /// **'The named piece is not on {source}, or it is not that side\'s turn.'**
  String chessLegalWrongPiece(String source);

  /// No description provided for @chessLegalNone.
  ///
  /// In en, this message translates to:
  /// **'There are no legal moves from {source} in this position.'**
  String chessLegalNone(String source);

  /// No description provided for @chessLegalDestinations.
  ///
  /// In en, this message translates to:
  /// **'Legal destinations from {source} in this position: {destinations}.'**
  String chessLegalDestinations(String source, String destinations);

  /// No description provided for @chessLegalTargetYes.
  ///
  /// In en, this message translates to:
  /// **'The move from {source} to {target} is legal in this position.'**
  String chessLegalTargetYes(String source, String target);

  /// No description provided for @chessLegalTargetNo.
  ///
  /// In en, this message translates to:
  /// **'The move from {source} to {target} is not legal in this position.'**
  String chessLegalTargetNo(String source, String target);
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return StringsEn();
    case 'es':
      return StringsEs();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
