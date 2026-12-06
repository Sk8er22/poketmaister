// The Flutter l10n generator emits legacy compatibility delegates.
// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pocketmaister';

  @override
  String get bottomNavigationArticles => 'Articles';

  @override
  String get bottomNavigationBlank => 'Blank';

  @override
  String get dialogAppUpdateTitle => 'Update Available';

  @override
  String get dialogAppUpdateDescription =>
      'A new version of Pocketmaister is available. Please update now.';

  @override
  String get dialogAppUpdateConfirmationButton => 'Update';

  @override
  String get dialogAppUpdateDismissButton => 'Not Now';

  @override
  String get defaultErrorMessage =>
      'Woops something went wrong, please try again later.';

  @override
  String get defaultErrorPageDescription => 'Let\'s help get you back';

  @override
  String get defaultEmptyPageTitle => 'Nothing to see here';

  @override
  String get defaultEmptyPageDescription =>
      'It seems this page has no content...';

  @override
  String get defaultNoInternetPageTitle => 'Whoops!';

  @override
  String get defaultNoInternetPageDescription =>
      'Slow or no internet connection.\nPlease check your internet settings.';

  @override
  String get error => 'Error';

  @override
  String get refresh => 'Refresh';

  @override
  String get back => 'Go Back';

  @override
  String get networkErrorNotFound => 'Not found';

  @override
  String get networkErrorNoInternet =>
      'No Internet Connection\nPlease check your internet settings.';

  @override
  String get networkErrorBadInternet =>
      'Slow or no internet connection\nPlease check your connection and try again.';

  @override
  String get networkErrorServerTimeout =>
      'The server is taking too long to respond.\nPlease try again later.';

  @override
  String get networkErrorBadCertificate =>
      'The server certificate is invalid.\nPlease try again later.';

  @override
  String get loggedOutAlertTitle => 'You have been logged out';

  @override
  String get loggedOutAlertDescription =>
      'Please login again with your credentials';

  @override
  String get alertMessagePushNotificationPermanentlyDenied =>
      'Push notifications disabled. You can always enable them in your device settings.';

  @override
  String get openSettingsButton => 'Open Settings';

  @override
  String get pushNotificationDeeplinkButton => 'View';

  @override
  String get passwordField => 'Password';

  @override
  String get profileLegalLicenses => 'Third Party Notices';

  @override
  String get webViewOpenInNewTabButton => 'Open in a new tab';

  @override
  String get poketmaister => 'Pocketmaister';

  @override
  String get welcomeTitle => 'Your next move starts here';

  @override
  String get welcomeBody => 'Meet Pocketmaister, your tiny guide to big ideas.';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get localNotice => 'Your account stays on this device.';

  @override
  String get invalidCredentials => 'Username or password is incorrect.';

  @override
  String get usernameTaken => 'That username is already taken.';

  @override
  String get invalidInput =>
      'Enter a username and a password of at least 8 characters.';

  @override
  String get storageError => 'Your change could not be saved. Try again.';

  @override
  String get tutorialOneTitle => 'Meet your professors';

  @override
  String get tutorialOneBody =>
      'Pick a professor for board games, math, English, logic, geography, or physics.';

  @override
  String get tutorialTwoTitle => 'Try it, then talk it through';

  @override
  String get tutorialTwoBody =>
      'Make a move or solve a problem. Add a board or exercise to Chat and keep playing there.';

  @override
  String get tutorialThreeTitle => 'Make it yours';

  @override
  String get tutorialThreeBody =>
      'Enable on-device AI to talk with a professor or personalize Home. Your conversations stay on this device.';

  @override
  String get next => 'Next';

  @override
  String get letsPlay => 'Let’s play';

  @override
  String get signOut => 'Sign out';

  @override
  String get useLightTheme => 'Use light theme';

  @override
  String get useDarkTheme => 'Use dark theme';

  @override
  String get studioSettings => 'Settings';

  @override
  String get modelChecking => 'Preparing the on-device model…';

  @override
  String get modelUnchecked => 'The on-device coach is off.';

  @override
  String get modelConnected => 'The on-device coach is ready.';

  @override
  String get modelUnavailable =>
      'The model is unavailable. Check that this device supports on-device AI and has it enabled.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabBoard => 'Board';

  @override
  String get tabChat => 'Chat';

  @override
  String studioGreeting(String name) {
    return 'Hi, $name.';
  }

  @override
  String get studioIntro => 'Choose a tutor to open a practice conversation.';

  @override
  String get openBoard => 'Open board';

  @override
  String get resumeMatch => 'Resume match';

  @override
  String get personalizeHome => 'Home chat';

  @override
  String get personalizeHomeBody =>
      'Ask a question about your subject or personalize your Home.';

  @override
  String get boardTileBody => 'Play a practice game or enter both sides.';

  @override
  String get coachTitle => 'Chess coach';

  @override
  String get coachTileBody => 'Talk through the current position.';

  @override
  String get movesTitle => 'Moves';

  @override
  String get noMoves => 'No moves yet.';

  @override
  String get sideWhite => 'White';

  @override
  String get sideBlack => 'Black';

  @override
  String get pieceKing => 'King';

  @override
  String get pieceQueen => 'Queen';

  @override
  String get pieceRook => 'Rook';

  @override
  String get pieceBishop => 'Bishop';

  @override
  String get pieceKnight => 'Knight';

  @override
  String get piecePawn => 'Pawn';

  @override
  String boardSquare(String square, String side, String piece) {
    return '$square, $side, $piece';
  }

  @override
  String get boardPromote => 'Choose a promotion';

  @override
  String boardWinner(String side) {
    return 'Checkmate. $side wins.';
  }

  @override
  String get boardDraw => 'Draw';

  @override
  String boardCheck(String side) {
    return '$side in check';
  }

  @override
  String boardTurn(String side) {
    return '$side to move';
  }

  @override
  String get boardUndo => 'Undo move';

  @override
  String get boardFlip => 'Flip board';

  @override
  String get boardNew => 'New game';

  @override
  String get newMatchStarted => 'A new match has started.';

  @override
  String get practiceMode => 'Play the practice engine';

  @override
  String get practiceModeBody => 'You play White against a local opponent.';

  @override
  String get twoPlayerMode => 'Play both sides';

  @override
  String get twoPlayerModeBody =>
      'Play together or enter a match for analysis.';

  @override
  String get liveCoach => 'Live coach';

  @override
  String get analysisReady => 'Ask for a hint about the current position.';

  @override
  String get analyzePosition => 'Analyze position';

  @override
  String get reviewMatch => 'Review match';

  @override
  String get reviewMatchPrompt =>
      'Review my match and give me one thing to practice.';

  @override
  String playSuggestion(String move) {
    return 'Play $move';
  }

  @override
  String get matchChatBody =>
      'Ask about the position, add a playable board, or enter a move with /move.';

  @override
  String get addPracticeToChat => 'Add practice to chat';

  @override
  String get homeChatHint => 'Ask a question or change your Home…';

  @override
  String homeNameUpdated(String name) {
    return 'Your app bar now shows $name.';
  }

  @override
  String homeCardsUpdated(String cards) {
    return 'Your Home cards are ordered $cards.';
  }

  @override
  String get homeCardsHidden => 'All Home cards are hidden.';

  @override
  String get homeCoachCard => 'Coach';

  @override
  String get homeAlreadySet => 'Home already matches your request.';

  @override
  String get homeLiveOn => 'Live coaching is on.';

  @override
  String get homeLiveOff => 'Live coaching is off.';

  @override
  String get homeThemeLight => 'Light theme is on.';

  @override
  String get homeThemeDark => 'Dark theme is on.';

  @override
  String get homeThemeSystem => 'Your theme follows the device settings.';

  @override
  String get matchChatHint => 'Ask about the match…';

  @override
  String get exampleName => 'Set my app bar name to Alex';

  @override
  String get exampleReorder => 'Put the moves card first';

  @override
  String get exampleHide => 'Hide the coach card';

  @override
  String get exampleDarkAppearance => 'Use dark mode';

  @override
  String get exampleLightAppearance => 'Use light mode';

  @override
  String get newerAppearance => 'A newer theme choice took priority.';

  @override
  String get exampleNextMove => 'What should I play next?';

  @override
  String get examplePlan => 'What is the plan here?';

  @override
  String get examplePlayMove => '/move e4';

  @override
  String get kingThinking => 'Thinking…';

  @override
  String get chatSend => 'Send message';

  @override
  String get matchOlderPosition => 'This advice is for an earlier step.';

  @override
  String get matchLegalMove => 'That move is legal in this position.';

  @override
  String get matchIllegalMove =>
      'That move isn’t legal. Check the current board and use its move notation.';

  @override
  String get matchMovePlayed => 'Move played.';

  @override
  String get topicChess => 'Chess';

  @override
  String get topicDamas => 'Damas';

  @override
  String get topicMath => 'Basic Math';

  @override
  String get topicEnglish => 'Everyday English';

  @override
  String get topicLogic => 'Logic';

  @override
  String get topicGeography => 'Geography';

  @override
  String get topicPhysics => 'Everyday Physics';

  @override
  String get lessonOpenPractice => 'Start practice';

  @override
  String get lessonPracticeBody =>
      'Answer short questions and learn why each answer works.';

  @override
  String get lessonChatHint => 'Ask about this subject…';

  @override
  String get lessonEnglishExample => 'When do I use much or many?';

  @override
  String get lessonLogicExample =>
      'If the ground is wet, does that prove it rained?';

  @override
  String get lessonGeographyExample => 'What does 20° S mean on a map?';

  @override
  String get lessonPhysicsExample =>
      'Can an object move if the net force is zero?';

  @override
  String get lessonPracticeInChat => 'Open a practice card in this chat.';

  @override
  String get lessonCorrect => 'Correct';

  @override
  String get topicalQuizInstruction =>
      'Complete each statement. The on-device model wrote these statements. Check unfamiliar facts against your course material.';

  @override
  String get lessonIncorrect => 'Not quite';

  @override
  String get lessonNextQuestion => 'Next question';

  @override
  String get lessonRestartPractice => 'Start again';

  @override
  String lessonQuestionProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get lessonNoActivity => 'No questions answered yet.';

  @override
  String lessonActivity(int correct, int total) {
    return '$correct correct out of $total answered';
  }

  @override
  String get tabPractice => 'Practice';

  @override
  String get openDamas => 'Open Damas board';

  @override
  String get openMath => 'Start math practice';

  @override
  String get resumeMath => 'Resume math practice';

  @override
  String get damasTileBody =>
      'Play Spanish draughts against the practice engine or with a friend.';

  @override
  String get mathTileBody =>
      'Practice addition, subtraction, multiplication, and division.';

  @override
  String topicCoach(String topic) {
    return '$topic coach';
  }

  @override
  String get topicCoachTileBody => 'Ask about your current practice.';

  @override
  String get progressTitle => 'Progress';

  @override
  String mathProgress(int solved, int attempts) {
    return 'Solved $solved · Attempts $attempts';
  }

  @override
  String get damasChatBody => 'Ask about the Damas board, captures, or rules.';

  @override
  String get mathChatBody =>
      'Ask for a hint or a worked example for your current problem.';

  @override
  String get damasChatHint => 'Ask about Damas…';

  @override
  String get mathChatHint => 'Ask about this problem…';

  @override
  String get damasExample => 'What captures are available?';

  @override
  String get damasRulesExample => 'How does a dama move?';

  @override
  String get damasUnrecordedMove =>
      'That move isn\'t in the current match record.';

  @override
  String damasRecordedMove(int moveNumber, String path) {
    return 'Move $moveNumber · $path';
  }

  @override
  String damasRecordedCapture(String squares) {
    return 'Captured on $squares.';
  }

  @override
  String get damasRecordedQuiet => 'No pieces were captured.';

  @override
  String damasRecordedLanding(String square) {
    return 'Landed on $square.';
  }

  @override
  String damasCoachQuiet(String square) {
    return 'Move to $square without capturing.';
  }

  @override
  String damasCoachCapture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This move captures $count pieces.',
      one: 'This move captures one piece.',
    );
    return '$_temp0';
  }

  @override
  String get damasCoachPromotion => 'It also promotes your piece to a king.';

  @override
  String damasCoachWin(String side) {
    return '$side wins. The other side has no legal move.';
  }

  @override
  String get mathDivisionByZero => 'Division by zero is undefined.';

  @override
  String get mathExample => 'Give me a hint without the answer.';

  @override
  String get mathExplainExample => 'Show me a similar example.';

  @override
  String get mathHintReady => 'Get a hint for the problem on screen.';

  @override
  String get mathHintTitle => 'Get a hint';

  @override
  String get modelDeviceBody =>
      'The coach runs on this device. You can practice while the system model is unavailable or downloading.';

  @override
  String get modelEnable => 'Enable on-device AI';

  @override
  String get modelAvailable =>
      'The model is available. Enable it to start coaching.';

  @override
  String get modelDownloadRequired =>
      'Connect to the internet to download the model for first use.';

  @override
  String get modelDownloading =>
      'The on-device model is downloading. You can keep practicing.';

  @override
  String get modelDownload => 'Download on-device AI';

  @override
  String get modelRetry => 'Check model status';

  @override
  String get modelAppleDisabled =>
      'Turn on Apple Intelligence in Settings to use the coach.';

  @override
  String get modelAppleWaiting =>
      'Apple Intelligence is preparing its model. Check again when it is ready.';

  @override
  String get modelWebUnavailable =>
      'On-device AI needs a supported desktop version of Chrome and a compatible device.';

  @override
  String get modelConfigurationRequired =>
      'This build needs Firebase app and App Check configuration.';

  @override
  String get modelNotEnabled =>
      'The coach needs an available on-device model. You can keep practicing.';

  @override
  String get modelReplyFailed =>
      'The coach couldn’t answer. Try asking a shorter question.';

  @override
  String get firebaseEmail => 'Email';

  @override
  String get firebaseNotice =>
      'Sign in to your account. Chats and AI replies stay on this device.';

  @override
  String get firebaseInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get firebaseEmailTaken =>
      'An account already uses that email. Sign in or reset your password.';

  @override
  String get firebaseInvalidInput =>
      'Check the email address and password, then try again.';

  @override
  String get firebaseAccessError =>
      'Sign-in service unavailable. Check your connection and try again.';

  @override
  String get firebasePasswordReset => 'Reset password';

  @override
  String get firebaseResetSent =>
      'If an account uses this email, a password reset link will arrive shortly.';

  @override
  String get firebaseGoogle => 'Continue with Google';

  @override
  String get firebaseApple => 'Continue with Apple';

  @override
  String get workbenchPrompt => 'Which choices are you still considering?';

  @override
  String get workbenchInstruction =>
      'Tap a choice to set it aside. Tap again to bring it back. This does not submit an answer.';

  @override
  String get workbenchKept => 'Still considering';

  @override
  String get workbenchAside => 'Set aside';

  @override
  String get lessonReturnQuestions => 'Back to my exercise';

  @override
  String get lessonHideHelp => 'Hide question help';

  @override
  String get lessonExploreQuestion => 'Explore this question';

  @override
  String get lessonExploreFallback =>
      'Look for clues in the question and compare the choices.';

  @override
  String get questionCancelForces =>
      'Slide to cancel equal pushes on both sides.';

  @override
  String get questionTraceMap => 'Trace the route one centimetre at a time.';

  @override
  String get questionTraceJourney =>
      'Move through time to trace the journey at a steady pace.';

  @override
  String get questionExtraExample => 'Try a separate example';

  @override
  String get lessonCheckAnswer => 'Check answer';

  @override
  String get lessonYourAnswer => 'Choose your answer';

  @override
  String get lessonExampleNotice =>
      'Try this example to explore the idea. Its numbers may differ from your question.';

  @override
  String get lessonMoreTools => 'More learning tools';

  @override
  String get lessonDrillTab => 'Questions';

  @override
  String get lessonExploreTab => 'Explore';

  @override
  String get importDeviceProfile => 'Import a previous device profile';

  @override
  String get importProfileInstructions =>
      'Enter the username and password you used on this device to restore your chats and progress.';

  @override
  String get importProfileAction => 'Import profile';

  @override
  String get importProfileDone => 'Your device profile is ready.';

  @override
  String get practiceConversation => 'Coach conversation';

  @override
  String get practiceContinueInChat => 'Continue in chat';

  @override
  String get practiceCoachReady => 'Try the activity or ask a question.';

  @override
  String get lessonWelcome =>
      'Pick an answer and I’ll explain it. Explore the question for help along the way.';

  @override
  String get lessonQuizSelected => 'Back to the quiz';

  @override
  String get lessonExploreSelected => 'Open the lab';

  @override
  String get lessonRoundStarted => 'Start the next quiz';

  @override
  String get lessonRoundComplete => 'Nice work. You finished the round!';

  @override
  String lessonRoundScore(int correct, int total) {
    return '$correct of $total answers correct';
  }

  @override
  String get lessonNewQuiz => 'Start next quiz';

  @override
  String get lessonScoreTitle => 'Quiz complete';

  @override
  String get lessonHintRequest => 'Give me one hint for what I’m working on.';

  @override
  String get lessonActivityChanged =>
      'This reply is about the previous activity.';

  @override
  String get sessionConversation => 'Conversation';

  @override
  String get sessionFocusActivity => 'Focus activity';

  @override
  String get sessionHomeContext => 'Home chat topic';

  @override
  String get sessionAskCoach => 'Ask your professor…';

  @override
  String get sessionOpenChess =>
      'Look at the position and pick a piece to see where it can move. Play a move or ask me what to look for.';

  @override
  String get sessionOpenDamas =>
      'Select a piece and look for a capture. The board highlights the legal routes. Play a move or ask me why a capture is required.';

  @override
  String get sessionOpenMath =>
      'Try the problem on the card. For addition and subtraction, use the number line to count the steps. I’ll check your answer here.';

  @override
  String get sessionOpenEnglish =>
      'Build an English sentence from the chips. Keep the subject, verb and object together, with time at the beginning or end. Tap Check and I’ll explain how it reads.';

  @override
  String get sessionOpenLogic =>
      'Find the rule linking the numbers on the card. Pick what comes next and I’ll explain what fits.';

  @override
  String get sessionOpenGeography =>
      'The route on this map measures 4 cm. Change the scale and see how the real distance changes.';

  @override
  String get sessionOpenPhysics =>
      'This race is 100 metres. Set a speed and start, or step forward one second at a time. We can compare the distance and time as you go.';

  @override
  String get sessionOpenQuiz =>
      'Choose an answer on the card. I’ll explain the reasoning, and you can ask for a hint whenever you need one.';

  @override
  String sessionUndo(String moves) {
    return 'Undid $moves. The board now shows the earlier position.';
  }

  @override
  String get visualMotion => 'Motion track';

  @override
  String get visualForce => 'Forces';

  @override
  String get visualHeat => 'Heat flow';

  @override
  String get visualMapScale => 'Map scale';

  @override
  String get visualLatitude => 'Latitude';

  @override
  String get visualSentence => 'Sentence builder';

  @override
  String get practiceMathInstruction =>
      'Calculate the result and check your answer.';

  @override
  String get practicePatternInstruction =>
      'Find the rule, then choose the next number.';

  @override
  String get visualPattern => 'Pattern puzzle';

  @override
  String get visualNumberLine => 'Number line';

  @override
  String openCoachVisual(String name) {
    return 'Show $name';
  }

  @override
  String get coachHighlightLeftForce => 'Left force arrow';

  @override
  String get coachHighlightRightForce => 'Right force arrow';

  @override
  String get coachHighlightNetForce => 'Net force';

  @override
  String get coachHighlightLeftHeatBlock => 'Left temperature block';

  @override
  String get coachHighlightRightHeatBlock => 'Right temperature block';

  @override
  String get coachHighlightHeatTransfer => 'Heat transfer arrow';

  @override
  String get coachHighlightEquator => 'Equator line';

  @override
  String get coachHighlightLatitudeMarker => 'Latitude point';

  @override
  String coachHighlighted(String name) {
    return 'Highlighted: $name';
  }

  @override
  String chessLiveAfter(String lastMove, String side) {
    return 'After $lastMove, $side is to move.';
  }

  @override
  String chessLiveCheck(String move) {
    return '$move gets the king out of check.';
  }

  @override
  String chessLiveMate(String move) {
    return '$move gives checkmate.';
  }

  @override
  String chessLiveCapture(String move, String square) {
    return 'Consider $move to capture on $square.';
  }

  @override
  String chessLiveCastle(String move) {
    return 'Consider $move to castle and bring the rook into play.';
  }

  @override
  String chessLiveGivesCheck(String move) {
    return 'Consider $move, which gives check.';
  }

  @override
  String chessLiveCenter(String move, String square) {
    return 'Consider $move to occupy the center on $square.';
  }

  @override
  String chessLiveTry(String move, String fromSquare, String toSquare) {
    return 'Consider $move, from $fromSquare to $toSquare. Check what your opponent can do next.';
  }

  @override
  String chessLiveExchange(String playerMove, String opponentMove) {
    return 'You played $playerMove. Your opponent replied with $opponentMove.';
  }

  @override
  String chessLivePromote(String move, String square) {
    return '$move promotes the pawn on $square.';
  }

  @override
  String chessLiveDevelop(String move, String square) {
    return 'Consider $move to develop the piece off the back rank onto $square.';
  }

  @override
  String get tutorNewExercise => 'New exercise';

  @override
  String get tutorNewExerciseReady => 'Your new exercise is ready in Practice.';

  @override
  String get tutorResumeMatch => 'Resume original match';

  @override
  String get labSentenceOrderHint =>
      'Keep the subject, verb and object together. Put the time phrase first or last. Tap a chosen tile to remove it.';

  @override
  String labSentenceVerified(String sentence) {
    return 'Correct. You built “$sentence” with every word in order.';
  }

  @override
  String get englishReasonGoBase =>
      '“Go” lacks the third-person singular ending needed with “she”.';

  @override
  String get englishReasonGoing =>
      '“Going” requires a form of “be” for the continuous tense; the everyday routine uses the present simple.';

  @override
  String get englishReasonWarm =>
      '“Warm” describes a fairly high temperature, rather than the opposite of hot.';

  @override
  String get englishReasonBright =>
      '“Bright” describes light, not temperature.';

  @override
  String get englishReasonArticleA =>
      '“A” precedes a consonant sound; “elephant” starts with a vowel sound.';

  @override
  String get englishReasonArticleThe =>
      '“The” identifies a particular elephant; the exercise asks for the indefinite article.';

  @override
  String get englishReasonArticleSome =>
      '“Some” does not fit the singular countable noun “elephant” here.';

  @override
  String get englishReasonPastPlay =>
      '“Play” is present tense, but “yesterday” locates this completed action in the past.';

  @override
  String get englishReasonFuturePlay =>
      '“Will play” describes the future and conflicts with “yesterday”.';

  @override
  String get englishReasonImperative =>
      'This is a direct command; the question asks for a more polite request.';

  @override
  String get englishReasonBookshop =>
      'A bookshop sells books; the question asks where books are borrowed.';

  @override
  String get englishReasonStationery =>
      'A stationery shop sells writing supplies, rather than lending books.';

  @override
  String get englishReasonMany => '“How many” asks for a count, not a price.';

  @override
  String get englishReasonOld => '“How old” asks about age, not price.';

  @override
  String get englishReasonAgeHave =>
      'English uses a form of “be”, rather than “have”, to state age.';

  @override
  String get englishReasonAgeDo =>
      '“Do” does not express age; English uses a form of “be”.';

  @override
  String get englishReasonPluralIs =>
      '“Is” is singular, while the subject is plural.';

  @override
  String get englishReasonPluralAm =>
      '“Am” goes with “I”, not this plural subject.';

  @override
  String get englishReasonModalCans =>
      'Modal “can” does not take an -s ending with “he”.';

  @override
  String get englishReasonModalTo =>
      'After “can”, use the base verb directly without “to”.';

  @override
  String get englishReasonContinuousEats =>
      '“Eats” is simple present and also does not agree with “we”; “now” calls for the continuous here.';

  @override
  String get englishReasonContinuousIs =>
      '“Is” does not agree with “we”; use “are” with the -ing form.';

  @override
  String get englishReasonComparativeHeavy =>
      '“Than” compares two things, so use a comparative form rather than “heavy”.';

  @override
  String get englishReasonComparativeHeaviest =>
      '“Heaviest” is superlative; “than” compares two things using a comparative.';

  @override
  String get englishReasonSoon =>
      '“Soon” means in a short time, not the opposite of early.';

  @override
  String get englishReasonQuick =>
      '“Quick” describes speed rather than the opposite of early.';

  @override
  String get englishReasonPupil =>
      'A pupil learns from a teacher; the question asks for the person who teaches.';

  @override
  String get englishReasonDriver =>
      'A driver operates a vehicle; the question asks for the person who teaches.';

  @override
  String get englishReasonBakery =>
      'A bakery sells baked goods, not loans of books.';

  @override
  String get englishReasonStation =>
      'A station is a transport location, not a place that lends books.';

  @override
  String get englishReasonOpen =>
      '“Open” describes access, not the opposite of empty.';

  @override
  String get englishReasonSmall =>
      '“Small” describes size, not the opposite of empty.';

  @override
  String get englishReasonDinner =>
      '“Dinner” generally names a later main meal rather than the morning meal.';

  @override
  String get englishReasonSupper =>
      '“Supper” generally names an evening meal rather than the morning meal.';

  @override
  String get englishReasonLoud =>
      '“Loud” is close in meaning to “noisy”, not its opposite.';

  @override
  String get englishReasonBusy =>
      '“Busy” describes activity rather than the opposite of noisy.';

  @override
  String get englishReasonKitten => 'A kitten is a young cat, not a young dog.';

  @override
  String get englishReasonCalf =>
      'A calf is a young cow or other large mammal, not a young dog.';

  @override
  String get lessonTryAgain => 'Try again';

  @override
  String englishWrongAnswer(String selected, String reason, String answer) {
    return 'You chose “$selected”. $reason Choose “$answer” instead.';
  }

  @override
  String labSentenceMisplaced(
    String actual,
    int index,
    String reason,
    String expected,
  ) {
    return '“$actual” is in position $index. $reason Put “$expected” there, then arrange the remaining chunks.';
  }

  @override
  String get labSentenceSubjectReason =>
      'The subject tells us who does the action. Put it before the verb.';

  @override
  String get labSentenceVerbReason =>
      'The verb follows the subject and describes its action.';

  @override
  String get labSentenceObjectReason =>
      'The phrase after the verb completes the action in this sentence.';

  @override
  String get labSentenceTimeReason =>
      'The time phrase can go at the beginning or the end. Keep the verb and its object together.';

  @override
  String labSentenceTryAgain(int index, String chunk) {
    return 'Look at chunk $index, “$chunk”. Check its place relative to the subject and the verb.';
  }

  @override
  String labSequenceVerified(int last, int step, int answer) {
    return 'Correct. Add $step each time: $last + $step = $answer.';
  }

  @override
  String labSequenceTryAgain(int choice, int first, int second) {
    return 'You chose $choice. Compare $first and $second to find the step, then use it on the last number.';
  }

  @override
  String damasAfterMove(String last, String next, String detail) {
    return 'After $last, consider $next. $detail';
  }

  @override
  String mathMarkerMoved(int position) {
    return 'Moved the marker to $position.';
  }

  @override
  String mathMarkerPosition(int position, int start) {
    return 'You are at $position. Compare it with your starting point, $start.';
  }

  @override
  String get tutorChessTactics =>
      'Look for a check or capture. Then ask what your opponent could play in reply.';

  @override
  String get tutorChessOpening =>
      'Pick a move that develops a piece or contests the centre in this position.';

  @override
  String get tutorDamasCapture =>
      'A capture is mandatory here. Find a complete legal capture path.';

  @override
  String get tutorDamasOpening =>
      'Look at the pieces you can move. Pick a square that keeps your pieces working together.';

  @override
  String get mathMarkerLeft => 'left';

  @override
  String get mathMarkerRight => 'right';

  @override
  String mathMarkerGoal(int position, int steps) {
    return 'You reached $position after $steps steps. That landing point is your answer.';
  }

  @override
  String mathMarkerRemaining(int position, int steps, String direction) {
    return 'You are at $position. Move $steps more steps to the $direction.';
  }

  @override
  String mathMarkerOvershot(int position, int steps, String direction) {
    return 'You went past the target at $position. Move $steps steps back to the $direction.';
  }

  @override
  String get labForcesBalancedNext =>
      'Try increasing one force by 1 N. Predict the direction before you move the slider.';

  @override
  String get labHeatBalancedNext =>
      'The blocks are at the same temperature. Warm one block to restart the transfer.';

  @override
  String get labEquatorNext =>
      'Move the marker to either side of the equator and compare the latitude labels.';

  @override
  String labForcesNext(int gap) {
    return 'Increase the weaker force by $gap N to see whether the arrows balance.';
  }

  @override
  String labHeatNext(int gap) {
    return 'The blocks differ by $gap °C. Transfer one step and check whether that gap shrinks.';
  }

  @override
  String labMapNext(String scale) {
    return 'Each centimetre currently represents $scale km. Increase the scale and predict what happens to the same route.';
  }

  @override
  String labLatitudeNext(int degrees) {
    return 'The marker is $degrees° from the equator. Move it toward 0° and watch the hemisphere label.';
  }

  @override
  String labMotionNext(String speed) {
    return 'At $speed m/s, predict how much farther the cart will travel in one more second.';
  }

  @override
  String mathRetryHigher(int answer, String expression) {
    return '$answer is too low. Try $expression again with a larger result.';
  }

  @override
  String mathRetryLower(int answer, String expression) {
    return '$answer is too high. Try $expression again with a smaller result.';
  }

  @override
  String get exerciseModelNeeded =>
      'A new exercise needs the on-device tutor. Check the model status, then select New exercise again.';

  @override
  String get exerciseGenerationFailed =>
      'The tutor couldn’t create a fresh, usable exercise. Select New exercise to try again, or ask for a specific topic in chat.';

  @override
  String get exerciseTimedOut =>
      'The local tutor ran out of time. Your exercise is saved on screen. Select New exercise to try again.';

  @override
  String get exerciseGenerating => 'Creating your exercise…';

  @override
  String get boardPracticeCapture => 'Capture an opposing piece.';

  @override
  String get boardPracticeCheck => 'Give check to the opposing king.';

  @override
  String get boardPracticeDevelopment =>
      'Develop a knight or bishop from its starting rank.';

  @override
  String get boardPracticeEvasion => 'Get your king out of check.';

  @override
  String get boardPracticeQuiet => 'Play a move without capturing.';

  @override
  String get boardPracticeCentral =>
      'Play a non-capturing move to the central area (files c–f, ranks 3–6).';

  @override
  String get boardPracticePromotion => 'Promote a piece.';

  @override
  String boardPracticeMet(String move) {
    return '$move meets the goal.';
  }

  @override
  String boardPracticeMissed(String move, String target) {
    return '$move is legal, but does not meet the goal. For example, $target does.';
  }

  @override
  String exerciseBoardGoal(String target) {
    return 'For this exercise, play $target.';
  }

  @override
  String exerciseTargetMatched(String move) {
    return 'You played $move and met the exercise goal.';
  }

  @override
  String exerciseTargetMissed(String move, String target) {
    return 'You played $move. The exercise asked for $target.';
  }

  @override
  String labSentenceMissingArticle(String phrase) {
    return 'Add the missing article: $phrase.';
  }

  @override
  String get labSentenceQuestionHint =>
      'Place the auxiliary before the subject and verb. The time phrase can go first or last.';

  @override
  String get labSentenceQuestionAuxiliaryHint =>
      'Place the auxiliary before the subject. A time phrase may come first.';

  @override
  String get labSentenceQuestionSubjectHint =>
      'Put the subject after the auxiliary verb.';

  @override
  String get labSentenceQuestionVerbObjectHint =>
      'Put the verb and its object after the subject.';

  @override
  String get labSentenceQuestionTimeHint =>
      'Place the time phrase at the beginning or end of the question.';

  @override
  String labSequenceGenericCorrect(int answer) {
    return 'Correct: the next number is $answer.';
  }

  @override
  String labSequenceGenericRetry(int choice) {
    return '$choice does not follow the pattern. Try again.';
  }

  @override
  String get grammarQuizStructurePrompt =>
      'Which sentence uses the correct verb phrase?';

  @override
  String get grammarTargetPast => 'affirmative simple past';

  @override
  String get grammarTargetPresent => 'affirmative simple present';

  @override
  String get grammarTimeYesterday => 'The day before today';

  @override
  String get grammarTimeLastWeek => 'The previous week';

  @override
  String get grammarTimeToday => 'On this day';

  @override
  String get grammarTimeNow => 'At this moment';

  @override
  String get grammarTimeEveryDay => 'Each day';

  @override
  String get grammarTimeEveryMorning => 'Each morning';

  @override
  String get grammarTimeTomorrow => 'The day after today';

  @override
  String get grammarTimeNextWeek => 'The following week';

  @override
  String grammarQuizMeaningPrompt(String sentence) {
    return 'Read the sentence. When does it describe the action? $sentence';
  }

  @override
  String grammarQuizMeaningCorrect(String meaning) {
    return 'Correct. The time phrase means $meaning.';
  }

  @override
  String grammarQuizMeaningWrong(String choice, String meaning) {
    return 'That means $choice. Here the time phrase means $meaning.';
  }

  @override
  String get grammarAskHint => 'Give me a hint';

  @override
  String grammarQuizMeaningHint(String time) {
    return 'Look at the time phrase: $time.';
  }

  @override
  String grammarQuizGapHint(String subject) {
    return 'Check the subject “$subject” and the requested form.';
  }

  @override
  String get grammarQuizTransformHint =>
      'Keep the action and subject; change the verb to the requested form.';

  @override
  String get grammarTargetPastNegative => 'past negative';

  @override
  String get grammarTargetPresentNegative => 'present negative';

  @override
  String get grammarTargetPastProgressive => 'past progressive';

  @override
  String get grammarTargetPresentProgressive => 'present progressive';

  @override
  String get grammarTargetModal => 'a sentence with can';

  @override
  String get grammarTargetFuture => 'future with will';

  @override
  String grammarQuizGapPrompt(String target, String sentence) {
    return 'Complete the sentence using $target: $sentence';
  }

  @override
  String grammarQuizTransformPrompt(
    String sentence,
    String target,
    String time,
  ) {
    return 'Rewrite “$sentence” using $target and the time phrase “$time”.';
  }

  @override
  String grammarQuizChoiceCorrect(String verb) {
    return 'Correct: use “$verb” for the requested form.';
  }

  @override
  String grammarQuizChoiceWrong(String choice, String verb) {
    return '“$choice” does not use the requested form. Use “$verb”.';
  }

  @override
  String grammarQuizStructureCorrect(String verb) {
    return 'The correct verb phrase is “$verb”.';
  }

  @override
  String get grammarQuizPrompt =>
      'Which sentence uses the correct present-tense verb for its subject?';

  @override
  String get grammarQuizPastPrompt =>
      'Which sentence uses the correct past-tense verb for its subject?';

  @override
  String get grammarQuizTimePrompt =>
      'Which sentence is grammatical and places the time phrase correctly?';

  @override
  String get grammarQuizCorrect => 'The verb agrees with the subject.';

  @override
  String grammarQuizWrong(String verb, String subject) {
    return 'Use “$verb” with “$subject” for this sentence.';
  }

  @override
  String get grammarQuizMissingVerb => 'This sentence needs a finite verb.';

  @override
  String get grammarQuizTimeCorrect =>
      'This position for the time phrase is correct.';

  @override
  String articleQuizIndefinitePrompt(String sentence) {
    return 'Choose the indefinite article to complete the sentence. $sentence';
  }

  @override
  String articleQuizDefinitePrompt(String sentence) {
    return 'Complete the second sentence about the same item. $sentence';
  }

  @override
  String articleQuizZeroPrompt(String sentence) {
    return 'Complete the general statement. $sentence';
  }

  @override
  String articleVowelReason(String noun) {
    return 'Use “an” before the vowel sound in “$noun”.';
  }

  @override
  String articleConsonantReason(String noun) {
    return 'Use “a” before the consonant sound in “$noun”.';
  }

  @override
  String articleDefiniteReason(String noun) {
    return 'Use “the” because “$noun” refers to the same one mentioned earlier.';
  }

  @override
  String articleZeroReason(String noun) {
    return 'Use no article when “$noun” refers to the substance in general.';
  }

  @override
  String get articleNoArticle => 'No article';

  @override
  String subjectQuizNumericFeedback(
    String choice,
    String answer,
    String reason,
  ) {
    return 'You chose $choice. The correct answer is $answer: $reason';
  }

  @override
  String subjectQuizSpeedReason(String distance, String b, String answer) {
    return 'average speed is distance divided by time ($distance ÷ $b = $answer).';
  }

  @override
  String subjectQuizDistanceReason(String a, String b, String answer) {
    return 'distance is speed multiplied by time ($a × $b = $answer).';
  }

  @override
  String subjectQuizForceReason(String sum, String b, String answer) {
    return 'opposite forces subtract ($sum − $b = $answer).';
  }

  @override
  String subjectQuizScaleReason(String a, String b, String answer) {
    return '1 cm represents $b km at this scale, so $a cm represents $answer km.';
  }

  @override
  String subjectQuizPatternReason(String b, String third, String answer) {
    return 'add $b to $third, giving $answer.';
  }

  @override
  String get subjectQuiz_physics_speed0 =>
      'A cyclist covers @distance@ km in @b@ hours. What is the average speed?';

  @override
  String get subjectQuiz_physics_speed1 =>
      'A train travels @distance@ km in @b@ hours. Find its average speed.';

  @override
  String get subjectQuiz_physics_speed2 =>
      'A boat covers @distance@ km over @b@ hours. How many kilometres per hour on average?';

  @override
  String get subjectQuiz_physics_distance0 =>
      'A runner maintains @a@ m/s for @b@ s. How far do they travel?';

  @override
  String get subjectQuiz_physics_distance1 =>
      'A cart moves at @a@ m/s for @b@ s. Find the distance travelled.';

  @override
  String get subjectQuiz_physics_distance2 =>
      'A swimmer moves at @a@ m/s for @b@ s. What distance is covered?';

  @override
  String get subjectQuiz_physics_force0 =>
      'A cart is pushed right with @sum@ N and left with @b@ N. What is the net force to the right?';

  @override
  String get subjectQuiz_physics_force1 =>
      'A box experiences @sum@ N east and @b@ N west. What is the net force east?';

  @override
  String get subjectQuiz_physics_force2 =>
      'Two horizontal forces push a sled right: @sum@ N and @b@ N. What is their combined force right?';

  @override
  String get subjectQuiz_geography_scale0 =>
      'A map scale is 1:@scale@. Two villages are @a@ cm apart on the map. What is the real distance in km?';

  @override
  String get subjectQuiz_geography_scale1 =>
      'On a 1:@scale@ map, a trail measures @a@ cm. What distance does it represent in km?';

  @override
  String get subjectQuiz_geography_scale2 =>
      'A map at 1:@scale@ shows two landmarks @a@ cm apart. Find their real distance in km.';

  @override
  String get subjectQuiz_logic_pattern0 =>
      'Each term increases by @b@. What follows @a@, @sum@, @third@?';

  @override
  String get subjectQuiz_logic_pattern1 =>
      'Continue this pattern, adding @b@ each time: @a@, @sum@, @third@, …';

  @override
  String get subjectQuiz_logic_pattern2 =>
      'A sequence starts @a@, @sum@, @third@. If the same increase continues, what comes next?';

  @override
  String get subjectQuiz_geography_direction0 =>
      'A town is east of the lake. Where is the lake relative to the town? | West | East | North | The reverse of east is west. | East describes the town from the lake; reverse it to west. | North is perpendicular to east, not its reverse.';

  @override
  String get subjectQuiz_geography_direction1 =>
      'A station is north of the park. Where is the park relative to the station? | South | North | East | The reverse of north is south. | North describes the station from the park; reverse it to south. | East is perpendicular to north, not its reverse.';

  @override
  String get subjectQuiz_geography_direction2 =>
      'A beach is west of the hotel. Where is the hotel relative to the beach? | East | West | South | The reverse of west is east. | West describes the beach from the hotel; reverse it to east. | South is perpendicular to west, not its reverse.';

  @override
  String get subjectQuiz_geography_hemisphere0 =>
      'A location is at @a@° S latitude. Which hemisphere contains it? | Southern | Northern | On the equator | S means south of the equator. | S means south, not north. | The equator is 0° latitude, not @a@° S.';

  @override
  String get subjectQuiz_geography_hemisphere1 =>
      'A location is at @b@° N latitude. Which hemisphere contains it? | Northern | Southern | On the equator | N means north of the equator. | N means north, not south. | The equator is 0° latitude, not @b@° N.';

  @override
  String get subjectQuiz_geography_hemisphere2 =>
      'A place lies at @sum@° S latitude. Where is it? | South of the equator | North of the equator | On the equator | S means south of the equator. | S denotes south, not north. | The equator is 0° latitude, not @sum@° S.';

  @override
  String get subjectQuiz_logic_conditional0 =>
      'If the score is at least @a@, a student passes. A student scores @sum@. What must follow? | The student passes. | The student fails. | The score is below @a@. | @sum@ is at least @a@, so the stated condition guarantees a pass. | A score of @sum@ meets the stated pass condition. | @sum@ is greater than @a@.';

  @override
  String get subjectQuiz_logic_conditional1 =>
      'If a tank has at least @a@ litres, a light turns on. It contains @sum@ litres. What must follow? | The light is on. | The light is off. | The tank has less than @a@ litres. | @sum@ litres meets the stated condition, so the light is on. | @sum@ litres meets the condition for the light to turn on. | @sum@ is greater than @a@.';

  @override
  String get subjectQuiz_logic_conditional2 =>
      'If at least @a@ tickets sell, the show runs. The organisers sell @sum@ tickets. What must follow? | The show runs. | The show is cancelled. | Fewer than @a@ tickets sell. | @sum@ is at least @a@, so the stated rule guarantees the show runs. | The stated threshold is met. | @sum@ is greater than @a@.';

  @override
  String get subjectQuiz_logic_converse0 =>
      'If a score is at least @a@, a student passes. A student passes. Must the score be at least @a@? | Not necessarily | Yes, always | The score must be below @a@ | The stated rule does not rule out a pass with a lower score. | The rule does not say a lower score cannot pass. | A score of @sum@ meets the rule and could pass.';

  @override
  String get subjectQuiz_logic_converse1 =>
      'If a tank has at least @a@ litres, its light is on. The light is on. Must it contain at least @a@ litres? | Not necessarily | Yes, always | It must contain less than @a@ litres | The light could be on for another reason at a lower level. | The rule does not exclude other reasons for the light. | A level of @sum@ litres also satisfies the stated rule.';

  @override
  String get subjectQuiz_logic_converse2 =>
      'If at least @a@ tickets sell, a show runs. The show runs. Must at least @a@ tickets have sold? | Not necessarily | Yes, always | Fewer than @a@ must have sold | The show might run even if fewer tickets sold. | The rule does not exclude running with fewer tickets. | The show can also run after @sum@ tickets sell.';

  @override
  String subjectQuizDirection0(String direction, String degrees) {
    return 'A walker faces $direction and turns $degrees° clockwise. Which direction are they facing?';
  }

  @override
  String subjectQuizDirection1(String direction, String degrees) {
    return 'A boat initially heads $direction. After a $degrees° clockwise turn, which direction does it head?';
  }

  @override
  String subjectQuizDirection2(String direction, String degrees) {
    return 'A compass arrow points $direction. Rotate it $degrees° clockwise. Where does it point?';
  }

  @override
  String subjectQuizDirectionFeedback(
    String degrees,
    String start,
    String answer,
    String choice,
    String verdict,
  ) {
    return 'A $degrees° clockwise turn from $start ends at $answer. $choice is $verdict.';
  }

  @override
  String get subjectQuizDirectionCorrect => 'correct';

  @override
  String get subjectQuizDirectionWrong => 'not the resulting direction';

  @override
  String get subjectQuizNorth => 'north';

  @override
  String get subjectQuizEast => 'east';

  @override
  String get subjectQuizSouth => 'south';

  @override
  String get subjectQuizWest => 'west';

  @override
  String subjectQuizForceSameReason(String sum, String b, String answer) {
    return 'forces in the same direction add ($sum + $b = $answer).';
  }

  @override
  String patternDescCorrect(int step, int last, int answer) {
    return 'Correct. Subtract $step each time: $last − $step = $answer.';
  }

  @override
  String patternDescRetry(int choice, int step, int last) {
    return 'You chose $choice. Subtract $step each time; apply that to $last and try again.';
  }

  @override
  String patternGeoCorrect(int ratio, int last, int answer) {
    return 'Correct. Multiply by $ratio each time: $last × $ratio = $answer.';
  }

  @override
  String patternGeoRetry(int choice, int ratio, int last) {
    return 'You chose $choice. Multiply by $ratio each time; apply that to $last and try again.';
  }

  @override
  String patternAltCorrect(String first, String second, int last, int answer) {
    return 'Correct. The changes alternate between $first and $second; apply $second to $last to get $answer.';
  }

  @override
  String patternAltRetry(int choice, String first, String second, int last) {
    return 'You chose $choice. The changes alternate between $first and $second; apply $second to $last and try again.';
  }

  @override
  String mathRetryInverse(int choice, String check, int expected) {
    return 'You chose $choice. Check: $check should equal $expected. Try again.';
  }

  @override
  String mathRetryZeroProduct(int choice) {
    return 'You chose $choice. Check what happens when you multiply by zero, then try again.';
  }

  @override
  String get englishPastQuestionInstruction =>
      'Ask what someone did yesterday.';

  @override
  String get englishPoliteRequestInstruction => 'Make a polite request.';

  @override
  String get labPredictMap =>
      'Predict: after changing the scale, will the real distance increase, decrease or stay the same?';

  @override
  String get labPredictForce =>
      'Predict: after changing the forces, which way will the net force point?';

  @override
  String get labIncrease => 'Increase';

  @override
  String get labDecrease => 'Decrease';

  @override
  String get labSame => 'Stay the same';

  @override
  String get labLeft => 'Left';

  @override
  String get labRight => 'Right';

  @override
  String get labBalanced => 'Balanced';

  @override
  String get labPredictionCorrect => 'Your prediction matched the result.';

  @override
  String get labPredictionIncorrect =>
      'Your prediction did not match the result.';

  @override
  String get labPredictionPending =>
      'Now change a control to test your prediction.';

  @override
  String labWrongTransition(String actual, String expected) {
    return 'The last transition is $actual; the rule requires $expected.';
  }

  @override
  String get moveChangeEmpty =>
      'Play a move first, then I can explain what changed.';

  @override
  String moveChangeMoved(String fromSquare, String toSquare) {
    return 'Your move went from $fromSquare to $toSquare.';
  }

  @override
  String moveChangeCapture(String square) {
    return 'It captured a piece on $square.';
  }

  @override
  String moveChangePromotion(String square) {
    return 'It promoted on $square.';
  }

  @override
  String moveChangeCastle(String fromSquare, String toSquare) {
    return 'The rook also moved from $fromSquare to $toSquare.';
  }

  @override
  String get moveChangeCheck => 'That move gave check.';

  @override
  String moveChangeReply(String move) {
    return 'The opponent then played $move.';
  }

  @override
  String get practiceSolvedWithHelp =>
      'You solved this one with help. Try a fresh example of the same skill.';

  @override
  String get practiceIndependentReview =>
      'You solved a fresh example independently.';

  @override
  String get practiceRevisitOpening =>
      'Let’s revisit an earlier example of this skill.';

  @override
  String get practiceReviewMistake => 'Practise this mistake';

  @override
  String get englishCorrectionDidBaseReason =>
      'After did, use the base form of the verb. For example, ask “Did she go?”';

  @override
  String get englishCorrectionPastReason =>
      'Use the past form for an action completed yesterday or last week.';

  @override
  String practiceCurrentQuestion(String prompt) {
    return 'Here’s your current question. $prompt';
  }

  @override
  String get practiceReviewOpening =>
      'Try this one on your own. It uses the skill you just practised.';

  @override
  String topicQuizTitle(String topic, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$topic · $_temp0';
  }

  @override
  String topicQuizNeedsModel(String topic) {
    return 'Enable on-device AI to create a quiz about $topic, then repeat your request.';
  }

  @override
  String topicQuizFailed(String topic) {
    return 'I couldn’t put together a new quiz about $topic from this response. Try a narrower topic.';
  }

  @override
  String get practiceUnsupported =>
      'I can discuss that topic in chat. Choose a supported practice skill for an exercise I can check.';

  @override
  String practiceHintAdd(int left, int right) {
    return 'Start at $left and count forward $right. What number do you reach?';
  }

  @override
  String practiceHintSubtract(int left, int right) {
    return 'Start at $left and count back $right.';
  }

  @override
  String practiceHintMultiply(int left, int right) {
    return 'Think of $left groups of $right. Add the groups together.';
  }

  @override
  String practiceHintDivide(int right, int left) {
    return 'How many groups of $right fit into $left?';
  }

  @override
  String patternRuleSubtract(int amount) {
    return 'Subtract $amount each time.';
  }

  @override
  String get patternRuleUnverified =>
      'I can’t verify a constant step, whole-number multiplier, or repeating pair of steps across those terms. What rule is the exercise asking you to use?';

  @override
  String get logicLetterPatternHint =>
      'Count how many alphabet positions separate each pair of letters. Apply that jump to the final letter.';

  @override
  String practiceHintPattern(int first, int second) {
    return 'Compare $first with $second and look at the next jump. Does the same operation repeat or alternate?';
  }

  @override
  String get practiceHintCombinedForces =>
      'Check the direction of each push. Forces in the same direction add. Opposing forces subtract.';

  @override
  String get practiceHintForce =>
      'Compare the two force arrows. Which is longer, or are they equal?';

  @override
  String get practiceHintScale =>
      'Read how many kilometres one centimetre represents. Multiply that by the route length on the map.';

  @override
  String get practiceHintSpeed =>
      'Speed is distance divided by elapsed time. Keep the distance and time units consistent.';

  @override
  String get practiceHintDistance =>
      'Distance is speed multiplied by elapsed time. Match the units before multiplying.';

  @override
  String get practiceHintDirection =>
      'Trace the turn one quarter-turn at a time on a compass.';

  @override
  String get practiceHintHemisphere =>
      'Check which side of zero the coordinate falls on and which axis it measures.';

  @override
  String get practiceHintConditional =>
      'Identify the condition first. Which conclusion does the rule guarantee when that condition holds?';

  @override
  String get practiceHintConverse =>
      'Consider whether a different condition could also produce the same result.';

  @override
  String practiceHintBoard(String goal) {
    return 'Look for a legal move that meets this goal: $goal';
  }

  @override
  String netForcePrompt(int left, int right) {
    return 'Opposing forces act on an object: ← $left N | $right N →. What is the net force?';
  }

  @override
  String netForceLeft(int value) {
    return '$value N left';
  }

  @override
  String netForceRight(int value) {
    return '$value N right';
  }

  @override
  String get netForceZero => '0 N (balanced)';

  @override
  String netForceFeedback(String chosen, int left, int right, String actual) {
    return 'You chose $chosen. Opposing forces subtract: $left N left and $right N right give $actual.';
  }

  @override
  String patternRuleAlternating(String first, String second) {
    return 'Rule: alternate $first, then $second.';
  }

  @override
  String patternRuleArithmetic(String step) {
    return 'Rule: change by $step each time.';
  }

  @override
  String patternRuleGeometric(int ratio) {
    return 'Rule: multiply by $ratio each time.';
  }

  @override
  String get stockReview_logic_disjunction =>
      'A card is red or blue. It is not blue. What follows? | It is red | It is green | Its color is unknown | Only red and blue are possible, so excluding blue leaves red. | The switch is either on or off. It is not on. What follows? | It is off | It is broken | It must be on | The stated alternatives are on and off; excluding on leaves off.';

  @override
  String get stockReview_logic_letters =>
      'Continue the alphabet pattern: B, D, F, H, … | J | I | K | Skip one letter each time. | Continue the alphabet pattern: C, E, G, I, … | K | J | L | Each term is two alphabet positions after the previous one.';

  @override
  String get stockReview_logic_doubling =>
      'Continue the same rule: 5, 10, 20, 40, … | 80 | 60 | 50 | Each term is twice the previous term. | Continue the same rule: 4, 8, 16, 32, … | 64 | 48 | 40 | Each term is multiplied by two.';

  @override
  String get stockReview_logic_shape =>
      'How many sides does a quadrilateral have? | Four | Three | Five | A quadrilateral is defined as a four-sided polygon. | How many sides does a pentagon have? | Five | Four | Six | A pentagon is defined as a five-sided polygon.';

  @override
  String get stockReview_logic_order =>
      'Mia arrived before Leo, and Leo before Ava. Who arrived last? | Ava | Mia | Leo | The stated order is Mia, Leo, Ava. | A is taller than B, and B is taller than C. Who is shortest? | C | A | B | The order from tallest to shortest is A, B, C.';

  @override
  String get stockReview_geography_ocean =>
      'Which ocean lies between Asia and the Americas? | Pacific Ocean | Indian Ocean | Arctic Ocean | The Pacific Ocean lies between Asia and the Americas. | Which ocean borders the eastern coast of Africa? | Indian Ocean | Arctic Ocean | Southern Ocean | The Indian Ocean borders eastern Africa.';

  @override
  String get stockReview_geography_capital =>
      'Which city is the capital of France? | Paris | Lyon | Marseille | Paris is the capital of France. | Which city is the capital of Italy? | Rome | Milan | Naples | Rome is the capital of Italy.';

  @override
  String get stockReview_geography_continent =>
      'On which continent is the Gobi Desert? | Asia | Africa | Europe | The Gobi Desert is in Asia. | On which continent is the Atacama Desert? | South America | Africa | Europe | The Atacama Desert is in South America.';

  @override
  String get stockReview_geography_contours =>
      'On a contour map, widely spaced contour lines generally indicate what? | A gentle slope | A steep slope | A river boundary | A small elevation change over a long horizontal distance indicates a gentle slope. | On a contour map, a steep slope usually has what? | Closely spaced contour lines | Widely spaced contour lines | No contour lines | Close contours show elevation changing quickly over horizontal distance.';

  @override
  String get stockReview_geography_climate =>
      'Which describes climate? | The region usually has cold winters | Snow is falling right now | It rained yesterday | Climate describes typical conditions over a long period. | Which is a weather observation? | It is windy this afternoon | The region has dry summers on average | Winters are typically mild | Weather describes conditions at a particular time.';

  @override
  String get stockReview_physics_gravity =>
      'What causes an unsupported apple to fall toward Earth? | Gravity | Magnetism | Sound | Earth’s gravitational attraction pulls the apple toward Earth. | What holds the Moon in orbit around Earth? | Gravity | Friction | Sound | Earth’s gravity provides the attraction needed for the Moon’s orbit.';

  @override
  String get stockReview_physics_force_unit =>
      'Which quantity is measured in newtons? | Force | Time | Temperature | The newton is the SI unit of force. | A push is measured as 3 N. What does N measure? | Force | Power | Distance | N stands for newtons, the SI unit of force.';

  @override
  String get stockReview_physics_elastic =>
      'What energy is stored in a compressed spring? | Elastic potential energy | Sound energy | Nuclear energy | A compressed spring stores elastic potential energy. | What energy does a stretched elastic band store? | Elastic potential energy | Nuclear energy | Sound energy | Stretching an elastic band stores elastic potential energy.';

  @override
  String get stockReview_physics_velocity =>
      'A car turns while its speed stays constant. What changes? | Its velocity direction | Its mass | Its speed | Velocity includes direction; turning changes it even when speed stays constant. | A runner moves at the same speed around a bend. What changes? | Direction of velocity | Mass | Speed | Velocity changes when direction changes, even at constant speed.';

  @override
  String get stockReview_physics_conduction =>
      'A metal pan handle and a wooden handle are equally hot. Which normally transfers heat to your hand faster? | The metal handle | The wooden handle | Both necessarily transfer heat equally fast | Metal generally conducts heat faster than wood. | Why does a metal surface feel colder than a wooden surface at the same temperature below skin temperature? | Metal draws heat from your hand faster | Metal must be at a lower temperature | Wood generates heat | Metal generally conducts heat away from skin faster.';

  @override
  String get stockReview_physics_inertia =>
      'An object moves in a straight line at constant velocity. What is its net force? | Zero | A force in the direction of motion | A force opposite the motion | Constant velocity means zero acceleration, hence zero net force. | A puck slides with zero net force. How does its velocity change? | It stays constant | It must slow down | It must speed up | Zero net force means zero acceleration, so velocity remains constant.';

  @override
  String get stockReview_english_agreement =>
      'Complete the habitual action: She ___ to work every day. | walks | walk | walking | Use walks with she when talking about a daily habit. | Complete the habitual action: He ___ breakfast at seven every morning. | eats | eat | eating | Use eats with he when talking about a daily habit.';

  @override
  String get stockReview_english_opposites =>
      'Which word is the opposite of “large”? | Small | Huge | Wide | Small is the opposite of large. | Which word is the opposite of “early”? | Late | Soon | Quick | Late is the opposite of early.';

  @override
  String get stockReview_english_article =>
      'Choose the indefinite article: “I saw ___ orange.” | an | a | the | Use an before the vowel sound in orange. | Choose the indefinite article: “She found ___ book.” | a | an | the | Use a before the consonant sound in book.';

  @override
  String get stockReview_english_past =>
      'Complete the finished action: “Yesterday, we ___ football.” | played | play | will play | Played is the past form and yesterday marks a finished past time. | Complete the finished action: “Last week, she ___ her friend.” | visited | visits | will visit | Visited is the past form and last week marks a finished past time.';

  @override
  String get stockReview_english_polite =>
      'Which is the most polite request for a pen? | Could I borrow a pen, please? | Give me a pen now. | Pen. Now. | Could I borrow …, please? is a polite request. | Which is the most polite request for help? | Could you help me, please? | Help me now. | You. Help. | Could you …, please? is a polite request.';

  @override
  String get stockReview_english_library =>
      'Where can you usually borrow a book and return it later? | A library | A bookshop | A bakery | Libraries lend books; bookshops usually sell them. | Which place usually sells books rather than lending them? | A bookshop | A library | A swimming pool | Bookshops sell books; libraries lend them.';

  @override
  String get stockReview_english_price =>
      'Which question asks the price of a ticket? | How much is the ticket? | How old is the ticket? | Where is the ticket? | How much asks for the price. | Which question asks the price of a bag? | How much does the bag cost? | How old is the bag? | Where is the bag? | How much does it cost asks for the price.';

  @override
  String get stockReview_english_age =>
      'Complete: “She ___ ten years old.” | is | has | does | English uses the verb be to express age: she is ten. | Complete: “They ___ nine years old.” | are | have | do | English uses the verb be to express age: they are nine.';

  @override
  String nounPluralPrompt(String noun) {
    return 'What is the plural of “$noun”?';
  }

  @override
  String nounPluralFeedback(String noun, String plural) {
    return 'The plural of “$noun” is “$plural”.';
  }

  @override
  String get starTrailTitle => 'My star trail';

  @override
  String starTrailCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get starTrailHomeAction => 'Open my star trail';

  @override
  String get starTrailEarned => 'Star earned!';

  @override
  String get starTrailBadgeEarned => 'Badge earned!';

  @override
  String get starTrailChooseSubject => 'Choose a subject';

  @override
  String get starTrailJourney => 'Your journey';

  @override
  String get starTrailIntro =>
      'Solve a new challenge to light a star. Hints are welcome!';

  @override
  String starTrailNextBadge(int count) {
    return 'Next badge at $count stars';
  }

  @override
  String get starTrailComplete => 'Amazing! You reached every badge!';

  @override
  String starTrailBadge(int count) {
    return 'Badge at $count stars';
  }

  @override
  String get starTrailBadgeUnlocked => 'Earned';

  @override
  String get starTrailBadgeLocked => 'Not yet earned';

  @override
  String get starTrailPlay => 'Keep practicing';

  @override
  String get starTrailStargazer => 'Stargazer';

  @override
  String get starTrailMoonWalker => 'Moon Walker';

  @override
  String get starTrailStarCaptain => 'Star Captain';

  @override
  String starTrailStop(int number, String status) {
    return 'Star $number: $status';
  }

  @override
  String get trailSkill_development => 'Move a knight or bishop';

  @override
  String get trailSkill_capture => 'Capture a piece';

  @override
  String get trailSkill_check => 'Put the king in check';

  @override
  String get trailSkill_evasion => 'Escape check';

  @override
  String get trailSkill_quiet => 'Make a move without capturing';

  @override
  String get trailSkill_central => 'Move towards the center';

  @override
  String get trailSkill_promotion => 'Promote a piece';

  @override
  String get trailSkill_addition => 'Put two groups together';

  @override
  String get trailSkill_subtraction => 'Take away';

  @override
  String get trailSkill_multiplication => 'Multiply groups';

  @override
  String get trailSkill_division => 'Divide into groups';

  @override
  String get trailSkill_addition_carry => 'Add with carrying';

  @override
  String get trailSkill_subtraction_borrow => 'Subtract with borrowing';

  @override
  String get trailSkill_english_opposites => 'Spot opposite words';

  @override
  String get trailSkill_english_article => 'Choose a or an';

  @override
  String get trailSkill_english_agreement => 'Choose the right verb';

  @override
  String get trailSkill_english_past => 'Talk about the past';

  @override
  String get trailSkill_english_polite => 'Choose a polite request';

  @override
  String get trailSkill_english_price => 'Ask about a price';

  @override
  String get trailSkill_logic_shape => 'Count sides of shapes';

  @override
  String get trailSkill_logic_order => 'Work out the order';

  @override
  String get trailSkill_logic_letters => 'Continue a letter pattern';

  @override
  String get trailSkill_logic_doubling => 'Double the number';

  @override
  String get trailSkill_logic_pattern => 'Continue a number pattern';

  @override
  String get trailSkill_logic_conditional => 'Follow an if-then rule';

  @override
  String get trailSkill_logic_converse => 'Check what a rule proves';

  @override
  String get trailSkill_logic_disjunction => 'Choose between two options';

  @override
  String get trailSkill_geography_continent => 'Find a desert’s continent';

  @override
  String get trailSkill_geography_ocean => 'Find the right ocean';

  @override
  String get trailSkill_geography_direction => 'Find the opposite direction';

  @override
  String get trailSkill_geography_capital => 'Find the capital city';

  @override
  String get trailSkill_geography_climate => 'Tell climate from weather';

  @override
  String get trailSkill_geography_scale => 'Work out distance on a map';

  @override
  String get trailSkill_geography_contours => 'Read a contour map';

  @override
  String get trailSkill_geography_hemisphere => 'Find the hemisphere';

  @override
  String get trailSkill_physics_gravity => 'Explore gravity';

  @override
  String get trailSkill_physics_elastic => 'Explore energy in springs';

  @override
  String get trailSkill_physics_force => 'Work out combined forces';

  @override
  String get trailSkill_physics_force_unit => 'Measure force in newtons';

  @override
  String get trailSkill_physics_speed => 'Work out average speed';

  @override
  String get trailSkill_physics_inertia => 'Explore motion and force';

  @override
  String get trailSkill_physics_net_force => 'Work out net force';

  @override
  String get trailSkill_physics_velocity => 'Explore speed and direction';

  @override
  String get trailSkill_physics_conduction => 'Explore how heat travels';

  @override
  String get skillTrailTitle => 'Your skill trail';

  @override
  String get skillTrailChooseAge => 'Choose your age group';

  @override
  String get skillTrailAgeEarly => 'Ages 4–6';

  @override
  String get skillTrailAgeMiddle => 'Ages 7–9';

  @override
  String get skillTrailAgeOlder => 'Ages 10–12';

  @override
  String get skillTrailChooseAgeHint =>
      'Choose an age group to see your skills. You can change it anytime.';

  @override
  String get skillTrailAllSubjects => 'Your subjects';

  @override
  String get skillTrailNoSkills => 'Coming soon';

  @override
  String skillTrailProgress(int learned, int total) {
    return '$learned of $total learned';
  }

  @override
  String get skillTrailEmptyBand =>
      'Skills for this age group are coming soon.';

  @override
  String get skillTrailBandComplete => 'You learned every skill on this path!';

  @override
  String get skillTrailLearningNow => 'Learning now';

  @override
  String get skillTrailNext => 'Next';

  @override
  String get skillTrailLearned => 'Learned';

  @override
  String get skillTrailNoneLearned => 'Your learned skills will appear here.';

  @override
  String skillTrailExamples(int count) {
    return '$count of 2 examples solved';
  }

  @override
  String trailGoalOpening(String skill) {
    return 'Let’s $skill.';
  }

  @override
  String get trailSkill_logic_simple_shapes => 'Find simple shapes';

  @override
  String get stockReview_logic_simple_shapes =>
      'Which shape is round? | Circle | Square | Triangle | A circle is round. | Which shape has three sides? | 🔺 Triangle | ⚪ Circle | 🟦 Square | A triangle has three sides. | Which shape has four equal sides? | Square | Circle | Triangle | A square has four equal sides.';

  @override
  String get trailSkill_logic_before_after => 'Find what comes next';

  @override
  String get stockReview_logic_before_after =>
      'What comes after 1? | 2 | 3 | 4 | Two comes after one. | What comes before 3? | 2 | 4 | 5 | Two comes before three. | What comes after A? | B | C | D | B comes after A.';

  @override
  String get trailSkill_logic_simple_patterns => 'Continue a simple pattern';

  @override
  String get stockReview_logic_simple_patterns =>
      'What comes next: 🔴 🔵 🔴 🔵 …? | 🔴 | 🔵 | 🟢 | Red and blue take turns. | What comes next: ⭐ 🌙 ⭐ 🌙 …? | ⭐ | 🌙 | ☀️ | Star and moon take turns. | What comes next: 🐱 🐶 🐱 🐶 …? | 🐱 | 🐶 | 🐰 | Cat and dog take turns.';

  @override
  String get trailSkill_geography_land_water => 'Spot land and water';

  @override
  String get stockReview_geography_land_water =>
      'Which is water? | Ocean | Mountain | Field | An ocean is a large body of water. | Which is land? | Mountain | Ocean | Lake | A mountain is on land. | Which place holds water? | Lake | Hill | Forest | A lake is water surrounded by land.';

  @override
  String get trailSkill_geography_map_pictures => 'Read a picture map';

  @override
  String get stockReview_geography_map_pictures =>
      'On a map, 🌳 means a tree. What does 🌳 show? | Tree | House | River | The map says 🌳 means a tree. | On a map, 🏠 means a house. What does 🏠 show? | House | Tree | Lake | The map says 🏠 means a house. | On a map, ⭐ means a playground. What does ⭐ show? | Playground | School | Shop | The map says ⭐ means a playground.';

  @override
  String get trailSkill_geography_near_far => 'Compare near and far';

  @override
  String get stockReview_geography_near_far =>
      'A tree is next to you. A hill is far away. What is nearer? | Tree | Hill | Both are equally near | The tree is next to you. | A shop is across the street. A lake is far away. What is farther? | Lake | Shop | Both are equally far | The lake is far away. | A ball is at your feet. A house is far away. What is nearer? | Ball | House | Both are equally near | The ball is at your feet.';

  @override
  String get trailSkill_physics_push_pull => 'Spot pushes and pulls';

  @override
  String get stockReview_physics_push_pull =>
      'You move a toy car away with your hand. Push or pull? | Push | Pull | Neither | You push the car away. | A wagon rolls toward you as you tug its rope. Push or pull? | Pull | Push | Neither | You pull the wagon towards you. | You press a door with your hands. It opens away from you. Push or pull? | Push | Pull | Neither | You push the door away.';

  @override
  String get trailSkill_physics_falling => 'See what falls';

  @override
  String get stockReview_physics_falling =>
      'You let go of a ball. Where does it go? | Down | Up | Sideways only | The ball falls towards the ground. | A leaf falls from a tree. Where does it go? | Down | Up | Into space | The leaf falls towards the ground. | A toy drops from a table. Where does it go? | Down | Up | Through the ceiling | The toy falls towards the ground.';

  @override
  String get trailSkill_physics_motion => 'Explore bouncing and rolling';

  @override
  String get stockReview_physics_motion =>
      'What can a round ball do on the floor? | Roll | Grow wings | Turn into a tree | A round ball can roll. | A bouncy ball hits the floor. What can it do? | Bounce up | Fly to the Moon | Turn into water | A bouncy ball can bounce back up. | What can a toy car with wheels do on the floor? | Roll | Grow leaves | Melt into juice | Its wheels can roll on the floor.';

  @override
  String get trailSkill_english_colors => 'Name colors in English';

  @override
  String get stockReview_english_colors =>
      'Which word names this color: 🔴? | Red | Blue | Green | Red is the English word for this color. | Which word names this color: 🔵? | Blue | Red | Green | Blue is the English word for this color. | Which word names this color: 🟢? | Green | Red | Blue | Green is the English word for this color.';

  @override
  String get trailSkill_english_animals => 'Name animals in English';

  @override
  String get stockReview_english_animals =>
      'Which word names this animal: 🐱? | Cat | Dog | Fish | Cat is the English word for this animal. | Which word names this animal: 🐶? | Dog | Cat | Fish | Dog is the English word for this animal. | Which word names this animal: 🐟? | Fish | Cat | Dog | Fish is the English word for this animal.';

  @override
  String get trailSkill_english_greetings => 'Choose English greetings';

  @override
  String get stockReview_english_greetings =>
      'What can you say to greet someone? | Hello | Goodbye | Night | Hello is a greeting. | What can you say when leaving? | Goodbye | Hello | Morning | Goodbye is a way to say you are leaving. | What can you say to greet someone in the morning? | Good morning | Good night | Goodbye | Good morning is a morning greeting.';

  @override
  String trailMasteredNext(String skill, String next) {
    return 'You learned to $skill! Next, let’s $next.';
  }

  @override
  String trailMasteredComplete(String skill) {
    return 'You learned to $skill! You finished this path.';
  }

  @override
  String get trailSkillClue => 'Look closely at each choice.';

  @override
  String get trailHint_english_colors =>
      'Think of the color named in each choice.';

  @override
  String get trailHint_english_animals =>
      'Think about what kind of animal the question describes.';

  @override
  String get trailHint_english_greetings =>
      'Think about what you say when you meet someone.';

  @override
  String get trailHint_english_article =>
      'Listen to the first sound of the word after the gap.';

  @override
  String get trailHint_english_agreement =>
      'Look at who does the action, then compare the verb endings.';

  @override
  String get trailHint_english_past =>
      'Look for a word that tells you when the action happened.';

  @override
  String get trailHint_english_polite =>
      'Look for a request that sounds kind and respectful.';

  @override
  String get trailHint_english_price =>
      'Find the question that asks about money.';

  @override
  String get trailHint_logic_simple_shapes =>
      'Look at the shape and count its sides or corners.';

  @override
  String get trailHint_logic_before_after =>
      'Put the items in the order described, one at a time.';

  @override
  String get trailHint_logic_simple_patterns =>
      'Look at what repeats, then continue the same order.';

  @override
  String get trailHint_logic_letters =>
      'Look at how many alphabet positions separate the letters.';

  @override
  String get trailHint_logic_doubling =>
      'Compare each number with the one before it.';

  @override
  String get trailHint_logic_pattern =>
      'Compare neighboring terms to find a repeating rule.';

  @override
  String get trailHint_logic_conditional =>
      'Find the condition and what follows from it.';

  @override
  String get trailHint_logic_converse =>
      'Check which part is the condition and which part follows.';

  @override
  String get trailHint_logic_disjunction =>
      'List the possible choices, then eliminate the one ruled out.';

  @override
  String get trailHint_geography_land_water =>
      'Think about whether the place is dry land or covered by water.';

  @override
  String get trailHint_geography_map_pictures =>
      'Look at the picture and consider what it represents on a map.';

  @override
  String get trailHint_geography_near_far =>
      'Compare the distances from the starting place.';

  @override
  String get trailHint_geography_ocean =>
      'Picture the places named on a world map.';

  @override
  String get trailHint_geography_capital =>
      'Think about which city is the country’s seat of government.';

  @override
  String get trailHint_geography_climate =>
      'Think about whether the question describes a long period or one day.';

  @override
  String get trailHint_geography_scale =>
      'Use the map scale to connect map distance with real distance.';

  @override
  String get trailHint_geography_contours =>
      'Compare how close together the contour lines are.';

  @override
  String get trailHint_geography_hemisphere =>
      'Find the equator and consider which side the place is on.';

  @override
  String get trailHint_physics_push_pull =>
      'Think about whether the force moves the object away or toward you.';

  @override
  String get trailHint_physics_falling =>
      'Think about what happens when an object is not held up.';

  @override
  String get trailHint_physics_motion =>
      'Look for a change in where the object is.';

  @override
  String get trailHint_physics_force_unit =>
      'Look for the quantity being measured, not its number.';

  @override
  String get trailHint_physics_speed =>
      'Compare the distance traveled with the time taken.';

  @override
  String get trailHint_physics_inertia =>
      'Think about whether the motion changes when the net force is zero.';

  @override
  String get trailHint_physics_net_force =>
      'Consider the direction and size of each force.';

  @override
  String get trailHint_physics_velocity =>
      'Think about direction as well as speed.';

  @override
  String get trailHint_physics_conduction =>
      'Compare how quickly heat travels through the materials.';

  @override
  String get homeSyllabusTitle => 'My syllabus';

  @override
  String subjectSyllabusTitle(String subject) {
    return '$subject syllabus';
  }

  @override
  String get syllabusPreview =>
      'Preview for ages 4–6. Choose your age group for your own path.';

  @override
  String get syllabusPreviewShort => 'Preview for ages 4–6';

  @override
  String get syllabusViewSubject => 'Choose a syllabus';

  @override
  String get syllabusStartPractice => 'Practice this subject';

  @override
  String get syllabusComplete => 'You learned every skill on this path!';

  @override
  String syllabusCurrentSummary(String current) {
    return 'Now: $current';
  }

  @override
  String syllabusCurrentNextSummary(String current, String next) {
    return 'Now: $current · Next: $next';
  }

  @override
  String get syllabusEarned => 'You learned this!';

  @override
  String get syllabusCurrent => 'Learning now';

  @override
  String get syllabusUpcoming => 'Coming up';

  @override
  String get syllabusExercise => 'Exercise';

  @override
  String syllabusExerciseDone(String exercise, int number) {
    return 'Exercise $number done: $exercise';
  }

  @override
  String syllabusPracticeNext(int number) {
    return 'Exercise $number: Practice next';
  }

  @override
  String syllabusExerciseUpcoming(int number) {
    return 'Exercise $number: Coming up';
  }

  @override
  String get homeContinueTitle => 'Your next lesson';

  @override
  String get homeSubjectsTitle => 'Choose a subject';

  @override
  String get homeContinuePractice => 'Continue practice';

  @override
  String homeLessonTutor(String subject, String professor) {
    return '$subject with $professor';
  }

  @override
  String pathStepPosition(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String pathAnswerRetry(String skill) {
    return 'Keep practicing how to $skill.';
  }

  @override
  String pathAnswerFirst(String skill) {
    return 'You showed you can $skill. Solve one more example to learn this skill.';
  }

  @override
  String pathAnswerReview(String skill) {
    return 'You’ve already used this example to practice how to $skill.';
  }

  @override
  String get chapterTitle => 'Mini lesson';

  @override
  String get chapterExample => 'Worked example';

  @override
  String get chapterContinue => 'Try another example';

  @override
  String get chapterRead => 'Read mini lesson';

  @override
  String get chapter_chess_developmentExplanation =>
      'Develop a piece by moving it from its starting square to a useful square.';

  @override
  String get chapter_chess_developmentExample =>
      'A knight can move from g1 to f3, helping control the center.';

  @override
  String get chapter_chess_captureExplanation =>
      'A chess piece captures by moving to a square occupied by an opposing piece, following its own movement rules. Pawns capture diagonally.';

  @override
  String get chapter_chess_captureExample =>
      'A white pawn on e4 can capture a black piece on d5.';

  @override
  String get chapter_chess_checkExplanation =>
      'A king is in check when an opposing piece attacks its square. The player must respond to the check.';

  @override
  String get chapter_chess_checkExample =>
      'A rook on e2 checks a king on e8 if the squares between them are empty.';

  @override
  String get chapter_chess_evasionExplanation =>
      'Escape check by moving the king, capturing the attacker, or blocking its line of attack when possible.';

  @override
  String get chapter_chess_evasionExample =>
      'A rook checks along a file. Moving the king to a safe adjacent square escapes the check.';

  @override
  String get chapter_damas_quietExplanation =>
      'A quiet move goes to an empty diagonal square without a capture. A capture must be played when one is available.';

  @override
  String get chapter_damas_quietExample =>
      'With no capture available, a white piece on b3 can move forward to empty a4.';

  @override
  String get chapter_damas_captureExplanation =>
      'A regular piece captures forward by jumping over an opposing piece into an empty square. Captures are required, and pieces are removed after the full turn.';

  @override
  String get chapter_damas_captureExample =>
      'A white piece on b3 can jump over an opponent on c4 to empty d5. If that is the only capture, remove the opponent after the turn.';

  @override
  String get chapter_damas_centralExplanation =>
      'A piece near the center often has more diagonal routes than one at the edge.';

  @override
  String get chapter_damas_centralExample =>
      'A white piece on d4 can move to empty c5 or e5 when no capture is available.';

  @override
  String get chapter_damas_promotionExplanation =>
      'An ordinary piece becomes a king when it reaches the farthest row and ends its turn.';

  @override
  String get chapter_damas_promotionExample =>
      'With no capture available, a white piece on b7 moves to empty a8 and becomes a king.';

  @override
  String get chapter_math_additionExplanation =>
      'Addition combines quantities to find a total.';

  @override
  String get chapter_math_additionExample =>
      'Two apples and three apples make 2 + 3 = 5 apples.';

  @override
  String get chapter_math_subtractionExplanation =>
      'Subtraction finds what remains after taking some away.';

  @override
  String get chapter_math_subtractionExample =>
      'Start with 5 apples and take away 2. 5 − 2 = 3.';

  @override
  String get chapter_math_addition_carryExplanation =>
      'When a column totals ten or more, write the ones and carry the tens to the next column.';

  @override
  String get chapter_math_addition_carryExample =>
      'In 27 + 15, 7 + 5 = 12. Write 2 and carry 1. Then 2 + 1 + 1 = 4, so the answer is 42.';

  @override
  String get chapter_math_subtraction_borrowExplanation =>
      'If a digit is too small to subtract from, regroup one ten as ten ones.';

  @override
  String get chapter_math_subtraction_borrowExample =>
      'For 32 − 15, regroup 32 as 2 tens and 12 ones. 12 − 5 = 7 and 2 − 1 = 1, so the answer is 17.';

  @override
  String get chapter_math_multiplicationExplanation =>
      'Multiplication finds the total in equal groups.';

  @override
  String get chapter_math_multiplicationExample =>
      'Three groups of 4 stars make 3 × 4 = 12 stars.';

  @override
  String get chapter_math_divisionExplanation =>
      'Division can split a total into equal groups.';

  @override
  String get chapter_math_divisionExample =>
      'Share 12 stars equally among 3 people. 12 ÷ 3 = 4 stars each.';

  @override
  String get chapter_english_english_colorsExplanation =>
      'Color words name what color something is.';

  @override
  String get chapter_english_english_colorsExample =>
      'A strawberry is red. If asked its color, answer “red”.';

  @override
  String get chapter_english_english_animalsExplanation =>
      'Animal words name different living creatures.';

  @override
  String get chapter_english_english_animalsExample =>
      'A creature that meows is a cat. Its English name is “cat”.';

  @override
  String get chapter_english_english_greetingsExplanation =>
      'A greeting is a friendly way to begin speaking to someone.';

  @override
  String get chapter_english_english_greetingsExample =>
      'When you meet a friend, you can say “Hello!”';

  @override
  String get chapter_english_english_articleExplanation =>
      'Use “a” before a consonant sound and “an” before a vowel sound.';

  @override
  String get chapter_english_english_articleExample =>
      'Say “a cat” but “an apple”.';

  @override
  String get chapter_english_english_agreementExplanation =>
      'The verb should agree with its subject.';

  @override
  String get chapter_english_english_agreementExample =>
      'Say “she walks” but “they walk”.';

  @override
  String get chapter_english_english_pastExplanation =>
      'The past tense tells about something that already happened. Many verbs add “-ed”.';

  @override
  String get chapter_english_english_pastExample =>
      '“I play today” becomes “I played yesterday”.';

  @override
  String get chapter_english_english_politeExplanation =>
      'Polite requests often use “please” and a question.';

  @override
  String get chapter_english_english_politeExample =>
      '“Could you pass the pencil, please?” is a polite request.';

  @override
  String get chapter_english_english_priceExplanation =>
      'Ask “How much?” to learn a price.';

  @override
  String get chapter_english_english_priceExample =>
      '“How much is the book?” “It is five dollars.”';

  @override
  String get chapter_logic_logic_simple_shapesExplanation =>
      'Shapes can be identified by properties such as their sides and corners.';

  @override
  String get chapter_logic_logic_simple_shapesExample =>
      'A triangle has three sides and three corners.';

  @override
  String get chapter_logic_logic_before_afterExplanation =>
      'Before means earlier in an order. After means later.';

  @override
  String get chapter_logic_logic_before_afterExample =>
      'In 1, 2, 3, the number before 2 is 1 and the number after it is 3.';

  @override
  String get chapter_logic_logic_simple_patternsExplanation =>
      'A repeating pattern follows the same sequence again and again.';

  @override
  String get chapter_logic_logic_simple_patternsExample =>
      'In red, blue, red, blue, the next color is red.';

  @override
  String get chapter_logic_logic_lettersExplanation =>
      'A letter sequence can follow the order of the alphabet.';

  @override
  String get chapter_logic_logic_lettersExample =>
      'A, B, C are consecutive letters, so D comes next.';

  @override
  String get chapter_logic_logic_doublingExplanation =>
      'Doubling means multiplying a number by two.';

  @override
  String get chapter_logic_logic_doublingExample =>
      'Starting at 3 and doubling gives 3, 6, 12, 24.';

  @override
  String get chapter_logic_logic_patternExplanation =>
      'Look for a rule that connects each item to the next.';

  @override
  String get chapter_logic_logic_patternExample =>
      'In 2, 5, 8, 11, add 3 each time. The next number is 14.';

  @override
  String get chapter_logic_logic_conditionalExplanation =>
      'An “if A, then B” rule says B follows whenever A is true.';

  @override
  String get chapter_logic_logic_conditionalExample =>
      'If a shape is a square, then it has four sides. This square therefore has four sides.';

  @override
  String get chapter_logic_logic_converseExplanation =>
      'Reversing an “if A, then B” rule makes its converse. The converse may not be true.';

  @override
  String get chapter_logic_logic_converseExample =>
      'All squares have four sides, but a four-sided shape can be a rectangle that is not a square.';

  @override
  String get chapter_logic_logic_disjunctionExplanation =>
      'In logic, “A or B” is true when at least one is true, including when both are true.';

  @override
  String get chapter_logic_logic_disjunctionExample =>
      'If a card is red or a circle, a red circle satisfies the rule too.';

  @override
  String get chapter_geography_geography_land_waterExplanation =>
      'Land is solid ground. Oceans, lakes and rivers are water.';

  @override
  String get chapter_geography_geography_land_waterExample =>
      'An island is land surrounded by water.';

  @override
  String get chapter_geography_geography_map_picturesExplanation =>
      'A map uses symbols to represent real places and features. Check its key to learn their meanings.';

  @override
  String get chapter_geography_geography_map_picturesExample =>
      'If the key shows a blue line for a river, a blue line on the map marks a river.';

  @override
  String get chapter_geography_geography_near_farExplanation =>
      'Near means a short distance away. Far means a longer distance away.';

  @override
  String get chapter_geography_geography_near_farExample =>
      'If the park is one block away and the lake is ten blocks away, the park is nearer.';

  @override
  String get chapter_geography_geography_oceanExplanation =>
      'Oceans are very large bodies of salt water.';

  @override
  String get chapter_geography_geography_oceanExample =>
      'The Pacific Ocean lies between Asia and the Americas.';

  @override
  String get chapter_geography_geography_capitalExplanation =>
      'A capital is a city where a country’s central government is based.';

  @override
  String get chapter_geography_geography_capitalExample =>
      'Madrid is the capital of Spain.';

  @override
  String get chapter_geography_geography_climateExplanation =>
      'Climate describes usual weather patterns in a place over many years.';

  @override
  String get chapter_geography_geography_climateExample =>
      'A desert climate is generally dry, with little rainfall over time.';

  @override
  String get chapter_geography_geography_scaleExplanation =>
      'A map scale relates distance on a map to distance in the real world.';

  @override
  String get chapter_geography_geography_scaleExample =>
      'If 1 cm represents 5 km, then 3 cm represents 15 km.';

  @override
  String get chapter_geography_geography_contoursExplanation =>
      'Contour lines join places at the same elevation. Close lines usually mean a steeper slope.';

  @override
  String get chapter_geography_geography_contoursExample =>
      'Two contour lines close together show a steeper hillside than lines far apart on the same map.';

  @override
  String get chapter_geography_geography_hemisphereExplanation =>
      'The equator divides Earth into northern and southern hemispheres.';

  @override
  String get chapter_geography_geography_hemisphereExample =>
      'Spain is north of the equator, in the Northern Hemisphere.';

  @override
  String get chapter_physics_physics_push_pullExplanation =>
      'A push or a pull is a force that can change an object’s motion.';

  @override
  String get chapter_physics_physics_push_pullExample =>
      'Push a door away to open it, or pull it toward you if it opens that way.';

  @override
  String get chapter_physics_physics_fallingExplanation =>
      'Gravity pulls objects toward Earth.';

  @override
  String get chapter_physics_physics_fallingExample =>
      'A dropped ball falls toward the ground.';

  @override
  String get chapter_physics_physics_motionExplanation =>
      'Something is moving when its position changes over time compared with a reference point.';

  @override
  String get chapter_physics_physics_motionExample =>
      'A rolling ball changes its position relative to a chair.';

  @override
  String get chapter_physics_physics_force_unitExplanation =>
      'Force is a push or pull measured in newtons, written N.';

  @override
  String get chapter_physics_physics_force_unitExample =>
      'A scale shows a 5 N pull. That means the force is five newtons.';

  @override
  String get chapter_physics_physics_speedExplanation =>
      'Speed is distance traveled divided by time taken.';

  @override
  String get chapter_physics_physics_speedExample =>
      'Traveling 12 meters in 3 seconds gives a speed of 4 meters per second.';

  @override
  String get chapter_physics_physics_inertiaExplanation =>
      'Inertia is an object’s tendency to resist changes in its motion.';

  @override
  String get chapter_physics_physics_inertiaExample =>
      'When a moving bus stops suddenly, a passenger keeps moving forward until another force slows them.';

  @override
  String get chapter_physics_physics_net_forceExplanation =>
      'Net force is the combined effect of all forces, including their directions.';

  @override
  String get chapter_physics_physics_net_forceExample =>
      'A 5 N push right and a 2 N push left give a net force of 3 N right.';

  @override
  String get chapter_physics_physics_velocityExplanation =>
      'Velocity describes speed and direction together.';

  @override
  String get chapter_physics_physics_velocityExample =>
      'A bicycle moving at 5 meters per second east has a velocity of 5 m/s east.';

  @override
  String get chapter_physics_physics_conductionExplanation =>
      'Conduction transfers heat through contact between materials or particles.';

  @override
  String get chapter_physics_physics_conductionExample =>
      'A metal spoon in hot soup warms as heat travels through the spoon.';

  @override
  String get chessGeometryKnight =>
      'A knight moves two squares in one direction and one perpendicular, and can jump over pieces.';

  @override
  String get chessGeometryBishop =>
      'A bishop moves diagonally and cannot jump over pieces.';

  @override
  String get chessGeometryRook =>
      'A rook moves along a rank or file and cannot jump over pieces.';

  @override
  String get chessGeometryQueen =>
      'A queen moves along a rank, file, or diagonal and cannot jump over pieces.';

  @override
  String get chessGeometryKing =>
      'A king moves one square in any direction; castling has additional rules.';

  @override
  String chessGeometrySquares(String source, String destinations) {
    return 'From $source, its geometric destinations on an otherwise empty board are: $destinations. Occupied squares, check and other rules determine which moves are legal.';
  }

  @override
  String chessGeometryTargetYes(String source, String target) {
    return 'From $source to $target matches that movement pattern.';
  }

  @override
  String chessGeometryTargetNo(String source, String target) {
    return 'From $source to $target does not match that movement pattern.';
  }

  @override
  String get chessLegalNeedPosition =>
      'I need the board position and side to move to determine legal moves.';

  @override
  String chessLegalWrongPiece(String source) {
    return 'The named piece is not on $source, or it is not that side\'s turn.';
  }

  @override
  String chessLegalNone(String source) {
    return 'There are no legal moves from $source in this position.';
  }

  @override
  String chessLegalDestinations(String source, String destinations) {
    return 'Legal destinations from $source in this position: $destinations.';
  }

  @override
  String chessLegalTargetYes(String source, String target) {
    return 'The move from $source to $target is legal in this position.';
  }

  @override
  String chessLegalTargetNo(String source, String target) {
    return 'The move from $source to $target is not legal in this position.';
  }
}
