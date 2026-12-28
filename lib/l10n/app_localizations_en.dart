// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Gujarat Safar';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboarding1Title => 'Rediscover Gujarat';

  @override
  String get onboarding1Body =>
      'The traditions, crafts and stories of every corner, in one place.';

  @override
  String get onboarding2Title => 'Meet the people behind the craft';

  @override
  String get onboarding2Body =>
      'Behind every tradition is an artisan and a family. Hear their stories.';

  @override
  String get onboarding3Title => 'Begin your Gujarat journey';

  @override
  String get onboarding3Body =>
      'Save places, watch stories and build a map of your own journey.';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navJourney => 'Yatra';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get comingSoonBody => 'This section is coming soon.';

  @override
  String get commonLoading => 'Loading';

  @override
  String get homeGreeting => 'Hello';

  @override
  String get homeHeadline => 'Rediscover Gujarat';

  @override
  String get homeSearchHint => 'Search crafts, artisans or places';

  @override
  String get homeExploreTitle => 'Explore Gujarat';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeSectionStories => 'Featured story';

  @override
  String get homeSectionCrafts => 'Featured craft';

  @override
  String get homeSectionArtisans => 'Featured artisan';

  @override
  String get homeSectionPlaces => 'Featured place';

  @override
  String get homeEmptyTitle => 'Stories are being gathered';

  @override
  String get homeEmptyBody =>
      'Crafts, artisans and stories from every corner of Gujarat are being added. Please check back soon.';

  @override
  String get homeJourneyTitle => 'Your Gujarat yatra';

  @override
  String get homeJourneyBody =>
      'Plan a trip day by day, pick a ready-made yatra, and keep the places you\'ve been in your diary.';

  @override
  String get homeJourneyOpen => 'Open Yatra';

  @override
  String get homeLoadError => 'Couldn\'t load content';

  @override
  String get homeRetry => 'Try again';

  @override
  String get catCrafts => 'Handicrafts';

  @override
  String get catFolkMusic => 'Folk music';

  @override
  String get catFolkDance => 'Folk dance';

  @override
  String get catFood => 'Food';

  @override
  String get catLiterature => 'Literature';

  @override
  String get catFestivals => 'Festivals';

  @override
  String get catHeritage => 'Heritage';

  @override
  String get catPlaces => 'Places';

  @override
  String get catPeople => 'People & stories';

  @override
  String get catLocalProducts => 'Local products';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreSubtitle =>
      'Discover Gujarat\'s traditions, crafts and people.';

  @override
  String get exploreCategoriesTitle => 'Categories';

  @override
  String get exploreRegionsTitle => 'By region';

  @override
  String get regionKutch => 'Kutch';

  @override
  String get regionNorthGujarat => 'North Gujarat';

  @override
  String get regionCentralGujarat => 'Central Gujarat';

  @override
  String get regionEastGujarat => 'East Gujarat (Panchmahal)';

  @override
  String get regionSaurashtra => 'Saurashtra';

  @override
  String get regionSouthGujarat => 'South Gujarat';

  @override
  String get exploreEmptyTitle => 'Content is being gathered';

  @override
  String get categoryEmptyBody =>
      'Verified information for this section is being added. Please check back soon.';

  @override
  String get regionEmptyBody =>
      'Verified crafts, people and stories from this region are being added. Please check back soon.';

  @override
  String get searchFieldHint => 'Search';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchPromptTitle => 'What are you looking for?';

  @override
  String get searchPromptBody =>
      'Type the name of a craft, artisan or place, or pick a category below.';

  @override
  String get searchNoResultsTitle => 'Nothing found';

  @override
  String searchNoResultsBody(String query) {
    return 'No results for “$query”. Try another word or browse the categories. Content is still being added.';
  }

  @override
  String get searchError => 'Search failed';

  @override
  String get regionOverline => 'A region of Gujarat';

  @override
  String get regionDraftBadge => 'Draft · pending verification';

  @override
  String get regionSectionArtisans => 'Artisans';

  @override
  String get regionSectionStories => 'Stories';

  @override
  String get regionOtherRegions => 'Discover other regions';

  @override
  String get cultureSectionAbout => 'About';

  @override
  String get cultureSectionHistory => 'History';

  @override
  String get cultureSectionHowMade => 'How it is made';

  @override
  String get cultureSectionSignificance => 'Cultural significance';

  @override
  String get cultureSectionMaker => 'Meet the maker';

  @override
  String get cultureSectionProducts => 'Related products';

  @override
  String get cultureSectionPlaces => 'Related places';

  @override
  String get cultureSectionStories => 'Related stories';

  @override
  String get cultureSectionReferences => 'Sources';

  @override
  String get cultureSave => 'Save';

  @override
  String get cultureUnsave => 'Remove from saved';

  @override
  String get share => 'Share';

  @override
  String get shareInvite =>
      'Discover Gujarat\'s living culture on Gujarat Safar.';

  @override
  String get shareFailed => 'Couldn\'t open sharing';

  @override
  String get cultureNotFoundTitle => 'This page wasn\'t found';

  @override
  String get cultureNotFoundBody =>
      'This content isn\'t available yet, or it has been removed.';

  @override
  String get artisanOverline => 'Artisan';

  @override
  String get artisanSectionStory => 'Their story';

  @override
  String get artisanSectionFamily => 'Family tradition';

  @override
  String get artisanSectionLearned => 'How they learned the craft';

  @override
  String get artisanSectionGallery => 'Their work';

  @override
  String get artisanSectionCrafts => 'Their craft';

  @override
  String get artisanSectionProducts => 'Their creations';

  @override
  String get artisanSectionContact => 'Get in touch';

  @override
  String get artisanContactNote =>
      'Contact details are shown with the artisan\'s consent.';

  @override
  String get artisanCall => 'Call';

  @override
  String get artisanWhatsApp => 'WhatsApp';

  @override
  String get artisanEmail => 'Email';

  @override
  String get artisanWebsite => 'Website';

  @override
  String get artisanContactFailed => 'Couldn\'t open this';

  @override
  String artisanGenerations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count generations',
      one: '1 generation',
    );
    return '$_temp0';
  }

  @override
  String artisanYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years of practice',
      one: '1 year of practice',
    );
    return '$_temp0';
  }

  @override
  String get productOverline => 'Creation';

  @override
  String get productSectionMaterials => 'Materials';

  @override
  String get productSectionMaking => 'How it is made';

  @override
  String get productSectionBackground => 'Cultural background';

  @override
  String get productSectionPhotos => 'More photos';

  @override
  String get productSectionMaker => 'Made by';

  @override
  String get productSectionCraft => 'Related craft';

  @override
  String get productAvailable => 'Available';

  @override
  String get productMadeToOrder => 'Made to order';

  @override
  String get productUnavailable => 'Currently unavailable';

  @override
  String get productContactHint =>
      'To buy or ask a question, contact the artisan directly.';

  @override
  String get videoOverline => 'Video';

  @override
  String get storyOverline => 'Story';

  @override
  String get videoWatchProcess => 'Watch the process';

  @override
  String get videoWatchArtisan => 'Watch';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoFullscreen => 'Full screen';

  @override
  String get videoCloseFullscreen => 'Exit full screen';

  @override
  String get videoLoadFailed => 'The video couldn\'t be played';

  @override
  String get videoNoSource => 'This video isn\'t available yet';

  @override
  String get videoTranscript => 'Transcript';

  @override
  String get videoRelatedTo => 'Related';

  @override
  String get storySectionVideos => 'Videos';

  @override
  String get journeySubtitle =>
      'What you discover is stitched into your travel diary here.';

  @override
  String journeyProgress(int explored, int total) {
    return '$explored of $total regions explored';
  }

  @override
  String get journeyRegionsTitle => 'My journey map';

  @override
  String get journeyThreadNote =>
      'An artistic, hand-made map of Gujarat: shapes and borders are approximate and not to scale. Tap a region to explore it.';

  @override
  String get journeyRegionExplored => 'Explored';

  @override
  String get journeyRegionPending => 'Not yet';

  @override
  String get journeyContinueTitle => 'Continue your journey';

  @override
  String get journeyCultureArtisans => 'Culture and artisans discovered';

  @override
  String get journeyStoriesVideos => 'Stories and videos opened';

  @override
  String get journeyEmptySection => 'Nothing here yet.';

  @override
  String get journeyKindCulture => 'Culture';

  @override
  String get journeyClear => 'Clear my journey';

  @override
  String get journeyClearTitle => 'Clear your journey?';

  @override
  String get journeyClearBody =>
      'This removes your history of opened pages (Home\'s “recently viewed”). Your trips, want-to-go list, visits, diary and passport stay.';

  @override
  String get journeyClearConfirm => 'Clear';

  @override
  String get journeyPrivacyNote =>
      'Your journey is stored on this phone. Sign in to back it up.';

  @override
  String get savedTitle => 'My Gujarat Collection';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items saved',
      one: '1 item saved',
    );
    return '$_temp0';
  }

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyBody =>
      'Tap the bookmark on a craft, artisan, story or creation and it will join your collection here.';

  @override
  String get savedSectionCrafts => 'Saved crafts';

  @override
  String get savedSectionArtisans => 'Saved artisans';

  @override
  String get savedSectionStories => 'Saved stories and videos';

  @override
  String get savedSectionProducts => 'Saved creations';

  @override
  String get savedDetailsUnavailable => 'Details not stored, tap to open';

  @override
  String get savedRemoved => 'Removed from saved';

  @override
  String get savedUndo => 'Undo';

  @override
  String homeGreetingNamed(String name) {
    return 'Hello, $name';
  }

  @override
  String get profileTitle => 'My Profile';

  @override
  String get profileNameLabel => 'Your name';

  @override
  String get profileNameAdd => 'Add your name';

  @override
  String get profileNameFieldHint => 'Your name (optional)';

  @override
  String get profileNameHelp =>
      'This name stays on this phone and appears in the greeting on Home.';

  @override
  String get profileEditName => 'Edit name';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profilePrivacy => 'Privacy';

  @override
  String get profileAbout => 'About Gujarat Safar';

  @override
  String get profileContact => 'Contact';

  @override
  String get profileContactSoon => 'Contact details will be added soon';

  @override
  String get profileComingSoon => 'Coming soon';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageGujarati => 'ગુજરાતી';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsReplayOnboarding => 'Replay the introduction';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutPurpose =>
      'Gujarat Safar is an app to discover, document, preserve, connect, celebrate and spread the culture of every part of Gujarat.';

  @override
  String get aboutMission =>
      'The identity of every corner of Gujarat, to every home in Gujarat.';

  @override
  String get privacyIntro =>
      'Without an account, the app keeps your name, collection and journey on this phone only.';

  @override
  String get privacyNetwork =>
      'Content, photos and videos load from the internet through Google Firebase. This means your internet address (IP) and basic technical details of your phone reach that service.';

  @override
  String get privacyStoredTitle => 'What is stored on this phone';

  @override
  String get privacyItemName => 'Your name, if you added one';

  @override
  String get privacyItemSaved => 'The items you saved';

  @override
  String get privacyItemJourney => 'Your journey history of opened pages';

  @override
  String get privacyItemSettings =>
      'Your language choice, a note that you saw the introduction, and your choice about reports';

  @override
  String get privacyControlTitle => 'Your control';

  @override
  String get privacyControlBody =>
      'Clear the name field to remove your name. Clear your journey from Settings. Unsave items one by one. Uninstalling the app removes everything.';

  @override
  String get analyticsPromptTitle => 'Help improve the app?';

  @override
  String get analyticsPromptBody =>
      'May we collect usage statistics and crash reports? They are tied to a random app ID, not your name, and never include your collection or journey. You can change this anytime in Settings.';

  @override
  String get analyticsAllow => 'Yes, allow';

  @override
  String get analyticsDeny => 'No, thanks';

  @override
  String get settingsAnalytics => 'Usage statistics and crash reports';

  @override
  String get settingsAnalyticsHelp => 'Tied to a random app ID, not your name.';

  @override
  String get privacyItemCache =>
      'A temporary copy of content fetched from the server, for offline use';

  @override
  String get privacyOptionalTitle =>
      'Optional: usage statistics and crash reports';

  @override
  String get privacyOptionalBody =>
      'Sent only if you allow it. They contain your phone model, app version, crash details and a random app ID. You can turn this off anytime in Settings.';

  @override
  String get authLoginTitle => 'Welcome Back';

  @override
  String get authLoginSubtitle =>
      'Sign in to explore Gujarat\'s cultural journey';

  @override
  String get authRegisterTitle => 'Create Account';

  @override
  String get authRegisterSubtitle =>
      'Join Gujarat Safar and save your cultural discoveries';

  @override
  String get authForgotPasswordTitle => 'Reset Password';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your email to receive a password reset link';

  @override
  String get authEmailLabel => 'Email Address';

  @override
  String get authEmailHint => 'Enter your email address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authConfirmPasswordHint => 'Re-enter your password';

  @override
  String get authFullNameLabel => 'Full Name';

  @override
  String get authFullNameHint => 'Enter your full name';

  @override
  String get authLoginButton => 'Sign In';

  @override
  String get authRegisterButton => 'Create Account';

  @override
  String get authSendResetLinkButton => 'Send Reset Link';

  @override
  String get authForgotPasswordLink => 'Forgot Password?';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get authAlreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get authRegisterLink => 'Sign Up';

  @override
  String get authLoginLink => 'Sign In';

  @override
  String get authBackToLogin => 'Back to Sign In';

  @override
  String get authResetEmailSent =>
      'Password reset email sent. Please check your inbox.';

  @override
  String get authSignOut => 'Sign Out';

  @override
  String get authSignOutConfirmTitle => 'Sign Out?';

  @override
  String get authSignOutConfirmBody =>
      'Are you sure you want to sign out of Gujarat Safar?';

  @override
  String get authValEmailRequired => 'Please enter your email';

  @override
  String get authValEmailInvalid => 'Please enter a valid email address';

  @override
  String get authValPasswordRequired => 'Please enter your password';

  @override
  String get authValPasswordLength => 'Password must be at least 6 characters';

  @override
  String get authValNameRequired => 'Please enter your full name';

  @override
  String get authValPasswordMatch => 'Passwords do not match';

  @override
  String get authErrorUserNotFound => 'No user found with this email';

  @override
  String get authErrorWrongPassword => 'Incorrect password. Please try again.';

  @override
  String get authErrorEmailInUse => 'An account already exists with this email';

  @override
  String get authErrorWeakPassword => 'The password provided is too weak';

  @override
  String get authErrorInvalidEmail => 'Invalid email format';

  @override
  String get authErrorDefault =>
      'Authentication failed. Please check your credentials and network.';

  @override
  String get visitedMark => 'I\'ve been here';

  @override
  String visitedOn(Object date) {
    return 'Visited · $date';
  }

  @override
  String get visitedRemoveHint => 'Tap to remove from places visited';

  @override
  String get visitedRemoved => 'Removed from places visited';

  @override
  String get journeyVisitedTitle => 'Places I\'ve visited';

  @override
  String get journeyVisitedEmpty =>
      'Open a place and tap “Stamp my passport” to add it to your travel diary.';

  @override
  String journeyVisitedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places visited',
      one: '1 place visited',
      zero: 'No places visited yet',
    );
    return '$_temp0';
  }

  @override
  String get homeRecentTitle => 'Recently discovered';

  @override
  String get homeHeroTitle => 'Every corner of Gujarat';

  @override
  String get journeyKindPlace => 'Place';

  @override
  String get syncBackedUp => 'Backed up to your account';

  @override
  String get syncSyncing => 'Backing up…';

  @override
  String get syncFailed => 'Couldn\'t back up. Tap to try again.';

  @override
  String get syncSignInHint =>
      'Sign in to keep your collection and journey safe on every phone.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String get accountDeleteBody =>
      'Your account, profile and backup will be deleted. What is saved on this phone stays here. This cannot be undone.';

  @override
  String get accountDeleteRelogin =>
      'For your safety, please sign out, sign in again, and then delete.';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get accountDeleteFailed =>
      'Couldn\'t delete the account. Please try again.';

  @override
  String get placeVisitTitle => 'Plan your visit';

  @override
  String get placeBestTime => 'Best time to visit';

  @override
  String get placeTimings => 'Timings';

  @override
  String get placeEntry => 'Entry';

  @override
  String get placeHowToReach => 'How to reach';

  @override
  String get placeOpenMaps => 'Open in Maps';

  @override
  String get placeMapsFailed => 'Couldn\'t open Maps';

  @override
  String get placeSectionHighlights => 'Highlights';

  @override
  String get placeWatchVideo => 'Watch the video';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterPlaces => 'Places';

  @override
  String get searchFilterCulture => 'Culture';

  @override
  String get searchFilterArtisans => 'Artisans';

  @override
  String get searchFilterProducts => 'Products';

  @override
  String get searchFilterStories => 'Stories & videos';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchRecentClear => 'Clear all';

  @override
  String searchResultCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get eventsTitle => 'Festival calendar';

  @override
  String get eventsSubtitle => 'Fairs and festivals across Gujarat';

  @override
  String get eventsNow => 'Happening now';

  @override
  String get eventsUpcoming => 'Coming up';

  @override
  String get eventsEmptyTitle => 'Festival dates are being added';

  @override
  String get eventsEmptyBody =>
      'Only dates confirmed from official sources are shown. Please check back soon.';

  @override
  String get eventsTypeFestival => 'Festival';

  @override
  String get eventsTypeFair => 'Fair';

  @override
  String get eventsTypeUtsav => 'Utsav';

  @override
  String get eventsAddToCalendar => 'Add to calendar';

  @override
  String get eventsOpenFailed => 'Couldn\'t open it';

  @override
  String eventsDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String eventsStartsIn(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'Starts tomorrow',
      zero: 'Starts today',
    );
    return '$_temp0';
  }

  @override
  String eventsEndsIn(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ends in $count days',
      one: 'Ends tomorrow',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String get eventsRelated => 'Related culture';

  @override
  String get eventsDatesNote =>
      'Dates as announced by the organisers. Please confirm before you travel.';

  @override
  String get homeEventsTitle => 'This season in Gujarat';

  @override
  String get journeyMapNotYet => 'not explored yet';

  @override
  String get journeyMapSea => 'Arabian Sea';

  @override
  String get tripAdd => 'Add to trip';

  @override
  String get tripAddTitle => 'Add to a trip';

  @override
  String get tripNew => 'New trip';

  @override
  String get tripNameLabel => 'Trip name';

  @override
  String get tripDefaultName => 'My Gujarat trip';

  @override
  String get tripCreate => 'Create';

  @override
  String tripAdded(String trip) {
    return 'Added to $trip';
  }

  @override
  String tripAlready(String trip) {
    return 'Already in $trip';
  }

  @override
  String tripFull(int max) {
    return 'This trip is full ($max stops).';
  }

  @override
  String get tripView => 'View';

  @override
  String get tripsTitle => 'My trips';

  @override
  String get tripsSubtitle => 'Plan your days in Gujarat';

  @override
  String get tripsEmptyTitle => 'No trips yet';

  @override
  String get tripsEmptyBody =>
      'Make a trip, then tap “Add to trip” on any place, craft, artisan or festival page.';

  @override
  String tripStops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stops',
      one: '1 stop',
      zero: 'No stops yet',
    );
    return '$_temp0';
  }

  @override
  String tripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String tripDay(int n) {
    return 'Day $n';
  }

  @override
  String get tripAddDay => 'Add a day';

  @override
  String get tripRemoveDay => 'Remove this day';

  @override
  String get tripRemoveDayConfirm => 'Remove this day and its stops?';

  @override
  String get tripRemove => 'Remove';

  @override
  String tripMoveTo(int n) {
    return 'Move to Day $n';
  }

  @override
  String get tripMoveUp => 'Move up';

  @override
  String get tripMoveDown => 'Move down';

  @override
  String get tripRoute => 'Route in Maps';

  @override
  String get tripOpenInMaps => 'Open in Maps';

  @override
  String get tripDayEmpty => 'Nothing planned for this day yet.';

  @override
  String get tripExplore => 'Explore places';

  @override
  String get tripSetDate => 'Set start date';

  @override
  String get tripChangeDate => 'Change dates';

  @override
  String get tripClearDate => 'Remove dates';

  @override
  String get tripNoDate => 'Dates not set';

  @override
  String get tripRename => 'Rename';

  @override
  String get tripDelete => 'Delete trip';

  @override
  String tripDeleteConfirm(String trip) {
    return 'Delete “$trip”? This can\'t be undone.';
  }

  @override
  String get tripDuring => 'Festivals during your trip';

  @override
  String get tripNotes => 'Notes';

  @override
  String get tripNotesHint => 'Bookings, people to meet, things to carry…';

  @override
  String get tripNotFound => 'This trip was deleted.';

  @override
  String get tripMore => 'More options';

  @override
  String get tripChooseDay => 'Which day?';

  @override
  String get tripKindEvent => 'Festival / fair';

  @override
  String tripLimitTrips(int max) {
    return 'You can keep up to $max trips.';
  }

  @override
  String get tripRouteNote =>
      'Maps plans the route from where you are. Check travel times and opening hours before you go.';

  @override
  String get supportBuyDirect =>
      'Gujarat Safar doesn\'t sell anything or take a commission. You deal directly with the artisan, so agree on price, delivery and returns before you pay.';

  @override
  String supportMessageArtisan(String name) {
    return 'Hello $name, I found your work on the Gujarat Safar app and would like to know more.';
  }

  @override
  String supportMessageProduct(String name, String product) {
    return 'Hello $name, I saw your “$product” on the Gujarat Safar app. Is it available? Could you tell me the price and delivery details?';
  }

  @override
  String get supportTitle => 'Ways to support';

  @override
  String get supportVisits => 'Welcomes workshop visits';

  @override
  String get supportOrders => 'Takes custom orders';

  @override
  String get supportShips => 'Ships across India';

  @override
  String supportLanguages(String languages) {
    return 'Speaks: $languages';
  }

  @override
  String get supportVisitNote => 'How to visit';

  @override
  String get supportAgreed => 'Shared with the artisan\'s agreement.';

  @override
  String get supportShare => 'Share their story';

  @override
  String get supportPlanVisit => 'Plan a visit';

  @override
  String get artisansTitle => 'Meet the artisans';

  @override
  String get artisansSubtitle =>
      'The people and families behind Gujarat\'s crafts';

  @override
  String get artisansFilterAll => 'All';

  @override
  String get artisansFilterVisits => 'Open to visits';

  @override
  String get artisansFilterOrders => 'Takes orders';

  @override
  String get artisansEmptyTitle => 'Artisan profiles are being added';

  @override
  String get artisansEmptyBody =>
      'Each profile is added with the artisan\'s agreement and checked by our team.';

  @override
  String get artisansNoMatch => 'No artisans match these filters.';

  @override
  String artisansCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artisans',
      one: '1 artisan',
    );
    return '$_temp0';
  }

  @override
  String get listenTitle => 'Listen';

  @override
  String listenNarratedBy(String name) {
    return 'Narrated by $name';
  }

  @override
  String get listenNarration => 'Recorded narration';

  @override
  String get listenReadAloud => 'Read aloud by your phone\'s voice';

  @override
  String get listenReadAloudNote =>
      'This is a computer voice, so some names may sound different.';

  @override
  String get listenPlay => 'Play';

  @override
  String get listenPause => 'Pause';

  @override
  String get listenClose => 'Stop listening';

  @override
  String listenSpeed(String speed) {
    return 'Speed $speed×';
  }

  @override
  String get listenNoVoice =>
      'Your phone has no voice for this language. Add one in your phone\'s Settings → Text-to-speech, or switch the app\'s language.';

  @override
  String get listenFailed =>
      'Couldn\'t play this. Check your connection and try again.';

  @override
  String get listenLoading => 'Getting ready…';

  @override
  String get listenAgain => 'Play again';

  @override
  String get listenOpen => 'Open the page';

  @override
  String get listenVoiceFailed =>
      'Your phone\'s voice couldn\'t read this. Its voice for this language may need the internet, or may not be downloaded yet: Settings → Text-to-speech → Google speech engine → Install voice data.';

  @override
  String get offlineTitle => 'Offline regions';

  @override
  String get offlineSaveTitle => 'Save for offline';

  @override
  String offlineSaveBody(String region) {
    return 'Keep the places, crafts and artisans of $region, with their photos, to read without internet.';
  }

  @override
  String get offlineDownload => 'Download';

  @override
  String get offlineSaving => 'Saving…';

  @override
  String offlineSavingPhotos(int done, int total) {
    return 'Saving photos: $done of $total';
  }

  @override
  String get offlineSaved => 'Saved for offline';

  @override
  String offlineSavedInfo(String date, int items, String size) {
    return 'Saved $date · $items pages · $size';
  }

  @override
  String get offlineUpdate => 'Update';

  @override
  String get offlineRemove => 'Remove';

  @override
  String get offlineFailed =>
      'Couldn\'t save. Check your internet and try again.';

  @override
  String offlinePhotosMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos couldn\'t be saved',
      one: '1 photo couldn\'t be saved',
    );
    return '$_temp0. Update to try again.';
  }

  @override
  String offlineRemoved(String region) {
    return '$region removed from offline';
  }

  @override
  String get offlineNote =>
      'Saved pages are the version from the day you downloaded them. Update a region to get anything new. Videos and recordings still need internet.';

  @override
  String offlineTotal(String size) {
    return 'Space used: $size';
  }

  @override
  String get offlineNow => 'You\'re offline. Saved regions still open.';

  @override
  String get offlineNeedsNetwork => 'Connect to the internet to download.';

  @override
  String get offlineRowSubtitle => 'Read regions without internet';

  @override
  String get passportTitle => 'My Gujarat passport';

  @override
  String get passportBrand => 'GUJARAT SAFAR · PASSPORT';

  @override
  String get passportHolder => 'Traveller';

  @override
  String passportStamps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stamps',
      one: '1 stamp',
    );
    return '$_temp0';
  }

  @override
  String get passportEntrySubtitle =>
      'Stamps for the traditions and places you discover';

  @override
  String get passportRegions => 'Region visas';

  @override
  String get passportEntry => 'ENTRY';

  @override
  String get passportTraditions => 'Traditions';

  @override
  String get passportOther => 'Other traditions';

  @override
  String passportDiscover(String category) {
    return 'Discover $category';
  }

  @override
  String get passportVisits => 'Places I\'ve been';

  @override
  String get passportVisitsEmpty =>
      'Tap “Stamp my passport” on a place\'s page to get a stamp.';

  @override
  String get passportArtisans => 'Artisans discovered';

  @override
  String get passportMilestones => 'Milestones';

  @override
  String get passportEmpty =>
      'Your passport is empty. Open a craft, song, dance or region to get your first stamp.';

  @override
  String get passportNote =>
      'Stamps come from what you open in the app and the places you mark as visited, so clearing your journey clears them too.';

  @override
  String passportShare(int stamps, int regions, int traditions, int visits) {
    return 'My Gujarat Safar passport: $stamps stamps · $regions of 6 regions · $traditions traditions · $visits places visited.';
  }

  @override
  String get msFirstStamp => 'First stamp';

  @override
  String get msThreeRegions => '3 regions explored';

  @override
  String get msAllRegions => 'All of Gujarat: 6 regions';

  @override
  String get msFiveTraditions => '5 traditions';

  @override
  String get msTenTraditions => '10 traditions';

  @override
  String get msEveryCategory => 'A tradition from every category';

  @override
  String get msFirstVisit => 'First real visit';

  @override
  String get msFiveVisits => '5 places visited';

  @override
  String passportProgress(int done, int goal) {
    return '$done of $goal';
  }

  @override
  String get passportEarned => 'Earned';

  @override
  String get passportStillToFind => 'Still to discover';

  @override
  String get suggestTitle => 'Send a suggestion';

  @override
  String get suggestCorrectionTitle => 'Suggest a correction';

  @override
  String get suggestFixLink => 'Suggest a correction to this page';

  @override
  String suggestAbout(String title) {
    return 'About: $title';
  }

  @override
  String get suggestKindQuestion => 'What would you like to suggest?';

  @override
  String get suggestKindPlace => 'A place';

  @override
  String get suggestKindTradition => 'A craft or tradition';

  @override
  String get suggestKindArtisan => 'An artisan';

  @override
  String get suggestKindOther => 'Something else';

  @override
  String get suggestTextLabel => 'Your suggestion';

  @override
  String get suggestTextHintCorrection =>
      'What is wrong or missing, and what should it say?';

  @override
  String get suggestTextHint =>
      'Name, where it is, and why it matters to Gujarat\'s culture.';

  @override
  String get suggestTextShort => 'Please write at least 10 characters.';

  @override
  String get suggestSourceLabel => 'Source link (optional)';

  @override
  String get suggestSourceHint => 'https://… a page that confirms it';

  @override
  String get suggestSourceInvalid => 'Enter a link that starts with https://';

  @override
  String get suggestPrivacy =>
      'Your suggestion goes to the Gujarat Safar team, who check it before anything in the app changes. Please don\'t include other people\'s phone numbers or addresses.';

  @override
  String get suggestSend => 'Send';

  @override
  String get suggestSending => 'Sending…';

  @override
  String get suggestThanks =>
      'Thank you! Our team will review your suggestion.';

  @override
  String get suggestFailed =>
      'Couldn\'t send. Check your internet and try again.';

  @override
  String get suggestSignIn =>
      'Sign in to send a suggestion, so the team can tell you what happened to it.';

  @override
  String get suggestSignInButton => 'Sign in';

  @override
  String get suggestEntryTitle => 'Suggest a place or tradition';

  @override
  String get suggestEntrySubtitle => 'Help us add what\'s missing';

  @override
  String get mySuggestionsTitle => 'My suggestions';

  @override
  String get mySuggestionsEmpty => 'You haven\'t sent any suggestions yet.';

  @override
  String get mySuggestionsLoadError => 'Couldn\'t load your suggestions.';

  @override
  String get suggestStatusNew => 'Waiting for review';

  @override
  String get suggestStatusAccepted => 'Accepted: being checked';

  @override
  String get suggestStatusDeclined => 'Not added';

  @override
  String get suggestStatusDone => 'Added to the app';

  @override
  String suggestTeamNote(String note) {
    return 'From the team: $note';
  }

  @override
  String get suggestDelete => 'Delete';

  @override
  String get suggestDeleted => 'Suggestion deleted';

  @override
  String get privacyItemOffline =>
      'Regions you saved for offline, with their photos';

  @override
  String get privacyAccountTitle => 'If you sign in';

  @override
  String get privacyAccountBody =>
      'The profile you fill in at sign-up (your name, where you\'re from, and if you give them your city, mobile number, age group, interests and “About me”) is stored in Google Firebase; only you can read or change it, not even the team. Your mobile number is never used to call or text you. Your saved items, journey, visited places, trips and music library (liked and recently played songs, followed singers, playlists) and dance practice are also backed up to your account, so they come back on a new phone. Suggestions you send are stored with your account ID for the Gujarat Safar team to review. Deleting your account (Profile → Delete account) removes your profile, backup and suggestions.';

  @override
  String signupStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get signupStepAccount => 'Account';

  @override
  String get signupStepAbout => 'About you';

  @override
  String get signupStepInterests => 'Interests';

  @override
  String get signupAccountIntro =>
      'Enter your name, email and a password. You\'ll use your email and password to sign in.';

  @override
  String get signupAboutIntro =>
      'This helps Gujarat Safar suit you better. Only you can see it.';

  @override
  String get signupInterestsIntro =>
      'What about Gujarat interests you? Pick as many as you like.';

  @override
  String get signupNext => 'Next';

  @override
  String get signupBack => 'Back';

  @override
  String signupWelcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get signupVerifySent =>
      'We\'ve sent a verification link to your email.';

  @override
  String get signupProfileSaveFailed =>
      'Your account was created, but your details couldn\'t be saved. Try again from Profile.';

  @override
  String get signupEditEmail => 'Change email';

  @override
  String get signupConsent =>
      'I\'m 13 or older and I agree to the privacy policy.';

  @override
  String get signupConsentRequired => 'Please accept this to continue';

  @override
  String get signupReadPrivacy => 'Read the privacy policy';

  @override
  String get authValPasswordRule =>
      'Use at least 8 characters, with letters and numbers';

  @override
  String get authPasswordHelp =>
      'At least 8 characters, with letters and numbers';

  @override
  String get authPasswordWeak => 'Weak password';

  @override
  String get authPasswordFair => 'Fair password';

  @override
  String get authPasswordStrong => 'Strong password';

  @override
  String get authErrorTooMany =>
      'Too many attempts. Please wait a little and try again.';

  @override
  String get authErrorNetwork => 'No internet connection. Please try again.';

  @override
  String get authErrorDisabled => 'This account has been disabled';

  @override
  String get profileFieldPhone => 'Mobile number';

  @override
  String get profilePhoneHint => '+91 98XXXXXXXX';

  @override
  String get profilePhoneHelp =>
      'Optional. Kept on your profile only; we never call or text.';

  @override
  String get profileValPhone => 'Enter a valid mobile number (7 to 15 digits)';

  @override
  String get profileFieldFrom => 'Where are you from?';

  @override
  String get homeAreaGujarat => 'Gujarat';

  @override
  String get homeAreaIndia => 'Elsewhere in India';

  @override
  String get homeAreaAbroad => 'Abroad';

  @override
  String get profileFieldDistrict => 'District';

  @override
  String get profileDistrictHint => 'Choose your district';

  @override
  String get profileFieldState => 'State';

  @override
  String get profileFieldCountry => 'Country';

  @override
  String get profileFieldCity => 'City or village';

  @override
  String get profileFieldAge => 'Age group';

  @override
  String get profileFieldLanguage => 'App language';

  @override
  String get profileFieldAbout => 'About me';

  @override
  String get profileAboutHint => 'Your connection to Gujarat, in a line or two';

  @override
  String get profileFieldInterests => 'Interests';

  @override
  String get profileOptional => 'Optional';

  @override
  String get profileJoinTitle => 'Join Gujarat Safar';

  @override
  String get profileJoinBenefitBackup =>
      'Your collection, journey and trips, safe on every phone';

  @override
  String get profileJoinBenefitInterests => 'Discover Gujarat by what you love';

  @override
  String get profileJoinBenefitSuggest => 'Suggest corrections and new places';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileEmailVerified => 'Verified';

  @override
  String get profileEmailNotVerified => 'Email not verified';

  @override
  String get profileVerifyResend => 'Resend link';

  @override
  String get profileVerifyCheck => 'I\'ve verified';

  @override
  String get profileVerifyStill =>
      'Not verified yet. Open the link in your email.';

  @override
  String get profileVerifyDone => 'Your email is verified';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileDetails => 'My details';

  @override
  String get profileNotAdded => 'Not added';

  @override
  String get profileStatRegions => 'Regions';

  @override
  String get profileStatSaved => 'Saved';

  @override
  String get profileStatVisited => 'Visited';

  @override
  String get profileCompleteTitle => 'Complete your profile';

  @override
  String get profileCompleteBody =>
      'Add a few details so Gujarat Safar can suit you better.';

  @override
  String get profileCompleteButton => 'Complete profile';

  @override
  String get profileSectionActivity => 'My activity';

  @override
  String get profileSectionApp => 'App';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String profileChangePasswordBody(String email) {
    return 'Send a link to change your password to $email?';
  }

  @override
  String get profileSend => 'Send';

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileSaveFailed => 'Couldn\'t save your profile. Try again.';

  @override
  String get profileSignedOut => 'You\'re signed out';

  @override
  String get profileLoadFailed => 'Couldn\'t load your profile';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get travellerLevel0 => 'New traveller';

  @override
  String get travellerLevel1 => 'Wanderer';

  @override
  String get travellerLevel2 => 'Traveller';

  @override
  String get travellerLevel3 => 'Explorer';

  @override
  String get travellerLevel4 => 'Gujarat expert';

  @override
  String get travellerLevel5 => 'Friend of Gujarat';

  @override
  String travellerLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String travellerPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String travellerNext(int points, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points more points',
      one: '1 more point',
    );
    return '$_temp0 to become “$name”';
  }

  @override
  String get travellerMax => 'You\'ve reached the top level!';

  @override
  String get travellerHowTitle => 'How do I earn points?';

  @override
  String get travellerHowRegion => 'Explore a new region';

  @override
  String get travellerHowVisit => 'Visit a place and tap “Stamp my passport”';

  @override
  String get travellerHowCategory =>
      'Open your first tradition in a new category';

  @override
  String get travellerHowPage => 'Open a tradition or artisan page';

  @override
  String get travellerHowNote =>
      'Points come from your journey and visits, so clearing your journey lowers them too.';

  @override
  String get ringRegions => 'Regions';

  @override
  String get ringCategories => 'Categories';

  @override
  String get ringVisits => 'Visits';

  @override
  String get journeyRecentTitle => 'Recently explored';

  @override
  String regionTripTitle(String region) {
    return 'Plan a trip to $region';
  }

  @override
  String regionTripBody(int places, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: '$places places',
      one: '1 place',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'We\'ll arrange this region\'s $_temp0 over $_temp1. You can change the days, order and stops after.';
  }

  @override
  String get regionTripButton => 'Make my trip';

  @override
  String regionTripName(String region) {
    return '$region trip';
  }

  @override
  String get regionTripCreated => 'Your trip is ready';

  @override
  String tripStartsIn(int days) {
    return 'Starts in $days days';
  }

  @override
  String get tripStartsTomorrow => 'Starts tomorrow';

  @override
  String get tripStartsToday => 'Starts today';

  @override
  String tripOnDay(int day, int total) {
    return 'Today is day $day of $total';
  }

  @override
  String get tripFinished => 'Trip completed';

  @override
  String get tripToday => 'Today';

  @override
  String get tripAddPlaces => 'Add places';

  @override
  String tripAddPlacesTo(int n) {
    return 'Add more to Day $n';
  }

  @override
  String tripPickerTitle(int n) {
    return 'Add to Day $n';
  }

  @override
  String get tripPickerSearch => 'Search places, traditions or artisans';

  @override
  String get tripPickerDone => 'Done';

  @override
  String get tripPickerAdd => 'Add';

  @override
  String get tripPickerAdded => 'Added; tap again to remove';

  @override
  String get tripPickerInOtherDay => 'Already on another day of this trip';

  @override
  String get tripPickerOtherDay =>
      'This is already on another day of this trip';

  @override
  String get tripPickerNone => 'Nothing published here yet.';

  @override
  String get tripPickerNoMatch => 'Nothing found. Try another word or type.';

  @override
  String get tripPickerError => 'Couldn\'t load the list. Check your internet.';

  @override
  String get tripPickerRetry => 'Try again';

  @override
  String get journeyPrivacyBackedUp =>
      'Your journey is on this phone and backed up to your account.';

  @override
  String journeyShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get journeyShowLess => 'Show less';

  @override
  String get journeyToday => 'Today';

  @override
  String get journeyYesterday => 'Yesterday';

  @override
  String journeyDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String journeyNextRegion(String region) {
    return 'Explore $region next';
  }

  @override
  String get journeyStartTitle => 'Start your journey';

  @override
  String get journeyStartStep1 =>
      'Open a region, craft or place: it\'s added to your journey here.';

  @override
  String get journeyStartStep2 =>
      'When you visit a place, tap “Stamp my passport” and check in for a gold stamp.';

  @override
  String get journeyStartStep3 => 'Make a trip from any region in one tap.';

  @override
  String get journeyStartButton => 'Start exploring';

  @override
  String get eventsViewList => 'List';

  @override
  String get eventsViewMonth => 'Month';

  @override
  String get eventsFilterAll => 'All';

  @override
  String get eventsAllRegions => 'All regions';

  @override
  String get eventsToday => 'Today';

  @override
  String eventsThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count festivals this month',
      one: '1 festival this month',
    );
    return '$_temp0';
  }

  @override
  String get eventsNextUp => 'Coming up next';

  @override
  String get eventsPrevMonth => 'Previous month';

  @override
  String get eventsNextMonth => 'Next month';

  @override
  String get eventsBackToToday => 'Back to this month';

  @override
  String eventsInMonth(String month) {
    return 'In $month';
  }

  @override
  String get eventsNoneInMonth => 'No festivals added for this month yet.';

  @override
  String get eventsNoneOnDay => 'No festivals on this day.';

  @override
  String eventsOnDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count festivals',
      one: '1 festival',
    );
    return '$_temp0';
  }

  @override
  String get eventsSuggest => 'Suggest a festival or fair';

  @override
  String get eventsNoMatch => 'No festivals match these filters.';

  @override
  String get eventsClearFilters => 'Clear filters';

  @override
  String get eventsMoreThisMonth => 'More this month';

  @override
  String get suggestHeroTitle => 'Share your Gujarat with us';

  @override
  String get suggestHeroBody =>
      'Tell us about a place, craft or artisan the app is missing. Our team checks it before adding it.';

  @override
  String get suggestFixHeroTitle => 'Help make this page right';

  @override
  String get suggestFixHeroBody =>
      'Tell us if something is wrong, out of date or missing. The team checks it against a source before changing it.';

  @override
  String get suggestStepSend => 'You send it';

  @override
  String get suggestStepCheck => 'Team checks';

  @override
  String get suggestStepAdded => 'Added to app';

  @override
  String get suggestSectionKind => 'What would you like to suggest?';

  @override
  String get suggestSectionIssue => 'What\'s wrong?';

  @override
  String get suggestSectionDetails => 'Details';

  @override
  String get suggestSectionText => 'In your words';

  @override
  String get suggestSectionBasis => 'How do you know?';

  @override
  String get suggestKindPlaceHint => 'Temple, stepwell, fort, village';

  @override
  String get suggestKindTraditionHint => 'Craft, dance, song, food';

  @override
  String get suggestKindArtisanHint => 'People keeping a craft alive';

  @override
  String get suggestKindOtherHint => 'An idea for the app';

  @override
  String get suggestIssueWrongInfo => 'Wrong information';

  @override
  String get suggestIssueSpelling => 'Spelling or language';

  @override
  String get suggestIssuePhoto => 'Photo';

  @override
  String get suggestIssueMissing => 'Something missing';

  @override
  String get suggestIssueChanged => 'Timings or details changed';

  @override
  String get suggestIssueOther => 'Something else';

  @override
  String get suggestNamePlace => 'Name of the place';

  @override
  String get suggestNameTradition => 'Name of the craft or tradition';

  @override
  String get suggestNameArtisan => 'Artisan\'s name or craft';

  @override
  String get suggestNameNeeded => 'Write the name';

  @override
  String get suggestRegionLabel => 'Which region? (optional)';

  @override
  String get suggestPlaceLabel => 'Village, town or district (optional)';

  @override
  String get suggestTipsTitle => 'These help the team';

  @override
  String get suggestTipsPlace =>
      'Why it\'s special\nThe nearest village or how to get there\nThe best time to go';

  @override
  String get suggestTipsTradition =>
      'What it is and how it\'s done\nWhere and when you can see it\nWho keeps it alive';

  @override
  String get suggestTipsArtisan =>
      'What craft they practise\nWhich village or town\nDon\'t write their phone number: the team checks for itself';

  @override
  String get suggestTipsCorrection =>
      'What is wrong or missing\nWhat it should say\nWhere you learned it';

  @override
  String get suggestTipsOther => 'Your idea\nWho it would help';

  @override
  String get suggestBasisSeen => 'I\'ve seen it myself';

  @override
  String get suggestBasisLocal => 'Local knowledge';

  @override
  String get suggestBasisOnline => 'An online source';

  @override
  String get suggestPrivacyTitle => 'Your suggestion is safe';

  @override
  String get suggestLeaveTitle => 'Leave your suggestion?';

  @override
  String get suggestLeaveBody =>
      'What you wrote hasn\'t been sent and will be lost.';

  @override
  String get suggestLeaveStay => 'Keep writing';

  @override
  String get suggestLeaveGo => 'Leave';

  @override
  String get suggestThanksTitle => 'Thank you!';

  @override
  String get suggestThanksBody =>
      'Your suggestion has reached the team. Once it\'s checked, you\'ll see the answer in \"My suggestions\".';

  @override
  String get suggestThanksMine => 'See my suggestions';

  @override
  String get suggestThanksAnother => 'Send another';

  @override
  String get suggestThanksBack => 'Go back';

  @override
  String get suggestSignInTitle => 'Sign in to send a suggestion';

  @override
  String get suggestRegister => 'Create an account';

  @override
  String mySuggestionsCount(int count, int added) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions',
      one: '1 suggestion',
    );
    return '$_temp0 · $added added to the app';
  }

  @override
  String get mySuggestionsFirst => 'Send your first suggestion';

  @override
  String get mySuggestionsEmptyBody =>
      'Help add a place, craft or artisan you know.';

  @override
  String get suggestDeleteConfirm => 'Delete this suggestion?';

  @override
  String get suggestDeleteBody => 'The team will no longer see it.';

  @override
  String get suggestCancel => 'Cancel';

  @override
  String get suggestTeamFrom => 'From the team';

  @override
  String get routesTitle => 'Ready-made routes';

  @override
  String get routesSubtitle => 'Planned and checked by the Gujarat Safar team';

  @override
  String routesForRegion(String region) {
    return 'Ready-made routes in $region';
  }

  @override
  String routeMeta(int days, int stops) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      stops,
      locale: localeName,
      other: '$stops stops',
      one: '1 stop',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get routeByTeam => 'Checked by the team';

  @override
  String get routeBestTime => 'Best time to go';

  @override
  String get routeTips => 'Tips from the team';

  @override
  String routeDay(int n) {
    return 'Day $n';
  }

  @override
  String get routeCopy => 'Copy to my trips';

  @override
  String routeCopied(String title) {
    return '\"$title\" added to your trips';
  }

  @override
  String get routeCopyFull =>
      'You\'ve reached the trip limit. Delete an old trip first.';

  @override
  String get routeCopyNote =>
      'You can add, remove or reorder stops in your copy.';

  @override
  String get routeView => 'View';

  @override
  String get routeNotFound => 'This route is no longer available.';

  @override
  String get routeCheckTimes => 'Check timings and opening days before you go.';

  @override
  String get craftsHeroTitle => 'Crafts of Gujarat';

  @override
  String get craftsHeroBody =>
      'Skills of the hand, handed down for generations: every stitch and every print tells a story.';

  @override
  String craftsStatCrafts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n crafts',
      one: '1 craft',
    );
    return '$_temp0';
  }

  @override
  String craftsStatMakers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n makers',
      one: '1 maker',
    );
    return '$_temp0';
  }

  @override
  String craftsStatProducts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String craftsProgress(int seen, int total) {
    return 'You\'ve discovered $seen of $total crafts';
  }

  @override
  String get craftsProgressAll => 'Wonderful! You\'ve discovered every craft';

  @override
  String get craftsProgressNone =>
      'Open a craft to earn its stamp in your passport';

  @override
  String get craftsPassport => 'Passport';

  @override
  String get craftsSpotlight => 'Craft spotlight';

  @override
  String get craftsLearnMore => 'Learn more';

  @override
  String get craftsAll => 'All crafts';

  @override
  String get craftsAllChip => 'All';

  @override
  String get craftsNoMatch => 'No craft matches this choice.';

  @override
  String get craftsDiscovered => 'Discovered';

  @override
  String craftsMakersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n makers',
      one: '1 maker',
    );
    return '$_temp0';
  }

  @override
  String get craftsMakersTitle => 'Meet the makers';

  @override
  String get craftsMakersBody => 'The people keeping these skills alive.';

  @override
  String get craftsSeeAll => 'See all';

  @override
  String get craftsBuyTitle => 'Buy directly from artisans';

  @override
  String get craftsBuyBody =>
      'The app sells nothing and takes no commission: agree price and delivery with the artisan.';

  @override
  String get craftsSuggestTitle => 'Is a craft missing?';

  @override
  String get craftsSuggestBody =>
      'Patola, bandhani, ajrakh, or a craft from your village: tell us. Our team checks it and adds it.';

  @override
  String get craftsSuggestButton => 'Suggest a craft';

  @override
  String get craftsEmptyTitle => 'Crafts are being added';

  @override
  String get craftsEmptyBody =>
      'Our team adds each craft after checking it with a reliable source. Meanwhile, suggest a craft you know.';

  @override
  String get musicHeroTitle => 'Music of Gujarat';

  @override
  String get musicHeroBody =>
      'From the beat of garba to the warmth of a lullaby: listen, meet the singers, learn what the songs mean.';

  @override
  String musicStatSongs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String musicStatSingers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n singers',
      one: '1 singer',
    );
    return '$_temp0';
  }

  @override
  String get musicShuffleAll => 'Shuffle all';

  @override
  String get musicPlayAll => 'Play';

  @override
  String get musicShuffle => 'Shuffle';

  @override
  String get musicSearchHint => 'Search songs, singers, places or lyrics';

  @override
  String get musicLiked => 'Liked songs';

  @override
  String get musicLibrary => 'My music';

  @override
  String get musicDownloads => 'Downloaded';

  @override
  String get musicAllSongs => 'All songs';

  @override
  String get musicRecent => 'Recently played';

  @override
  String get musicHourMorning => 'Songs for the morning';

  @override
  String get musicHourEvening => 'Songs for the evening';

  @override
  String get musicHourNight => 'Before you sleep';

  @override
  String get musicPlaylists => 'Made for you by our team';

  @override
  String get musicSingers => 'Singers';

  @override
  String get musicSeeAll => 'See all';

  @override
  String get musicNew => 'Newly added';

  @override
  String get musicRegions => 'Region radio';

  @override
  String get musicRegionsBody => 'Pick a region and hear its songs.';

  @override
  String musicRegionPlay(String region) {
    return 'Play $region radio';
  }

  @override
  String get musicDecades => 'Through the decades';

  @override
  String musicDecade(String year) {
    return '${year}s';
  }

  @override
  String get musicReading => 'Read about the music';

  @override
  String get musicSuggestTitle => 'Does your village have a song?';

  @override
  String get musicSuggestBody =>
      'Tell us about a folk song, singer or group. Our team adds it after checking permission and sources.';

  @override
  String get musicSuggestButton => 'Suggest a song';

  @override
  String get musicEmptyTitle => 'Songs are being added';

  @override
  String get musicEmptyBody =>
      'Only songs we have permission to play will appear here, with the singer\'s name and checked details.';

  @override
  String get musicTypeGarba => 'Garba';

  @override
  String get musicTypeRaas => 'Raas';

  @override
  String get musicTypeBhajan => 'Bhajan';

  @override
  String get musicTypePrabhatiya => 'Prabhatiya';

  @override
  String get musicTypeLagnaGeet => 'Wedding songs';

  @override
  String get musicTypeHalarda => 'Lullabies';

  @override
  String get musicTypeDayro => 'Dayro';

  @override
  String get musicTypeLokgeet => 'Folk songs';

  @override
  String get musicTypeDuhaChhand => 'Duha-chhand';

  @override
  String get musicTypeSugamSangeet => 'Sugam sangeet';

  @override
  String get musicTypeInstrumental => 'Instrumental';

  @override
  String get musicTypeOther => 'Other';

  @override
  String get musicOccasionNavratri => 'Navratri';

  @override
  String get musicOccasionWedding => 'Wedding';

  @override
  String get musicOccasionUttarayan => 'Uttarayan';

  @override
  String get musicOccasionHoli => 'Holi';

  @override
  String get musicOccasionJanmashtami => 'Janmashtami';

  @override
  String get musicOccasionMorning => 'Morning';

  @override
  String get musicOccasionEvening => 'Evening';

  @override
  String get musicOccasionBedtime => 'Bedtime';

  @override
  String get musicPlay => 'Play';

  @override
  String get musicPause => 'Pause';

  @override
  String get musicNext => 'Next song';

  @override
  String get musicPrevious => 'Previous song';

  @override
  String get musicClose => 'Stop the music';

  @override
  String get musicOpenPlayer => 'Open the player';

  @override
  String get musicNowPlaying => 'Now playing';

  @override
  String musicPlayingFrom(String source) {
    return 'From $source';
  }

  @override
  String get musicShuffleOn => 'Shuffle on';

  @override
  String get musicShuffleOff => 'Shuffle off';

  @override
  String get musicRepeatOff => 'Repeat off';

  @override
  String get musicRepeatAll => 'Repeat all';

  @override
  String get musicRepeatOne => 'Repeat this song';

  @override
  String get musicSpeed => 'Speed';

  @override
  String get musicSpeedNote =>
      'Slow it down to learn garba steps or the words.';

  @override
  String get musicSleep => 'Sleep timer';

  @override
  String musicSleepMinutes(int n) {
    return '$n minutes';
  }

  @override
  String get musicSleepSong => 'When this song ends';

  @override
  String get musicSleepOff => 'Turn the timer off';

  @override
  String musicSleepSet(int n) {
    return 'Music stops in $n minutes';
  }

  @override
  String get musicSleepSongSet => 'Music stops after this song';

  @override
  String get musicLyrics => 'Lyrics';

  @override
  String get musicLyricsOpen => 'See all the words';

  @override
  String get musicLyricsSync => 'Tap a line to jump there.';

  @override
  String get musicQueue => 'Up next';

  @override
  String get musicQueueEmpty =>
      'This is the last song. Choose \"Add to queue\" from any song\'s menu.';

  @override
  String get musicQueueRemove => 'Remove from the queue';

  @override
  String get musicMeaning => 'Meaning and story';

  @override
  String get musicCredits => 'Song details';

  @override
  String get musicSimilar => 'More like this';

  @override
  String get musicRelated => 'Connected to this song';

  @override
  String get musicFieldSinger => 'Singer';

  @override
  String get musicFieldType => 'Type';

  @override
  String get musicFieldRegion => 'Region';

  @override
  String get musicFieldPlace => 'Place';

  @override
  String get musicFieldReleased => 'Released';

  @override
  String get musicFieldRecorded => 'Recorded';

  @override
  String get musicFieldOccasion => 'Occasion';

  @override
  String get musicFieldLyricist => 'Lyricist';

  @override
  String get musicFieldComposer => 'Composer';

  @override
  String get musicFieldAlbum => 'Album';

  @override
  String get musicFieldInstruments => 'Instruments';

  @override
  String get musicFieldLanguage => 'Language / dialect';

  @override
  String get musicFieldLength => 'Length';

  @override
  String get musicFieldKind => 'Origin';

  @override
  String get musicTraditional => 'Traditional';

  @override
  String get musicLive => 'Live recording';

  @override
  String get musicFieldRights => 'Permission';

  @override
  String get musicFieldSources => 'Sources';

  @override
  String musicMenu(String title) {
    return 'More options for $title';
  }

  @override
  String get musicPlayNext => 'Play next';

  @override
  String get musicAddQueue => 'Add to queue';

  @override
  String get musicQueued => 'Added to the queue';

  @override
  String get musicAddPlaylist => 'Add to a playlist';

  @override
  String get musicRemovePlaylist => 'Remove from this playlist';

  @override
  String get musicLike => 'Like';

  @override
  String get musicUnlike => 'Remove from liked';

  @override
  String get musicDownload => 'Download to play without internet';

  @override
  String get musicDownloading => 'Downloading…';

  @override
  String get musicDownloaded => 'Downloaded';

  @override
  String get musicDownloadFailed => 'The download failed. Check your internet.';

  @override
  String get musicDownloadRemove => 'Remove the download';

  @override
  String musicGoSinger(String name) {
    return 'Go to $name';
  }

  @override
  String get musicShare => 'Share';

  @override
  String musicShareSinger(String name) {
    return 'Singer: $name';
  }

  @override
  String get musicFailed =>
      'This song didn\'t play. Check your internet and try again.';

  @override
  String get musicRetry => 'Try again';

  @override
  String get musicNewPlaylist => 'New playlist';

  @override
  String get musicPlaylistName => 'Playlist name';

  @override
  String get musicPlaylistNameHint => 'e.g. Songs for family occasions';

  @override
  String get musicCreate => 'Create';

  @override
  String get musicSave => 'Save';

  @override
  String get musicCancel => 'Cancel';

  @override
  String get musicRename => 'Rename';

  @override
  String get musicDelete => 'Delete the playlist';

  @override
  String musicDeleteAsk(String title) {
    return 'Delete the playlist \"$title\"? The songs stay in the app.';
  }

  @override
  String get musicDeleteYes => 'Delete';

  @override
  String musicAddedTo(String title) {
    return 'Added to \"$title\"';
  }

  @override
  String musicAlreadyIn(String title) {
    return 'Already in \"$title\"';
  }

  @override
  String get musicPlaylistFull => 'This playlist is full';

  @override
  String get musicPlaylistLimit => 'You can keep up to 50 playlists';

  @override
  String get musicMyPlaylists => 'My playlists';

  @override
  String get musicNoPlaylists =>
      'No playlists yet. Gather songs you love into your first one.';

  @override
  String get musicLikedEmpty => 'Tap the heart on a song to keep it here.';

  @override
  String get musicRecentEmpty => 'Songs you listen to will appear here.';

  @override
  String get musicDownloadsEmpty =>
      'Songs that may be downloaded have the option in their menu.';

  @override
  String get musicPlaylistEmpty =>
      'This playlist is empty. Choose \"Add to a playlist\" from any song\'s menu.';

  @override
  String get musicFollow => 'Follow';

  @override
  String get musicFollowing => 'Following';

  @override
  String get musicFollowedSingers => 'Singers you follow';

  @override
  String get musicGroup => 'Group';

  @override
  String get musicAboutSinger => 'About';

  @override
  String get musicNotFound => 'This page is no longer available.';

  @override
  String get musicFilter => 'Filter';

  @override
  String musicFilterCount(int n) {
    return 'Filter ($n)';
  }

  @override
  String get musicFilterClear => 'Clear all';

  @override
  String musicFilterShow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Show $n songs',
      one: 'Show 1 song',
      zero: 'No songs match',
    );
    return '$_temp0';
  }

  @override
  String get musicFilterFindSinger => 'Type a singer\'s name';

  @override
  String get musicFieldDecade => 'Decade';

  @override
  String get musicSort => 'Sort';

  @override
  String get musicSortTitle => 'By name';

  @override
  String get musicSortNewest => 'Newest first';

  @override
  String get musicSortOldest => 'Oldest first';

  @override
  String get musicSortAdded => 'Recently added';

  @override
  String get musicNoMatch => 'No song matches this choice.';

  @override
  String get musicClearSearch => 'Clear the search';

  @override
  String get danceHeroTitle => 'Gujarat in step';

  @override
  String get danceHeroBody =>
      'The circle of garba, the sticks of raas, the dances of every village: discover them, catch the beat and join in.';

  @override
  String danceStat(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dances',
      one: '1 dance',
    );
    return '$_temp0';
  }

  @override
  String danceStatLearned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n I know',
      one: '1 I know',
    );
    return '$_temp0';
  }

  @override
  String get dancePractise => 'Catch the beat';

  @override
  String get dancePractiseThis => 'Practise this taal';

  @override
  String get danceLampsTitle => 'Nine lamps for nine nights';

  @override
  String get danceLampsBody => 'Practise for a minute a day and light a lamp.';

  @override
  String danceLampsCount(int n) {
    return '$n of 9 lamps lit';
  }

  @override
  String get danceLampsDone => 'Wonderful! All nine lamps are glowing.';

  @override
  String get danceLampLit => 'Today\'s lamp is lit!';

  @override
  String get danceFeatured => 'In the chowk today';

  @override
  String get danceAll => 'All dances';

  @override
  String get danceAllChip => 'All';

  @override
  String get danceFilterRegion => 'Region';

  @override
  String get danceFilterWho => 'Who dances';

  @override
  String get danceNoMatch => 'No dance matches this choice.';

  @override
  String get danceClearFilters => 'Clear choices';

  @override
  String danceProgress(int total, int seen) {
    return 'You\'ve discovered $seen of $total dances';
  }

  @override
  String get danceProgressAll => 'Wonderful! You\'ve discovered every dance';

  @override
  String get danceProgressNone =>
      'Open a dance to earn its stamp in your passport';

  @override
  String get danceSongsTitle => 'Songs to dance to';

  @override
  String get danceEventsTitle => 'Where to see it or join in';

  @override
  String get danceEmptyTitle => 'Dances are being added';

  @override
  String get danceEmptyBody =>
      'Our team adds each dance after checking it with a reliable source. Meanwhile, practise the beat.';

  @override
  String get danceSuggestTitle => 'Is your village\'s dance missing?';

  @override
  String get danceSuggestBody =>
      'Who dances it, when, and to which instruments: tell us. Our team checks it and adds it.';

  @override
  String get danceSuggestButton => 'Suggest a dance';

  @override
  String get danceTypeGarba => 'Garba';

  @override
  String get danceTypeRaas => 'Raas';

  @override
  String get danceTypeAdivasi => 'Adivasi dance';

  @override
  String get danceTypeWork => 'Dance of work';

  @override
  String get danceTypeDevotional => 'Devotional dance';

  @override
  String get danceTypeTheatre => 'Folk theatre';

  @override
  String get danceTypeOther => 'Other';

  @override
  String get danceFormCircle => 'In a circle';

  @override
  String get danceFormRows => 'In facing rows';

  @override
  String get danceFormPairs => 'In pairs';

  @override
  String get danceFormSeated => 'Sitting';

  @override
  String get danceFormFree => 'Freely';

  @override
  String get danceByWomen => 'Women';

  @override
  String get danceByMen => 'Men';

  @override
  String get danceByEveryone => 'Women and men';

  @override
  String get danceHandsClaps => 'Claps';

  @override
  String get danceHandsSticks => 'Dandiya sticks';

  @override
  String get danceHandsCymbals => 'Manjira cymbals';

  @override
  String get danceHandsPoles => 'Tippani rods';

  @override
  String get danceHandsSwords => 'Swords';

  @override
  String get danceHandsEmpty => 'Nothing';

  @override
  String get dancePaceSlow => 'Slow';

  @override
  String get dancePaceMedium => 'Medium';

  @override
  String get dancePaceFast => 'Fast';

  @override
  String get dancePaceRising => 'Slow, then faster';

  @override
  String get danceFactsTitle => 'At a glance';

  @override
  String get danceFactWho => 'Who dances';

  @override
  String get danceFactForm => 'Formation';

  @override
  String get danceFactHands => 'In the hands';

  @override
  String get danceFactPace => 'Pace';

  @override
  String get danceFactCommunity => 'Community';

  @override
  String get danceFactWhen => 'When';

  @override
  String get danceFactRegion => 'Region';

  @override
  String get danceTaalTitle => 'Taal';

  @override
  String danceTaalBeats(int n) {
    return '$n beats in one round';
  }

  @override
  String get danceStepsTitle => 'How to dance it';

  @override
  String get danceStepsNote =>
      'Steps vary from village to village and teacher to teacher.';

  @override
  String get danceWearTitle => 'What they wear';

  @override
  String get danceInstrumentsTitle => 'Instruments';

  @override
  String get danceSectionHow => 'How it is danced';

  @override
  String get danceSectionPeople => 'Dancers and groups';

  @override
  String get danceWatch => 'Watch and learn';

  @override
  String get danceKnow => 'I know this dance';

  @override
  String get danceKnowMark => 'Learned it? Mark it';

  @override
  String get danceKnowUndo => 'Tap to remove the mark';

  @override
  String get videoMirror => 'Mirror';

  @override
  String get videoMirrorHint =>
      'Swap left and right, to follow along face to face';

  @override
  String get videoSpeed => 'Speed';

  @override
  String get practiceTitle => 'Taal practice';

  @override
  String get practiceIntro => 'Step with the lamps. Clap on the marked ones.';

  @override
  String get practiceStart => 'Start';

  @override
  String get practiceStop => 'Stop';

  @override
  String get practiceTwoClaps => 'Two claps';

  @override
  String get practiceThreeClaps => 'Three claps';

  @override
  String get practicePattern => 'Where to clap';

  @override
  String get practiceMoveClaps =>
      'Tap a lamp to add or remove a clap. Every village and teacher has their own way, so set it to match yours.';

  @override
  String practiceBeatClap(int n) {
    return 'Beat $n, clap';
  }

  @override
  String practiceBeatPlain(int n) {
    return 'Beat $n';
  }

  @override
  String practiceBeats(int n) {
    return 'Beats: $n';
  }

  @override
  String get practiceBeatsMore => 'One more beat';

  @override
  String get practiceBeatsLess => 'One beat less';

  @override
  String practiceTempo(int n) {
    return '$n beats a minute';
  }

  @override
  String get practiceRising => 'Get faster little by little';

  @override
  String get practiceRisingBody => 'Like garba: a slow start, then a whirl.';

  @override
  String get practiceSound => 'Sound';

  @override
  String get practiceSoundOn => 'Turn the sound on';

  @override
  String get practiceSoundOff => 'Turn the sound off';

  @override
  String get practiceBuzz => 'Buzz on every clap';

  @override
  String videoCredit(String by) {
    return 'Video: $by · YouTube';
  }

  @override
  String get videoOpenYouTube => 'Open in YouTube';

  @override
  String get videoBlocked =>
      'This video can\'t play here. You can watch it on YouTube.';

  @override
  String get videoMore => 'More videos';

  @override
  String get danceWatchTitle => 'Watch the dance';

  @override
  String get danceHasVideo => 'With video';

  @override
  String danceGroupAll(int n) {
    return 'See all $n';
  }

  @override
  String get danceGroupLess => 'Show fewer';

  @override
  String get danceMoreLike => 'More like this';

  @override
  String get danceHandsPots => 'Pots';

  @override
  String get danceHandsScarves => 'Handkerchiefs';

  @override
  String get danceHandsProps => 'Props';

  @override
  String get privacyYouTube =>
      'Some videos, such as those of dances and cooking, come from YouTube. When their picture is shown, your IP address reaches YouTube, and when you play one, YouTube\'s terms (youtube.com/t/terms) and Google\'s privacy policy (policies.google.com/privacy) apply.';

  @override
  String get foodHeroTitle => 'Come, sit down to eat';

  @override
  String get foodHeroBody =>
      'From the rotlo of Kathiyawad to the feasts of Surat, the taste of every region on one plate.';

  @override
  String get foodThaliButton => 'Lay your own thali';

  @override
  String get foodSearchHint =>
      'Search a dish, a town or what\'s in your kitchen';

  @override
  String get foodSearchClear => 'Clear search';

  @override
  String get foodFeatured => 'On today\'s plate';

  @override
  String get foodSeasonWinter => 'The taste of winter';

  @override
  String get foodSeasonSummer => 'The taste of summer';

  @override
  String get foodSeasonMonsoon => 'The taste of the monsoon';

  @override
  String get foodSeasonBody => 'Now is the time to eat these.';

  @override
  String get foodRegionsTitle => 'What each region eats';

  @override
  String get foodAll => 'All dishes';

  @override
  String get foodFilterTaste => 'Taste';

  @override
  String get foodFilterSeason => 'Season';

  @override
  String get foodFilterCook => 'With recipe';

  @override
  String get foodFilterVeg => 'Vegetarian';

  @override
  String get foodNoMatch => 'No dish matches this choice.';

  @override
  String get foodDiscovered => 'Stamped in your passport';

  @override
  String get foodEmptyTitle => 'The kitchen is getting ready';

  @override
  String get foodEmptyBody =>
      'Our team adds each dish after checking it with a reliable source.';

  @override
  String get foodEventsTitle => 'Festivals and their flavours';

  @override
  String get foodSuggestTitle => 'Is a dish from your village missing?';

  @override
  String get foodSuggestBody =>
      'Where it is from, when it is made, how your grandmother made it: tell us. Our team checks it and adds it.';

  @override
  String get foodSuggestButton => 'Suggest a dish';

  @override
  String get foodTypeFarsan => 'Farsan and snacks';

  @override
  String get foodTypeBread => 'Rotla, thepla, bhakhri';

  @override
  String get foodTypeShaak => 'Shaak';

  @override
  String get foodTypeDalRice => 'Dal, kadhi, khichdi';

  @override
  String get foodTypeMithai => 'Sweets';

  @override
  String get foodTypeSide => 'Pickles, chutneys, drinks';

  @override
  String get foodTasteSweet => 'Sweet';

  @override
  String get foodTasteHot => 'Hot';

  @override
  String get foodTasteSour => 'Sour';

  @override
  String get foodTasteSalty => 'Salty';

  @override
  String get foodMethodSteamed => 'Steamed';

  @override
  String get foodMethodFried => 'Fried';

  @override
  String get foodMethodRoasted => 'Roasted';

  @override
  String get foodMethodBaked => 'Baked slowly';

  @override
  String get foodMethodSimmered => 'Simmered';

  @override
  String get foodMethodClayPot => 'In a clay pot';

  @override
  String get foodMethodSunned => 'In the sun';

  @override
  String get foodMethodRaw => 'Without cooking';

  @override
  String get foodWinter => 'Winter';

  @override
  String get foodSummer => 'Summer';

  @override
  String get foodMonsoon => 'Monsoon';

  @override
  String get foodVeg => 'Vegetarian';

  @override
  String get foodNonVeg => 'Non-vegetarian';

  @override
  String get foodFactPart => 'Part of the meal';

  @override
  String get foodFactTaste => 'Taste';

  @override
  String get foodFactMethod => 'How it is cooked';

  @override
  String get foodFactRegion => 'Region';

  @override
  String get foodFactSeason => 'Season';

  @override
  String get foodFactDiet => 'Diet';

  @override
  String get foodFactOther => 'Also called';

  @override
  String get foodFactWhen => 'When it is eaten';

  @override
  String get foodWatchTitle => 'Watch it being made';

  @override
  String get foodIngredientsTitle => 'Ingredients';

  @override
  String get foodIngredientsNote =>
      'Every home has its own measure. Tap what you already have.';

  @override
  String get foodShopShare => 'Send what to buy as a list';

  @override
  String get foodStepsTitle => 'How it is made';

  @override
  String get foodCookAlong => 'Cook along';

  @override
  String get foodServedTitle => 'What goes with it';

  @override
  String get foodMoreLike => 'More like this';

  @override
  String get foodSectionCooks => 'The people who make it';

  @override
  String get foodTasted => 'I\'ve tasted it';

  @override
  String get foodTastedMark => 'Tasted it? Mark it';

  @override
  String get foodWant => 'Want to taste';

  @override
  String get foodWantOn => 'On my list';

  @override
  String get foodWantTitle => 'My tasting list';

  @override
  String get foodDabboTitle => 'Your masala dabbo';

  @override
  String get foodDabboBody =>
      'Taste a dish and mark it. Each one fills a cup of your spice box.';

  @override
  String get foodDabboFull => 'Wonderful! Your spice box is full.';

  @override
  String get foodDabboCooked => 'Cooked';

  @override
  String get foodSlotBread => 'Bread';

  @override
  String get foodSlotFarsan => 'Farsan';

  @override
  String get foodSlotShaak => 'Shaak';

  @override
  String get foodSlotDalRice => 'Dal';

  @override
  String get foodSlotMithai => 'Sweet';

  @override
  String get foodSlotSide => 'Pickle';

  @override
  String get foodThaliTitle => 'Your thali';

  @override
  String get foodThaliIntro =>
      'Tap an empty place on the thali and serve a dish.';

  @override
  String get foodThaliSurprise => 'Serve me';

  @override
  String get foodThaliClear => 'Clear the thali';

  @override
  String get foodThaliShare => 'Share the thali';

  @override
  String get foodThaliAnyRegion => 'All Gujarat';

  @override
  String get foodThaliRemove => 'Take off the thali';

  @override
  String get foodThaliPick => 'What shall we serve?';

  @override
  String get foodThaliNone => 'There is no dish for this place yet.';

  @override
  String get foodThaliOpen => 'Read about the dish';

  @override
  String get foodTipKadhi =>
      'With kadhi, tradition pairs a milk sweet: doodhpak or shrikhand.';

  @override
  String get foodTipDal =>
      'With dal, tradition pairs a sweet of wheat: lapsi or ladva.';

  @override
  String get foodTipSeason =>
      'Something here belongs to another season. It is freshest in its own.';

  @override
  String get foodTipComplete =>
      'The thali is laid. Wash your hands and sit down to eat.';

  @override
  String get foodCookStart => 'Start cooking';

  @override
  String get foodCookGather => 'First, gather everything';

  @override
  String get foodCookNext => 'Next';

  @override
  String get foodCookBack => 'Back';

  @override
  String get foodCookDone => 'It\'s ready!';

  @override
  String get foodCookDoneTitle => 'What an aroma!';

  @override
  String get foodCookDoneBody => 'The guest is god. Now serve it.';

  @override
  String get foodCookMark => 'I cooked this';

  @override
  String get foodCookMarked => 'Added to your spice box';

  @override
  String get foodCookNone => 'The method for this dish hasn\'t been added yet.';

  @override
  String get foodTimer => 'Timer';

  @override
  String get foodTimerStart => 'Start timer';

  @override
  String get foodTimerStop => 'Stop timer';

  @override
  String get foodTimerMore => 'One minute more';

  @override
  String get foodTimerLess => 'One minute less';

  @override
  String get foodTimerUp => 'Time\'s up! Check the flame.';

  @override
  String foodStat(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dishes',
      one: '1 dish',
    );
    return '$_temp0';
  }

  @override
  String foodStatTasted(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tasted',
      one: '1 tasted',
    );
    return '$_temp0';
  }

  @override
  String foodProgress(int total, int n) {
    return 'You have tasted $n of $total dishes';
  }

  @override
  String foodCookStep(int total, int n) {
    return 'Step $n of $total';
  }

  @override
  String foodTimerMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String foodThaliCount(int total, int n) {
    return '$n of $total places filled';
  }

  @override
  String foodThaliShareText(String dishes) {
    return 'My Gujarati thali:\n$dishes';
  }

  @override
  String foodThaliPlace(String place) {
    return '$place: empty';
  }

  @override
  String get foodMeasureNote =>
      'Measures are as the recipe gives them. Adjust salt and chilli to taste. Tap an ingredient you already have to tick it.';

  @override
  String get foodToTaste => 'to taste';

  @override
  String get foodHowMany => 'Cooking for how many?';

  @override
  String get foodHowMuch => 'How many times the recipe?';

  @override
  String get foodFewer => 'Fewer';

  @override
  String get foodMore => 'More';

  @override
  String get foodTipsTitle => 'Kitchen tips';

  @override
  String foodRecipeFrom(String name) {
    return 'Measures: $name';
  }

  @override
  String foodPrepTime(int n) {
    return 'Prep $n min';
  }

  @override
  String foodCookTime(int n) {
    return 'Cook $n min';
  }

  @override
  String foodMakes(String what) {
    return 'Makes $what';
  }

  @override
  String foodPeople(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String foodTimes(int n) {
    return '$n×';
  }

  @override
  String get foodUnitCup => 'cup';

  @override
  String get foodUnitTbsp => 'tbsp';

  @override
  String get foodUnitTsp => 'tsp';

  @override
  String get foodUnitG => 'g';

  @override
  String get foodUnitKg => 'kg';

  @override
  String get foodUnitMl => 'ml';

  @override
  String get foodUnitL => 'L';

  @override
  String get foodUnitPiece => '';

  @override
  String get foodUnitPinch => 'pinch';

  @override
  String get foodUnitClove => 'cloves';

  @override
  String get foodUnitInch => 'inch';

  @override
  String get foodUnitHandful => 'handful';

  @override
  String get foodUnitSprig => 'sprigs';

  @override
  String get foodUnitLeaf => 'leaves';

  @override
  String get foodRecipesTitle => 'Make it at home';

  @override
  String get foodRecipesBody =>
      'Recipes with full measures, steps and a video.';

  @override
  String get foodRecipesButton => 'Recipes';

  @override
  String get foodFullRecipe => 'Full recipe';

  @override
  String get stallsButton => 'Famous stalls';

  @override
  String get stallKind => 'Food stall';

  @override
  String get stallsTitle => 'Famous places to eat';

  @override
  String get stallsBody =>
      'Carts and shops running for decades, where Gujarat comes for its favourite food.';

  @override
  String get stallsHomeTitle => 'Where the taste was born';

  @override
  String get stallsEmptyTitle => 'Stalls are being added';

  @override
  String get stallsSearchHint => 'Search a stall, a town or a dish';

  @override
  String get stallsNoMatch => 'No stall matches this choice.';

  @override
  String get stallDishFilter => 'Dish';

  @override
  String get stallWhereTitle => 'Where to eat it';

  @override
  String get stallAllShort => 'All stalls';

  @override
  String stallSince(String year) {
    return 'since $year';
  }

  @override
  String get stallSinceLabel => 'Started';

  @override
  String stallYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get stallAddress => 'Address';

  @override
  String get stallFounder => 'Started by';

  @override
  String get stallRunBy => 'Run today by';

  @override
  String get stallBranches => 'Branches';

  @override
  String get stallFamous => 'What to eat here';

  @override
  String get stallDirections => 'Directions';

  @override
  String get stallNote =>
      'Timings and details can change. Check before you go.';

  @override
  String get stallStory => 'The story of the shop';

  @override
  String get stallDishes => 'Dishes served here';

  @override
  String get stallWatch => 'Watch the stall';

  @override
  String get stallPhotos => 'Photos';

  @override
  String stallNearby(String city) {
    return 'More stalls in $city';
  }

  @override
  String get stallSuggest => 'A famous stall missing? Tell us';

  @override
  String get litEraPragNarsinh => 'Before Narsinh';

  @override
  String get litEraBhakti => 'Age of Bhakti';

  @override
  String get litEraSudharak => 'Age of Reform';

  @override
  String get litEraPandit => 'Age of Scholars';

  @override
  String get litEraGandhi => 'Gandhi Age';

  @override
  String get litEraAnuGandhi => 'After Gandhi';

  @override
  String get litEraAdhunik => 'Modern Age';

  @override
  String get litEraAnuAdhunik => 'Postmodern Age';

  @override
  String get litEraAlsoPragNarsinh => 'Rasa and phagu';

  @override
  String get litEraAlsoBhakti => 'Narsinh\'s age';

  @override
  String get litEraAlsoSudharak => 'Narmad\'s age';

  @override
  String get litEraAlsoPandit => 'Govardhan\'s age';

  @override
  String get litEraAlsoGandhi => 'Truth and simplicity';

  @override
  String get litEraAlsoAnuGandhi => 'An age of poetry';

  @override
  String get litEraAlsoAdhunik => 'New experiments';

  @override
  String get litEraAlsoAnuAdhunik => 'Today\'s voices';

  @override
  String litYears(int from, int to) {
    return '$from–$to';
  }

  @override
  String litYearsSince(int from) {
    return '$from to today';
  }

  @override
  String get litKindWriter => 'Writer';

  @override
  String get litKindWork => 'Work';

  @override
  String get litKindForm => 'Form';

  @override
  String get litKindEra => 'Age';

  @override
  String get litKindAward => 'Award';

  @override
  String get litKindInstitution => 'Institution';

  @override
  String get litFamilyVerse => 'Verse';

  @override
  String get litFamilyFiction => 'Fiction';

  @override
  String get litFamilyStage => 'Stage';

  @override
  String get litFamilyProse => 'Prose';

  @override
  String get litFamilyFolk => 'Folk and children';

  @override
  String get litFamilyScholarship => 'Scholarship';

  @override
  String get litFormPad => 'Pada';

  @override
  String get litFormBhajan => 'Bhajan';

  @override
  String get litFormPrabhatiyu => 'Prabhatiyu';

  @override
  String get litFormGarbi => 'Garbi';

  @override
  String get litFormAkhyan => 'Akhyan';

  @override
  String get litFormRas => 'Rasa';

  @override
  String get litFormPhagu => 'Phagu';

  @override
  String get litFormChhappa => 'Chhappa';

  @override
  String get litFormDuho => 'Duho';

  @override
  String get litFormKhandkavya => 'Khandkavya';

  @override
  String get litFormSonnet => 'Sonnet';

  @override
  String get litFormGeet => 'Geet';

  @override
  String get litFormGhazal => 'Ghazal';

  @override
  String get litFormKavita => 'Poetry';

  @override
  String get litFormNovel => 'Novel';

  @override
  String get litFormShortStory => 'Short story';

  @override
  String get litFormPlay => 'Play';

  @override
  String get litFormBhavai => 'Bhavai';

  @override
  String get litFormEssay => 'Essay';

  @override
  String get litFormHumour => 'Humour';

  @override
  String get litFormAutobiography => 'Autobiography';

  @override
  String get litFormBiography => 'Biography';

  @override
  String get litFormCriticism => 'Criticism';

  @override
  String get litFormChildren => 'Children\'s literature';

  @override
  String get litFormFolk => 'Folk literature';

  @override
  String get litFormTravel => 'Travel writing';

  @override
  String get litFormDictionary => 'Dictionary';

  @override
  String get litFormGrammar => 'Grammar';

  @override
  String get litFormJournalism => 'Journalism';

  @override
  String get litFormTranslation => 'Translation';

  @override
  String get litHeroTitle => 'Gujarati literature';

  @override
  String get litHeroBody =>
      'A thousand years of the pen: from the rasas of Jain monks to Narsinh\'s dawn songs, Saraswatichandra and today\'s ghazals.';

  @override
  String litStatWriters(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n writers',
      one: '1 writer',
      zero: '$n writers',
    );
    return '$_temp0';
  }

  @override
  String litStatWorks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n works',
      one: '1 work',
      zero: '$n works',
    );
    return '$_temp0';
  }

  @override
  String get litWriters => 'Writers';

  @override
  String get litWorks => 'Works';

  @override
  String get litQuiz => 'Who wrote it?';

  @override
  String get litEmptyTitle => 'The pages are still being turned';

  @override
  String get litEmptyBody =>
      'Writers and works appear here once they are checked.';

  @override
  String get litLineTitle => 'Line of the day';

  @override
  String get litLineMeaning => 'Meaning';

  @override
  String litLineBy(String name) {
    return '— $name';
  }

  @override
  String litLineShare(String line, String name) {
    return '$line\n— $name\n\nGujarat Safar';
  }

  @override
  String get litJourneyTitle => 'A journey through the ages';

  @override
  String get litJourneyBody => 'Pick an age to meet its writers and works.';

  @override
  String get litEraOpen => 'Read about this age';

  @override
  String get litEraEmpty => 'Writers of this age are still being added.';

  @override
  String get litClassicsTitle => 'Classics';

  @override
  String get litFirstsTitle => 'Firsts';

  @override
  String get litFirstsBody => 'Things that happened first in Gujarati writing.';

  @override
  String get litFormsTitle => 'Forms of writing';

  @override
  String get litFormsBody =>
      'Pada, akhyan, ghazal, novel: each form has its own ways.';

  @override
  String get litAwardsTitle => 'Literary awards';

  @override
  String get litInstitutionsTitle => 'Literary institutions';

  @override
  String get litQuizCardTitle => 'Who wrote it?';

  @override
  String get litQuizCardBody =>
      'Name the writer from a work, a line or a pen name.';

  @override
  String get litQuizStart => 'Play';

  @override
  String get litShelfTitle => 'My shelf';

  @override
  String litShelfRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n read',
      one: '1 read',
      zero: '$n read',
    );
    return '$_temp0';
  }

  @override
  String litShelfToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to read',
      one: '1 to read',
      zero: '$n to read',
    );
    return '$_temp0';
  }

  @override
  String litShelfLoved(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n favourite writers',
      one: '1 favourite writer',
      zero: '$n favourite writers',
    );
    return '$_temp0';
  }

  @override
  String get litShelfEmpty => 'Tap \"To read\" on a work and it waits here.';

  @override
  String get litMarkRead => 'Read';

  @override
  String get litMarkToRead => 'To read';

  @override
  String get litMarkLoved => 'Favourite';

  @override
  String get litSearchHint => 'Search a name, pen name, work or town';

  @override
  String get litSearchClear => 'Clear search';

  @override
  String get litNoMatch => 'Nothing matches this search.';

  @override
  String get litAllAges => 'All ages';

  @override
  String get litFilterAge => 'Age';

  @override
  String get litFilterForm => 'Form';

  @override
  String get litIndex => 'By letter';

  @override
  String litIndexLetter(String letter) {
    return 'Names starting with $letter';
  }

  @override
  String get litUndated => 'Age not set';

  @override
  String get litFactsPen => 'Pen name';

  @override
  String get litFactsLife => 'Life';

  @override
  String get litFactsBorn => 'Born';

  @override
  String get litFactsAge => 'Age';

  @override
  String get litFactsForms => 'Wrote';

  @override
  String get litFactsBy => 'Written by';

  @override
  String get litFactsYear => 'Year';

  @override
  String get litFactsForm => 'Form';

  @override
  String get litFactsSince => 'Since';

  @override
  String get litFactsFounded => 'Founded';

  @override
  String get litFactsPlace => 'Place';

  @override
  String litLifeSpan(int born, int died) {
    return '$born–$died';
  }

  @override
  String litLifeBorn(int born) {
    return 'born $born';
  }

  @override
  String litLifeDied(int died) {
    return 'died $died';
  }

  @override
  String get litFirstBadge => 'A first';

  @override
  String get litLinesTitle => 'Lines to remember';

  @override
  String get litWorksTitle => 'Works';

  @override
  String get litKnownWorks => 'Known works';

  @override
  String get litLifeLineTitle => 'Life line';

  @override
  String get litLifeLineBorn => 'Born';

  @override
  String get litLifeLineDied => 'Died';

  @override
  String get litAwardsOf => 'Honours';

  @override
  String get litReadOnline => 'Read free online';

  @override
  String get litReadOnlineNote => 'Opens on another website.';

  @override
  String get litSameAge => 'Others of this age';

  @override
  String get litEraWriters => 'Writers of this age';

  @override
  String get litEraWorks => 'Works of this age';

  @override
  String get litFormExamples => 'In this form';

  @override
  String get litPeople => 'Writers linked';

  @override
  String get litOpenWriter => 'About the writer';

  @override
  String get litQuizTitle => 'Who wrote it?';

  @override
  String get litQuizAskWork => 'Who wrote this?';

  @override
  String get litQuizAskLine => 'Whose line is this?';

  @override
  String get litQuizAskPen => 'Whose pen name is this?';

  @override
  String litQuizProgress(int n, int total) {
    return '$n of $total';
  }

  @override
  String get litQuizRight => 'Right!';

  @override
  String litQuizWrong(String name) {
    return 'Answer: $name';
  }

  @override
  String get litQuizNext => 'Next';

  @override
  String get litQuizDone => 'Done!';

  @override
  String litQuizScore(int n, int total) {
    return '$n of $total right';
  }

  @override
  String get litQuizAgain => 'Play again';

  @override
  String get litQuizTooFew => 'Not enough writers yet to play.';

  @override
  String get litQuizOpen => 'Read about the work';

  @override
  String get litQuizPraiseHigh => 'Wonderful! You know your literature.';

  @override
  String get litQuizPraiseMid => 'Good! A little more reading.';

  @override
  String get litQuizPraiseLow => 'A start: meet the writers and play again.';

  @override
  String get litSuggest => 'Missing a writer or work? Tell us';

  @override
  String get litShare => 'Share';

  @override
  String get litReadFailed => 'Couldn\'t open the link';

  @override
  String get litSeeAll => 'See all';

  @override
  String get litAllWriters => 'All writers';

  @override
  String get litAllWorks => 'All works';

  @override
  String get litSuggestTitle => 'Missing a writer or a book?';

  @override
  String get litSuggestBody =>
      'Tell us about a poet, folk song or book from your town: we check it and add it.';

  @override
  String get litSuggestButton => 'Suggest';

  @override
  String get festHeroTitle => 'Festivals of Gujarat';

  @override
  String get festHeroBody =>
      'A festival for every tithi: kites to garba, chariots to village fairs, the whole Gujarati year on one page.';

  @override
  String festStatCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n festivals',
      one: '1 festival',
      zero: '$n festivals',
    );
    return '$_temp0';
  }

  @override
  String festStatFairs(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fairs',
      one: '1 fair',
      zero: '$n fairs',
    );
    return '$_temp0';
  }

  @override
  String get festNextTitle => 'Coming up';

  @override
  String get festNowTitle => 'Around this time';

  @override
  String festNowBody(String month) {
    return 'Festivals that usually fall in $month';
  }

  @override
  String get festYearTitle => 'The Gujarati year';

  @override
  String get festYearBody =>
      'The year starts on Kartak sud 1, the day after Diwali: twelve months, six seasons. Pick a month.';

  @override
  String get festMonthEmpty => 'No festivals added for this month yet.';

  @override
  String get festBigTitle => 'The great festivals';

  @override
  String get festFairsTitle => 'Folk fairs';

  @override
  String get festFairsBody =>
      'Fairs at temples, riversides and village edges, region by region.';

  @override
  String get festVratsTitle => 'Vows and fasts';

  @override
  String get festUtsavsTitle => 'Utsavs: music, dance and travel';

  @override
  String get festFaithsTitle => 'Festivals of every faith';

  @override
  String get festFaithsBody =>
      'Gujarat is home to many faiths and communities.';

  @override
  String get festCalendarTitle => 'Calendar with dates';

  @override
  String get festCalendarBody =>
      'A tithi falls on a different English date each year. Official dates go into the calendar as they are announced.';

  @override
  String get festCalendarButton => 'Open the calendar';

  @override
  String get festAll => 'All festivals';

  @override
  String get festSeeAll => 'See all';

  @override
  String get festEmptyTitle => 'The festival pages are being prepared';

  @override
  String get festEmptyBody =>
      'Every festival is checked against its sources before it appears. Look again soon.';

  @override
  String get festSearchHint => 'Search a festival, fair or place';

  @override
  String get festNoMatch => 'No festival matches this choice.';

  @override
  String get festFilterAll => 'All';

  @override
  String get festMonthAll => 'Every month';

  @override
  String get festOtherDates => 'On English, Hijri or Parsi dates';

  @override
  String get festKindParv => 'Festival';

  @override
  String get festKindVrat => 'Vow';

  @override
  String get festKindMela => 'Fair';

  @override
  String get festKindUtsav => 'Utsav';

  @override
  String get festMonthKartak => 'Kartak';

  @override
  String get festMonthMagshar => 'Magshar';

  @override
  String get festMonthPosh => 'Posh';

  @override
  String get festMonthMaha => 'Maha';

  @override
  String get festMonthFagan => 'Fagan';

  @override
  String get festMonthChaitra => 'Chaitra';

  @override
  String get festMonthVaishakh => 'Vaishakh';

  @override
  String get festMonthJeth => 'Jeth';

  @override
  String get festMonthAshadh => 'Ashadh';

  @override
  String get festMonthShravan => 'Shravan';

  @override
  String get festMonthBhadarvo => 'Bhadarvo';

  @override
  String get festMonthAso => 'Aso';

  @override
  String get festSud => 'sud';

  @override
  String get festVad => 'vad';

  @override
  String get festPunam => 'full moon';

  @override
  String get festAmas => 'new moon';

  @override
  String get festRituVasant => 'Vasant, spring';

  @override
  String get festRituGrishma => 'Grishma, summer';

  @override
  String get festRituVarsha => 'Varsha, monsoon';

  @override
  String get festRituSharad => 'Sharad, autumn';

  @override
  String get festRituHemant => 'Hemant, early winter';

  @override
  String get festRituShishir => 'Shishir, late winter';

  @override
  String get festFaithHindu => 'Hindu';

  @override
  String get festFaithJain => 'Jain';

  @override
  String get festFaithMuslim => 'Muslim';

  @override
  String get festFaithParsi => 'Parsi';

  @override
  String get festFaithChristian => 'Christian';

  @override
  String get festFaithSikh => 'Sikh';

  @override
  String get festCalLunar => 'Gujarati calendar (tithi)';

  @override
  String get festCalSolar => 'The sun\'s path (Makar Sankranti)';

  @override
  String get festCalGregorian => 'English date';

  @override
  String get festCalHijri => 'Hijri calendar';

  @override
  String get festCalParsi => 'Parsi calendar';

  @override
  String get festFactsTitle => 'At a glance';

  @override
  String get festFactWhen => 'Tithi';

  @override
  String get festFactWhenWords => 'When';

  @override
  String get festFactDays => 'How long';

  @override
  String get festFactSeason => 'Season';

  @override
  String get festFactRoughly => 'Usually in';

  @override
  String get festFactCalendar => 'Calendar';

  @override
  String get festFactFaith => 'Faith';

  @override
  String get festFactWhere => 'Where';

  @override
  String get festFactWho => 'Who keeps it';

  @override
  String get festAllGujarat => 'All of Gujarat';

  @override
  String get festDateMoves =>
      'It follows the tithi, so its English date changes every year.';

  @override
  String get festThisYear => 'The next date';

  @override
  String get festNoDateYet =>
      'The next official date isn\'t added yet: look up the tithi in a panchang.';

  @override
  String get festRituals => 'How it is kept';

  @override
  String get festFoods => 'Festival food';

  @override
  String get festPlaces => 'Where to see it';

  @override
  String get festGreeting => 'The greeting';

  @override
  String get festGreetingShare => 'Send the greeting';

  @override
  String get festWords => 'Words to know';

  @override
  String get festTips => 'Before you go';

  @override
  String get festLinks => 'Goes with it';

  @override
  String get festSameMonth => 'More in the same month';

  @override
  String get festSuggestTitle => 'Is a festival or fair missing?';

  @override
  String get festSuggestBody =>
      'Tell us about your village fair, vow or festival: we will check it and add it.';

  @override
  String get festSuggestButton => 'Suggest';

  @override
  String get festQuizTitle => 'Which month?';

  @override
  String get festQuizBody => 'See the festival, name its Gujarati month.';

  @override
  String get festQuizStart => 'Play';

  @override
  String festQuizQuestion(String name) {
    return 'In which Gujarati month is $name?';
  }

  @override
  String get festQuizRight => 'Right!';

  @override
  String festQuizWrong(String month) {
    return 'It falls in $month.';
  }

  @override
  String get festQuizNext => 'Next';

  @override
  String festQuizScore(int right, int total) {
    return '$right of $total right';
  }

  @override
  String get festQuizAgain => 'Play again';

  @override
  String get festQuizDone => 'Well done: you know your Gujarati calendar.';

  @override
  String get festNowMark => 'Now';

  @override
  String get herHeroTitle => 'The heritage of Gujarat';

  @override
  String get herHeroBody =>
      'From Harappan cities to Solanki temples, Sultanate mosques, royal palaces and Gandhi\'s ashram: five thousand years, stone by stone.';

  @override
  String herStatSites(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sites',
      one: '1 site',
      zero: '$n sites',
    );
    return '$_temp0';
  }

  @override
  String herStatUnesco(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n World Heritage',
      one: '1 World Heritage',
      zero: '$n World Heritage',
    );
    return '$_temp0';
  }

  @override
  String get herSearchHint => 'Search a stepwell, fort, temple or town';

  @override
  String get herUnescoTitle => 'UNESCO World Heritage';

  @override
  String get herUnescoBody => 'Gujarat\'s places kept for the whole world.';

  @override
  String herUnescoSince(String year) {
    return 'Listed since $year';
  }

  @override
  String get herTimeTitle => 'A journey through time';

  @override
  String get herTimeBody => 'Pick an age to see what was built in it.';

  @override
  String get herKindsTitle => 'What would you like to see?';

  @override
  String get herRegionsTitle => 'Region by region';

  @override
  String get herFactTitle => 'Did you know?';

  @override
  String get herFactMore => 'Read more';

  @override
  String get herFactNext => 'Another';

  @override
  String get herOldestTitle => 'The oldest';

  @override
  String herYearsOld(String n) {
    return '$n years old';
  }

  @override
  String get herAll => 'All sites';

  @override
  String get herSeeAll => 'See all';

  @override
  String get herEmptyTitle => 'The heritage pages are being prepared';

  @override
  String get herEmptyBody =>
      'Every site is checked against its sources before it appears. Look again soon.';

  @override
  String get herNoMatch => 'No site matches this choice.';

  @override
  String get herFilterAll => 'All';

  @override
  String get herGroupEra => 'By age';

  @override
  String get herGroupRegion => 'By region';

  @override
  String get herGroupKind => 'By kind';

  @override
  String get herOnlyUnesco => 'World Heritage only';

  @override
  String get herSuggestTitle => 'Is a heritage site missing?';

  @override
  String get herSuggestBody =>
      'Tell us about a stepwell, shrine, fort or haveli near you: we will check it and add it.';

  @override
  String get herSuggestButton => 'Suggest';

  @override
  String get herQuizTitle => 'Where is it?';

  @override
  String get herQuizBody => 'See the site, name its town.';

  @override
  String get herQuizStart => 'Play';

  @override
  String herQuizQuestion(String name) {
    return 'Where is $name?';
  }

  @override
  String get herQuizRight => 'Right!';

  @override
  String herQuizWrong(String city) {
    return 'It is in $city.';
  }

  @override
  String get herQuizNext => 'Next';

  @override
  String herQuizScore(int right, int total) {
    return '$right of $total right';
  }

  @override
  String get herQuizAgain => 'Play again';

  @override
  String get herQuizDone => 'Well done: you know Gujarat\'s heritage.';

  @override
  String get herKindArchaeological => 'Ancient sites';

  @override
  String get herKindStepwell => 'Stepwells';

  @override
  String get herKindFort => 'Forts';

  @override
  String get herKindPalace => 'Palaces';

  @override
  String get herKindTemple => 'Temples';

  @override
  String get herKindJainTemple => 'Jain temples';

  @override
  String get herKindMosque => 'Mosques';

  @override
  String get herKindTomb => 'Tombs';

  @override
  String get herKindCaves => 'Caves';

  @override
  String get herKindLake => 'Lakes and tanks';

  @override
  String get herKindMuseum => 'Museums';

  @override
  String get herKindMemorial => 'Memorials and ashrams';

  @override
  String get herKindOldCity => 'Old towns';

  @override
  String get herKindInscription => 'Inscriptions';

  @override
  String get herKindOther => 'Other';

  @override
  String get herEraHarappan => 'Harappan';

  @override
  String get herEraAncient => 'Ancient';

  @override
  String get herEraSolanki => 'Solanki';

  @override
  String get herEraSultanate => 'Sultanate';

  @override
  String get herEraMughal => 'Mughal';

  @override
  String get herEraMaratha => 'Maratha and Gaekwad';

  @override
  String get herEraPrincely => 'Princely and British';

  @override
  String get herEraModern => 'After 1947';

  @override
  String get herEraYearsHarappan => 'about 3000–1500 BCE';

  @override
  String get herEraYearsAncient => 'about 300 BCE – 900 CE';

  @override
  String get herEraYearsSolanki => '940–1304';

  @override
  String get herEraYearsSultanate => '1304–1573';

  @override
  String get herEraYearsMughal => '1573 – about 1750';

  @override
  String get herEraYearsMaratha => '18th–19th century';

  @override
  String get herEraYearsPrincely => '19th century – 1947';

  @override
  String get herEraYearsModern => 'after 1947';

  @override
  String get herStatusUnesco => 'UNESCO World Heritage';

  @override
  String get herStatusUnescoTentative => 'On UNESCO\'s tentative list';

  @override
  String get herStatusNational => 'National monument (ASI)';

  @override
  String get herStatusState => 'State protected monument';

  @override
  String get herFactsTitle => 'At a glance';

  @override
  String get herFactKind => 'What it is';

  @override
  String get herFactEra => 'Age';

  @override
  String get herFactBuilt => 'Built';

  @override
  String get herFactBuiltBy => 'Built by';

  @override
  String get herFactStyle => 'Style';

  @override
  String get herFactMaterial => 'Built of';

  @override
  String get herFactCity => 'Where';

  @override
  String get herFactRegion => 'Region';

  @override
  String get herFactStatus => 'Protected as';

  @override
  String get herFactAge => 'How old';

  @override
  String get herFeatures => 'What to see';

  @override
  String get herStories => 'Legends and stories';

  @override
  String get herDidYouKnow => 'Did you know';

  @override
  String get herTips => 'Before you go';

  @override
  String get herLinks => 'Goes with it';

  @override
  String get herSameEra => 'More from the same age';

  @override
  String get herNearby => 'Heritage nearby';

  @override
  String herKm(String n) {
    return '$n km';
  }

  @override
  String get herMapTitle => 'Heritage on the map';

  @override
  String get herMapBody => 'Tap a dot to open the site.';

  @override
  String get herDirections => 'Directions';

  @override
  String get plHeroTitle => 'Gujarat, place by place';

  @override
  String get plHeroBody =>
      'From the white Rann of Kutch to the forests of the Dangs, from the lions of Gir to the ports on the coast and the goddess on her hill: where to go, when to go and how to get there.';

  @override
  String plStatPlaces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places',
      one: '1 place',
      zero: '$n places',
    );
    return '$_temp0';
  }

  @override
  String plStatDistricts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n districts',
      one: '1 district',
      zero: '$n districts',
    );
    return '$_temp0';
  }

  @override
  String get plSearchHint => 'Search a beach, hill, temple, town or district';

  @override
  String get plAll => 'All places';

  @override
  String get plKindsTitle => 'What do you feel like?';

  @override
  String get plKindsBody =>
      'The sea, the hills, the forest or a temple: pick one.';

  @override
  String get plMonthTitle => 'When to go';

  @override
  String get plMonthBody =>
      'Pick a month to see the places at their best then.';

  @override
  String get plMonthNone => 'No place is noted for this month yet.';

  @override
  String get plNow => 'now';

  @override
  String plGoodInTitle(String month) {
    return 'Good in $month';
  }

  @override
  String get plWondersTitle => 'Gujarat\'s wonders';

  @override
  String get plWondersBody => 'Worth seeing at least once in a lifetime.';

  @override
  String get plBadgesTitle => 'Known and honoured as';

  @override
  String get plBadgesBody =>
      'National parks, Ramsar wetlands, Jyotirlingas: what each means and where they are in Gujarat.';

  @override
  String get plMapTitle => 'Gujarat on the map';

  @override
  String get plMapBody =>
      'Tap a dot to open the place. The colour shows its kind.';

  @override
  String get plFromTitle => 'How far from your city?';

  @override
  String get plFromBody =>
      'Pick a city: a day out, a weekend or a longer trip.';

  @override
  String get plFromNone => 'No place in this range yet.';

  @override
  String get plReachDay => 'Day out (to 60 km)';

  @override
  String get plReachWeekend => 'Weekend (to 150 km)';

  @override
  String get plReachLonger => 'Longer trip';

  @override
  String get plCrowFlies =>
      'Distances are in a straight line; by road it is further.';

  @override
  String get plRegionsTitle => 'Region by region';

  @override
  String get plEmptyTitle => 'The places are being prepared';

  @override
  String get plEmptyBody =>
      'Every place is checked against its sources before it appears. Look again soon.';

  @override
  String get plNoMatch => 'No place matches this choice.';

  @override
  String get plFilterAll => 'All';

  @override
  String get plFilterAnyMonth => 'Any month';

  @override
  String get plGroupKind => 'By kind';

  @override
  String get plGroupRegion => 'By region';

  @override
  String get plGroupName => 'A to Z';

  @override
  String get plSuggestTitle => 'Is a place near you missing?';

  @override
  String get plSuggestBody =>
      'A waterfall, a lake, a hill, a beach or a shrine: tell us. We will check it and add it.';

  @override
  String get plQuizTitle => 'Which district?';

  @override
  String get plQuizBody => 'See the place, name its district.';

  @override
  String plQuizQuestion(String name) {
    return 'Which district is $name in?';
  }

  @override
  String plQuizWrong(String city) {
    return 'It is in $city district.';
  }

  @override
  String get plQuizDone => 'Well done: you know Gujarat.';

  @override
  String get plKindBeach => 'Beaches';

  @override
  String get plKindIsland => 'Islands';

  @override
  String get plKindHill => 'Hills';

  @override
  String get plKindWaterfall => 'Waterfalls';

  @override
  String get plKindLake => 'Lakes';

  @override
  String get plKindDam => 'Dams';

  @override
  String get plKindWildlife => 'Forests and wildlife';

  @override
  String get plKindBirds => 'Birds and wetlands';

  @override
  String get plKindDesert => 'The Rann';

  @override
  String get plKindPilgrim => 'Pilgrim places';

  @override
  String get plKindCity => 'Cities';

  @override
  String get plKindVillage => 'Villages';

  @override
  String get plKindMuseum => 'Museums';

  @override
  String get plKindGarden => 'Gardens and zoos';

  @override
  String get plKindLandmark => 'Landmarks';

  @override
  String get plKindOther => 'Other places';

  @override
  String get plBadgeNationalPark => 'National park';

  @override
  String get plBadgeNationalParkAbout =>
      'The highest protection India gives a forest and its animals.';

  @override
  String get plBadgeSanctuary => 'Sanctuary';

  @override
  String get plBadgeSanctuaryAbout =>
      'An area protected for wild animals or birds.';

  @override
  String get plBadgeRamsar => 'Ramsar site';

  @override
  String get plBadgeRamsarAbout =>
      'A wetland of international importance under the Ramsar Convention of 1971.';

  @override
  String get plBadgeBlueFlag => 'Blue Flag';

  @override
  String get plBadgeBlueFlagAbout =>
      'An international certificate for clean, safe beaches.';

  @override
  String get plBadgeJyotirlinga => 'Jyotirlinga';

  @override
  String get plBadgeJyotirlingaAbout =>
      'One of the twelve Jyotirlingas of Shiva.';

  @override
  String get plBadgeShaktiPeeth => 'Shakti Peetha';

  @override
  String get plBadgeShaktiPeethAbout =>
      'A seat of the Goddess; tradition says a part of Sati\'s body fell here.';

  @override
  String get plBadgeCharDham => 'Char Dham';

  @override
  String get plBadgeCharDhamAbout =>
      'One of the four holy abodes: Badrinath, Dwarka, Puri and Rameswaram.';

  @override
  String get plBadgeConservationReserve => 'Conservation reserve';

  @override
  String get plBadgeConservationReserveAbout =>
      'Land the government keeps for wildlife.';

  @override
  String get plMonth1 => 'Jan';

  @override
  String get plMonth2 => 'Feb';

  @override
  String get plMonth3 => 'Mar';

  @override
  String get plMonth4 => 'Apr';

  @override
  String get plMonth5 => 'May';

  @override
  String get plMonth6 => 'Jun';

  @override
  String get plMonth7 => 'Jul';

  @override
  String get plMonth8 => 'Aug';

  @override
  String get plMonth9 => 'Sep';

  @override
  String get plMonth10 => 'Oct';

  @override
  String get plMonth11 => 'Nov';

  @override
  String get plMonth12 => 'Dec';

  @override
  String get plFactsTitle => 'At a glance';

  @override
  String get plFactKind => 'Kind';

  @override
  String get plFactCity => 'Town';

  @override
  String get plFactDistrict => 'District';

  @override
  String get plFactRegion => 'Region';

  @override
  String get plFactHeight => 'Height';

  @override
  String get plFactArea => 'Area';

  @override
  String plMetres(String n) {
    return '$n m above sea level';
  }

  @override
  String plSqKm(String n) {
    return '$n km²';
  }

  @override
  String get plBestMonths => 'The best months to go';

  @override
  String get plBestNowYes => 'Now is a good time to go';

  @override
  String plBestMonthsSaid(String months) {
    return 'Best months: $months';
  }

  @override
  String get plThingsTitle => 'What to do and see';

  @override
  String get plReachTitle => 'How to get there';

  @override
  String get plNearby => 'Places nearby';

  @override
  String get plNearbyHeritage => 'Heritage nearby';

  @override
  String get plSameKind => 'More like this';

  @override
  String get psHeroTitle => 'Tales and people';

  @override
  String get psHeroBody =>
      'Folk tales Jhaverchand Meghani gathered village by village, complete and in his own words; and the people who shaped Gujarat.';

  @override
  String psStatTales(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tales',
      one: '1 tale',
      zero: '$n tales',
    );
    return '$_temp0';
  }

  @override
  String psStatPeople(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
      zero: '$n people',
    );
    return '$_temp0';
  }

  @override
  String get psSearchHint => 'Search a tale or a person';

  @override
  String get psAllTales => 'All tales';

  @override
  String get psAllPeople => 'All people';

  @override
  String get psEmptyTitle => 'The tales and people are being prepared';

  @override
  String get psEmptyBody =>
      'Every tale is checked against the original book and every person against the sources before they appear. Look again soon.';

  @override
  String get psContinueTitle => 'Continue reading';

  @override
  String psPercentRead(int p) {
    return '$p% read';
  }

  @override
  String get psTaleOfDayTitle => 'Today\'s tale';

  @override
  String get psTaleOfDayBody => 'A new tale every day, from Meghani\'s books.';

  @override
  String get psRead => 'Read';

  @override
  String get psReadAgain => 'Read again';

  @override
  String psMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n min read',
      one: '1 min read',
    );
    return '$_temp0';
  }

  @override
  String get psBooksTitle => 'Treasuries of tales';

  @override
  String get psBooksBody => 'Open a book: every tale inside, in its own order.';

  @override
  String psBookTales(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tales',
      one: '1 tale',
    );
    return '$_temp0';
  }

  @override
  String get psShortTitle => 'Short reads';

  @override
  String get psShortBody => 'Five minutes or less.';

  @override
  String get psFinishedTitle => 'You have read';

  @override
  String psFinishedCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tales read to the end',
      one: '1 tale read to the end',
    );
    return '$_temp0';
  }

  @override
  String get psPeopleTitle => 'People of Gujarat';

  @override
  String get psPeopleBody =>
      'Kings and saints, heroes and scientists: the names Gujarat still remembers.';

  @override
  String get psPersonOfDayTitle => 'Person of the day';

  @override
  String get psRolesTitle => 'Remembered for';

  @override
  String get psRoleFreedom => 'Freedom movement';

  @override
  String get psRoleLeader => 'Public life';

  @override
  String get psRoleSaint => 'Saints';

  @override
  String get psRoleRuler => 'Kings and queens';

  @override
  String get psRoleHero => 'Folk heroes';

  @override
  String get psRoleReformer => 'Social reform';

  @override
  String get psRoleScience => 'Science';

  @override
  String get psRoleBusiness => 'Trade and industry';

  @override
  String get psRoleArts => 'Art and dance';

  @override
  String get psRoleMusic => 'Music';

  @override
  String get psRoleFilm => 'Film and theatre';

  @override
  String get psRoleSports => 'Sport';

  @override
  String get psRoleWriter => 'Literature';

  @override
  String get psAgesTitle => 'Century by century';

  @override
  String get psAgesBody => 'Tap a bead to see who was born in that century.';

  @override
  String psCentury(String n) {
    return '$n century';
  }

  @override
  String get psRegionsTitle => 'Region by region';

  @override
  String get psLegendBadge => 'Figure of legend';

  @override
  String get psSuggestTitle => 'Is a tale or a person missing?';

  @override
  String get psSuggestBody =>
      'Tell us about an old tale from your village or a hero people forget. We will check it against the sources and add it.';

  @override
  String get psQuizTitle => 'Who am I?';

  @override
  String get psQuizBody => 'Read the clues and pick the name.';

  @override
  String psClueBorn(String year) {
    return 'Born: $year';
  }

  @override
  String psClueBornIn(String place) {
    return 'Born in: $place';
  }

  @override
  String psClueRoles(String roles) {
    return 'Remembered for: $roles';
  }

  @override
  String get psQuizRight => 'Right!';

  @override
  String psQuizWrong(String name) {
    return 'It was $name.';
  }

  @override
  String psQuizScore(int score, int total) {
    return '$score of $total right';
  }

  @override
  String get psQuizNext => 'Next';

  @override
  String get psQuizAgain => 'Play again';

  @override
  String get psQuizOpen => 'Read about them';

  @override
  String get psTalesSearchHint => 'Search a tale by name';

  @override
  String get psPeopleSearchHint => 'Search a name or a town';

  @override
  String get psFilterAllBooks => 'All books';

  @override
  String get psFilterAll => 'All';

  @override
  String get psSortBook => 'Book order';

  @override
  String get psSortShort => 'Shortest first';

  @override
  String get psUnreadOnly => 'Not read yet';

  @override
  String get psNoTaleMatch => 'No tale matches this choice.';

  @override
  String get psNoPersonMatch => 'No one matches this choice.';

  @override
  String get psFinishedMark => 'Read';

  @override
  String get psReaderOriginal =>
      'This tale is in its original Gujarati, in Jhaverchand Meghani\'s own words: not a word has been changed or cut.';

  @override
  String get psReaderOriginalEn =>
      'There is no English translation, because a translation would change the original words.';

  @override
  String get psReaderSource =>
      'Text: Gujarati Wikisource. Meghani died in 1947, so these books now belong to everyone (public domain).';

  @override
  String get psReaderOpenSource => 'See the original page';

  @override
  String get psReaderChapters => 'Chapters';

  @override
  String psReaderChapterN(int n) {
    return 'Chapter $n';
  }

  @override
  String get psReaderBigger => 'Larger text';

  @override
  String get psReaderSmaller => 'Smaller text';

  @override
  String get psReaderNext => 'Next tale';

  @override
  String get psReaderPrevious => 'Previous tale';

  @override
  String get psReaderEnd => 'The end';

  @override
  String get psReaderPeople => 'People in this tale';

  @override
  String get psReaderBook => 'From the book';

  @override
  String get psReaderMarkUnread => 'Start again';

  @override
  String get psFactBorn => 'Born';

  @override
  String get psFactDied => 'Died';

  @override
  String get psFactBirthplace => 'Born in';

  @override
  String get psFactRoles => 'Remembered for';

  @override
  String get psFactRegion => 'Region';

  @override
  String psFactLived(int n) {
    return '$n years';
  }

  @override
  String get psFactLife => 'Life';

  @override
  String get psFactBookBy => 'Collected by';

  @override
  String get psFactBookYear => 'First published';

  @override
  String get psFactBookParts => 'Parts';

  @override
  String get psFactBookTales => 'Tales';

  @override
  String get psFactBookTime => 'Reading time';

  @override
  String psHours(String n) {
    return 'about $n hours';
  }

  @override
  String get psWorksTitle => 'What they did';

  @override
  String get psFactsTitle => 'Did you know';

  @override
  String get psLegendsTitle => 'As the legends tell it';

  @override
  String get psLegendsNote => 'These are legends, not history.';

  @override
  String get psLegendNote => 'What we know of this life comes from tradition.';

  @override
  String get psTalesAbout => 'Tales about them';

  @override
  String get psBookTalesTitle => 'The tales inside';

  @override
  String get psSeeAlso => 'See also';

  @override
  String get psSameRole => 'Others remembered for the same';

  @override
  String get lpKindWeave => 'Weaving';

  @override
  String get lpKindEmbroidery => 'Embroidery';

  @override
  String get lpKindPrint => 'Dyeing and printing';

  @override
  String get lpKindPainting => 'Painting';

  @override
  String get lpKindWood => 'Woodwork';

  @override
  String get lpKindStone => 'Stone and gems';

  @override
  String get lpKindMetal => 'Metalwork';

  @override
  String get lpKindClay => 'Clay work';

  @override
  String get lpKindBeads => 'Beadwork';

  @override
  String get lpKindLeather => 'Leatherwork';

  @override
  String get lpKindPaper => 'Paper and kites';

  @override
  String get lpKindFarm => 'Farm produce';

  @override
  String get lpKindSpice => 'Spices and seeds';

  @override
  String get lpKindNatural => 'From nature';

  @override
  String get lpKindIndustry => 'Industry';

  @override
  String get lpAll => 'All products';

  @override
  String get lpHeroTitle => 'Gujarat\'s haat';

  @override
  String get lpHeroBody =>
      'Patola, bandhani, ajrakh, Kesar mangoes and much more: the things each town and village of Gujarat is known for, who makes them, how they are made and how to tell the real one.';

  @override
  String get lpSearchHint => 'Search a product, town or maker';

  @override
  String get lpEmptyTitle => 'The local products pages are being prepared';

  @override
  String get lpEmptyBody =>
      'Gujarat\'s well-known products will show here once they are checked.';

  @override
  String get lpGiTitle => 'GI pride';

  @override
  String get lpGiBody =>
      'Products with a Geographical Indication (GI): only things made or grown in their own area may carry the name.';

  @override
  String lpGiSince(String year) {
    return 'GI since $year';
  }

  @override
  String get lpDayTitle => 'From the haat today';

  @override
  String get lpReadMore => 'Read more';

  @override
  String get lpAnother => 'Another';

  @override
  String get lpKindsTitle => 'What is made';

  @override
  String get lpKindsBody => 'See them by kind.';

  @override
  String get lpRegionsTitle => 'Region by region';

  @override
  String get lpRegionsBody => 'Each region has its own.';

  @override
  String get lpSeasonBody => 'Farm produce in season this month.';

  @override
  String get lpSpotTitle => 'How to tell the real one';

  @override
  String get lpSpotBody => 'What to look for before you buy.';

  @override
  String get lpTastesTitle => 'Tastes to carry home';

  @override
  String get lpTastesBody => 'Foods that keep well, to take as gifts.';

  @override
  String get lpQuizTitle => 'Where is it from?';

  @override
  String get lpQuizBody => 'See a product and pick where it is made.';

  @override
  String get lpQuizDone => 'You know Gujarat\'s haat now!';

  @override
  String get lpSuggestTitle => 'Is a product missing?';

  @override
  String get lpSuggestBody =>
      'Tell us about your town\'s or village\'s special product. We add it after checking.';

  @override
  String get lpOnlyGi => 'GI only';

  @override
  String get lpNoMatch => 'No product matches this choice';

  @override
  String get lpFactKind => 'Kind';

  @override
  String get lpFactGi => 'Geographical Indication';

  @override
  String get lpFactHolder => 'GI held by';

  @override
  String get lpFactTown => 'Where it is made';

  @override
  String get lpFactDistrict => 'District';

  @override
  String get lpFactMakers => 'Who makes it';

  @override
  String get lpFactSince => 'How old';

  @override
  String get lpFactSeason => 'Season';

  @override
  String get lpMaterials => 'What it is made of';

  @override
  String get lpSteps => 'How it is made';

  @override
  String get lpUses => 'Uses';

  @override
  String get lpBuy => 'Where to buy or see it';

  @override
  String get lpLinks => 'Belongs with it';

  @override
  String get lpSameRegion => 'More from the same region';

  @override
  String get lpSameKind => 'More of the same kind';

  @override
  String lpGiNumber(String number) {
    return 'GI no. $number';
  }

  @override
  String lpSeasonTitle(String month) {
    return 'In season in $month';
  }

  @override
  String lpQuizQuestion(String name) {
    return 'Where is $name made?';
  }

  @override
  String lpStatProducts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String lpStatGi(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count with GI',
    );
    return '$_temp0';
  }

  @override
  String get shopTitle => 'Haat bazaar';

  @override
  String get shopHeroTitle => 'Straight from the makers';

  @override
  String get shopHeroBody =>
      'Every piece is handmade by a maker in Gujarat. They set the price, and the money goes straight to them.';

  @override
  String get shopEmptyTitle => 'No makers are selling here yet';

  @override
  String get shopEmptyBody =>
      'Makers are joining one by one. Meanwhile, read about their crafts.';

  @override
  String get shopSeeCrafts => 'See local products';

  @override
  String get shopSearchHint => 'Search an item, maker or village';

  @override
  String get shopNoMatch => 'Nothing matches this search';

  @override
  String get shopAll => 'All';

  @override
  String get shopFreeShipping => 'Free delivery';

  @override
  String get shopShipping => 'Delivery';

  @override
  String get shopItemsTotal => 'Items';

  @override
  String get shopTotal => 'Total';

  @override
  String get shopAddToCart => 'Add to cart';

  @override
  String get shopGoToCart => 'Go to cart';

  @override
  String get shopBuyNow => 'Buy now';

  @override
  String get shopAdded => 'Added to cart';

  @override
  String get shopSoldOut => 'Sold out';

  @override
  String get shopNotForSale => 'Not for sale right now';

  @override
  String shopOnlyLeft(String count) {
    return 'Only $count left';
  }

  @override
  String get shopInStock => 'In stock';

  @override
  String get shopMadeToOrder => 'Made to order';

  @override
  String get shopQty => 'Quantity';

  @override
  String get shopLess => 'One less';

  @override
  String get shopMore => 'One more';

  @override
  String shopBy(String name) {
    return 'by $name';
  }

  @override
  String get shopCartTitle => 'My cart';

  @override
  String get shopCartTooltip => 'Cart';

  @override
  String get shopCartEmptyTitle => 'Your cart is empty';

  @override
  String get shopCartEmptyBody =>
      'Browse the makers\' work in the haat bazaar.';

  @override
  String get shopBrowse => 'Browse the bazaar';

  @override
  String shopFromMaker(String name) {
    return 'From $name';
  }

  @override
  String get shopOneOrderEach =>
      'Each maker gets a separate order, and you pay them directly.';

  @override
  String get shopCheckoutMaker => 'Check out this order';

  @override
  String get shopRemove => 'Remove';

  @override
  String shopProblemTooMany(String count) {
    return 'One order can have at most $count different items.';
  }

  @override
  String get shopProblemUnavailable =>
      'An item is no longer available. Remove it to continue.';

  @override
  String get shopProblemStock => 'Not that many in stock. Lower the quantity.';

  @override
  String get shopProblemClosed => 'This maker is not taking orders right now.';

  @override
  String shopMissingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items are no longer available',
      one: '1 item is no longer available',
    );
    return '$_temp0';
  }

  @override
  String get shopCheckoutTitle => 'Checkout';

  @override
  String get shopStepAddress => 'Address';

  @override
  String get shopStepPayment => 'Payment';

  @override
  String get shopStepReview => 'Review';

  @override
  String get shopSignInTitle => 'Sign in to order';

  @override
  String get shopSignInBody =>
      'Your orders and their progress are kept in your account.';

  @override
  String get shopSignIn => 'Sign in';

  @override
  String get shopAddAddress => 'Add a new address';

  @override
  String get shopAddressName => 'Full name';

  @override
  String get shopAddressPhone => 'Mobile number';

  @override
  String get shopAddressLine1 => 'House no., street, area';

  @override
  String get shopAddressLine2 => 'Landmark (optional)';

  @override
  String get shopAddressCity => 'Village or city';

  @override
  String get shopAddressDistrict => 'District (optional)';

  @override
  String get shopAddressState => 'State';

  @override
  String get shopAddressPin => 'PIN code';

  @override
  String get shopAddressSave => 'Save address';

  @override
  String get shopAddressBad =>
      'Fill in the name, a 10-digit mobile number, the address, the village or city and a 6-digit PIN code.';

  @override
  String get shopAddressHint =>
      'Addresses stay on this phone. Only the one you pick goes to the maker with the order.';

  @override
  String get shopEdit => 'Edit';

  @override
  String get shopPayUpi => 'UPI, straight to the maker';

  @override
  String get shopPayUpiBody =>
      'After you order, your UPI app (GPay, PhonePe, Paytm, BHIM) opens.';

  @override
  String get shopPayCod => 'Cash on delivery';

  @override
  String get shopPayCodBody => 'Pay when the parcel arrives.';

  @override
  String get shopPayCard => 'Card and netbanking';

  @override
  String get shopPayCardSoon => 'Coming soon';

  @override
  String get shopPayNone => 'There is no way to pay this maker yet.';

  @override
  String get shopNote => 'Note for the maker';

  @override
  String get shopNoteHint => 'Size, colour, a gift message…';

  @override
  String shopPlaceOrder(String total) {
    return 'Place order · $total';
  }

  @override
  String get shopPlacing => 'Placing the order…';

  @override
  String get shopPlaceFailed =>
      'The order could not be placed. The price or stock may have changed; check the cart again.';

  @override
  String get shopNext => 'Next';

  @override
  String get shopTerms =>
      'By ordering you buy directly from the maker. Gujarat Safar only connects you.';

  @override
  String get shopOrdersTitle => 'My orders';

  @override
  String get shopOrdersEmptyTitle => 'No orders yet';

  @override
  String get shopOrdersEmptyBody =>
      'When you buy from a maker, the order shows up here.';

  @override
  String shopOrderTitle(String id) {
    return 'Order $id';
  }

  @override
  String get shopOrderPlacedTitle => 'Order placed!';

  @override
  String shopOrderPlacedBody(String name) {
    return '$name has your order. Every step shows up here.';
  }

  @override
  String get shopStatusPlaced => 'Placed';

  @override
  String get shopStatusConfirmed => 'Confirmed';

  @override
  String get shopStatusPacked => 'Packed';

  @override
  String get shopStatusShipped => 'Shipped';

  @override
  String get shopStatusDelivered => 'Delivered';

  @override
  String get shopStatusCancelled => 'Cancelled';

  @override
  String get shopPaymentPending => 'Payment due';

  @override
  String get shopPaymentClaimed => 'Payment being checked';

  @override
  String get shopPaymentPaid => 'Paid';

  @override
  String get shopPaymentRefunded => 'Refunded';

  @override
  String get shopPaymentCodDue => 'Pay when it arrives';

  @override
  String shopPayNowTitle(String amount) {
    return 'Pay $amount';
  }

  @override
  String shopPayNowBody(String name) {
    return 'The money goes straight to $name\'s UPI account. After paying, enter the UPI reference number (UTR) here.';
  }

  @override
  String get shopOpenUpi => 'Open UPI app';

  @override
  String get shopCopyUpi => 'Copy UPI ID';

  @override
  String get shopCopied => 'Copied';

  @override
  String get shopNoUpiApp =>
      'No UPI app was found on this phone. Copy the UPI ID and pay from any UPI app.';

  @override
  String get shopUpiMissing =>
      'The maker\'s UPI ID could not be loaded. Please contact them.';

  @override
  String get shopUtr => 'UPI reference number (UTR)';

  @override
  String get shopUtrHint => 'The 12-digit number in the payment details';

  @override
  String get shopUtrBad => 'Enter 6 to 30 letters or digits.';

  @override
  String get shopIPaid => 'I have paid';

  @override
  String get shopClaimedBody =>
      'The maker or the team will check the payment, then your order moves ahead.';

  @override
  String get shopCancel => 'Cancel order';

  @override
  String get shopCancelAsk => 'Cancel this order?';

  @override
  String get shopCancelYes => 'Yes, cancel';

  @override
  String get shopCancelNo => 'No';

  @override
  String get shopCancelPaidNote =>
      'If you already paid by UPI, contact the maker to get the money back.';

  @override
  String get shopActionFailed => 'That did not work. Please try again.';

  @override
  String get shopDeliverTo => 'Deliver to';

  @override
  String get shopTrackingTitle => 'Parcel tracking';

  @override
  String get shopMakerNote => 'Note from the maker';

  @override
  String get shopYourNote => 'Your note';

  @override
  String shopPlacedOn(String date) {
    return 'Ordered on $date';
  }

  @override
  String shopPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String get shopMethodUpi => 'UPI';

  @override
  String get shopMethodCod => 'Cash on delivery';

  @override
  String get shopSafeTitle => 'Buying with trust';

  @override
  String get shopSafe1 => 'The maker sets the price; there is no middleman.';

  @override
  String get shopSafe2 => 'The team has checked who every maker is.';

  @override
  String get shopSafe3 => 'Follow every step of your order here.';

  @override
  String get shopMeetTitle => 'Meet the maker';

  @override
  String get shopMeetMakersTitle => 'Meet the makers';

  @override
  String get shopBuyFromTitle => 'Buy from the makers';

  @override
  String get shopBuyFromBody =>
      'Pieces by makers of this craft, at the prices they set.';

  @override
  String get shopNoSellersFor =>
      'No maker of this craft sells here yet. Know one? Tell us.';

  @override
  String get shopSuggestMaker => 'Suggest a maker';

  @override
  String get shopVisits => 'Visitors welcome at the workshop';

  @override
  String get shopTakesOrders => 'Takes orders';

  @override
  String get shopShipsIndia => 'Ships across India';

  @override
  String get shopCod => 'Cash on delivery';

  @override
  String get shopWorkshop => 'Workshop address';

  @override
  String get shopDirections => 'Directions';

  @override
  String get shopSeeMaker => 'Maker\'s page';

  @override
  String shopGenerations(String count) {
    return '$count generations';
  }

  @override
  String shopYearsActive(String count) {
    return '$count years at it';
  }

  @override
  String shopLanguages(String langs) {
    return 'Speaks: $langs';
  }

  @override
  String get shopMoreFromMaker => 'More from this maker';

  @override
  String get shopContactHint =>
      'Fix a time by phone or message before you visit.';

  @override
  String get savedChestTitle => 'My treasure chest';

  @override
  String get savedChestBody =>
      'The traditions, places, dishes, makers and stories you love, all in one chest.';

  @override
  String get savedSearchHint => 'Search what you saved';

  @override
  String get savedFilterAll => 'All';

  @override
  String get savedSortNewest => 'Newest first';

  @override
  String get savedSortName => 'By name';

  @override
  String get savedShare => 'Share the list';

  @override
  String get savedShareSubject => 'My Gujarat list';

  @override
  String get savedShareIntro => 'What I saved in Gujarat Safar:';

  @override
  String get savedMine => 'More of mine';

  @override
  String get savedNoMatch => 'Nothing matches this search';

  @override
  String savedOn(String date) {
    return 'Saved $date';
  }

  @override
  String get savedExplore => 'Start exploring';

  @override
  String get savedSwipeHint => 'Swipe left to remove';

  @override
  String savedKindsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kinds',
      one: '1 kind',
    );
    return '$_temp0';
  }

  @override
  String shopBarFrom(String price) {
    return 'From ₹$price';
  }

  @override
  String shopBarMakers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count makers sell it',
      one: '1 maker sells it',
    );
    return '$_temp0';
  }

  @override
  String get shopBarNotYet => 'Not on sale yet';

  @override
  String get shopBarNotYetBody =>
      'Say you want it and we will look for a maker.';

  @override
  String get shopWantIt => 'I want to buy this';

  @override
  String get shopIMakeIt => 'I make this';

  @override
  String shopWantText(String name) {
    return 'I want to buy $name. Please add a maker who sells it in the app.';
  }

  @override
  String shopMakeText(String name) {
    return 'I make $name and would like to sell it in Gujarat Safar. My name and village:';
  }

  @override
  String get shopChooseTitle => 'Choose a maker';

  @override
  String get shopChooseBody => 'Each maker sets their own price.';

  @override
  String get shopSellHereTitle => 'Are you a maker?';

  @override
  String get shopSellHereBody =>
      'Sell your work here. You set the price, the money comes straight to you, no commission.';

  @override
  String get shopSellHere => 'Join to sell here';

  @override
  String get shopSellText =>
      'I am a maker and would like to sell my work in Gujarat Safar. My name, village and what I make:';

  @override
  String get bzTitle => 'Haat bazaar';

  @override
  String get bzByCraft => 'Shop by craft';

  @override
  String bzItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get bzSort => 'Sort';

  @override
  String get bzFilter => 'Filter';

  @override
  String get bzSortRelevance => 'Recommended';

  @override
  String get bzSortLow => 'Price: low to high';

  @override
  String get bzSortHigh => 'Price: high to low';

  @override
  String get bzSortName => 'By name';

  @override
  String get bzPrice => 'Price';

  @override
  String get bzRegion => 'Region';

  @override
  String get bzInStock => 'In stock only';

  @override
  String get bzGiOnly => 'GI products only';

  @override
  String get bzApply => 'Show results';

  @override
  String get bzClear => 'Clear all';

  @override
  String get bzStallsTitle => 'The stalls are being set up';

  @override
  String get bzStallsBody =>
      'Makers are joining one by one, and every price here will be one a maker set. Meanwhile, get to know the crafts behind the items.';

  @override
  String get bzKindEmpty => 'Nothing of this craft is on sale yet.';

  @override
  String get bzCraftsBehind => 'The crafts behind the items';

  @override
  String get bzPromise1 => 'Maker\'s own price';

  @override
  String get bzPromise2 => 'UPI straight to the maker';

  @override
  String get bzPromise3 => 'Cash on delivery where offered';

  @override
  String get bzPromise4 => 'No commission';

  @override
  String get bzSeeAll => 'See all';

  @override
  String get bzOnCraftTitle => 'In the Haat bazaar';

  @override
  String bzOnCraftSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items of this craft are on sale',
      one: '1 item of this craft is on sale',
    );
    return '$_temp0';
  }

  @override
  String get bzOnCraftNone =>
      'Items by this craft\'s makers will be in the Haat bazaar as they join.';

  @override
  String get bzOpen => 'Open the Haat bazaar';

  @override
  String get bzElsewhere => 'On the maker\'s shop';

  @override
  String get bzElsewhereNote =>
      'Not sold in the app yet. Buy it on the maker\'s own shop.';

  @override
  String get bzOpenShop => 'Buy on maker\'s shop';

  @override
  String get bzOpenFailed => 'Could not open the shop page.';

  @override
  String get regionFigDistricts => 'Districts';

  @override
  String get regionFigArea => 'km² of land';

  @override
  String get regionFigPeople => 'people (2011)';

  @override
  String get regionGroupingTitle => 'Which districts';

  @override
  String get regionMapTitle => 'District headquarters on the map';

  @override
  String get regionMapHint => 'Tap a dot to see that district.';

  @override
  String get regionLandTitle => 'The land';

  @override
  String get regionRiversTitle => 'Rivers';

  @override
  String get regionNatureTitle => 'Wildlife and protected areas';

  @override
  String get regionHistoryTitle => 'Through the ages';

  @override
  String get regionSpeechTitle => 'Language and dialects';

  @override
  String get regionDistrictsTitle => 'Districts';

  @override
  String regionDistrictHq(String hq) {
    return 'Headquarters: $hq';
  }

  @override
  String regionDistrictFormed(String date) {
    return 'Formed: $date';
  }

  @override
  String regionDistrictArea(String area) {
    return 'Area: $area km²';
  }

  @override
  String regionDistrictPeople(String people) {
    return 'People: $people (2011 Census)';
  }

  @override
  String get regionCensusNote =>
      'Area and population are from the 2011 Census, the latest full count. Districts that lost land to a newer district show no figures, because the sources give only their older, larger size.';

  @override
  String regionInAppTitle(String region) {
    return '$region in Gujarat Safar';
  }

  @override
  String get regionShelfPeople => 'People';

  @override
  String regionShelfCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      one: '1',
    );
    return '$_temp0';
  }

  @override
  String get regionFactsTitle => 'Did you know?';

  @override
  String get yatraTitle => 'Yatra';

  @override
  String get yatraSubtitle =>
      'Plan where to go in Gujarat, and keep your travels.';

  @override
  String get yatraPrivacy =>
      'Your trips, want-to-go list, visits and diary are kept on this phone. Sign in to back them up (photos stay on the phone).';

  @override
  String get yatraPrivacyBackedUp =>
      'Your trips, want-to-go list, visits and diary notes are backed up to your account. Diary photos stay on this phone only.';

  @override
  String get yatraStartTitle => 'Plan your first yatra';

  @override
  String get yatraNoDate => 'Your next trip has no dates yet';

  @override
  String get yatraStartBody =>
      'Plan places day by day, start from a ready-made yatra below, or keep the places you want to see on a list.';

  @override
  String get yatraBrowsePlaces => 'Browse places';

  @override
  String get yatraNextTrip => 'NEXT TRIP';

  @override
  String yatraMyTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'My trips ($count)',
      one: 'My trip',
    );
    return '$_temp0';
  }

  @override
  String get yatraAllTrips => 'All trips';

  @override
  String get yatraThisMonth => 'This month in Gujarat';

  @override
  String get yatraAllFestivals => 'All festivals';

  @override
  String get yatraThisMonthNote =>
      'Fairs and festivals this month and next. Festivals that follow the tithi move to a different date each year.';

  @override
  String get yatraWishTripName => 'My want-to-go list';

  @override
  String yatraWantTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Want to go ($count)',
      zero: 'Want to go',
    );
    return '$_temp0';
  }

  @override
  String get yatraWantEmpty =>
      'Tap “Want to go” on any place or heritage page and it comes here.';

  @override
  String get yatraWantNote =>
      'After your visit, tap “Stamp my passport” on the place and it moves to your diary.';

  @override
  String get yatraWantRemove => 'Remove from the list';

  @override
  String get yatraWantMakeTrip => 'Make a trip from this list';

  @override
  String yatraBeenTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Been there ($count)',
      zero: 'Been there',
    );
    return '$_temp0';
  }

  @override
  String yatraBeenRegions(int done, int total) {
    return 'Visited in $done of $total regions';
  }

  @override
  String get yatraMapNote =>
      'A hand-made, artistic map: shapes and borders are approximate and not to scale. Regions you\'ve visited are joined by a thread. Tap a region to see it.';

  @override
  String get yatraBeenEmpty =>
      'When you visit a place, tap “Stamp my passport” on its page. Your diary grows here: add your own photo and a note.';

  @override
  String get yatraDiaryOpen => 'Open the diary';

  @override
  String yatraHomeStats(int trips, int visits) {
    String _temp0 = intl.Intl.pluralLogic(
      trips,
      locale: localeName,
      other: '$trips trips',
      one: '1 trip',
      zero: 'No trips yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      visits,
      locale: localeName,
      other: '$visits places visited',
      one: '1 place visited',
      zero: 'no places visited yet',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get profileStatTrips => 'Trips';

  @override
  String get yatraDiaryNoPhoto => 'No photo was added';

  @override
  String get yatraDiarySaved => 'Saved in your diary';

  @override
  String get yatraRemoveVisitTitle => 'Remove this visit?';

  @override
  String get yatraRemoveVisitBody =>
      'The place leaves “Been there”, together with its note, photo and passport stamp.';

  @override
  String get yatraRemoveVisit => 'Remove visit';

  @override
  String get yatraDiaryTitle => 'YATRA DIARY';

  @override
  String get yatraDiaryPhotoHint => 'Add a photo of your own here';

  @override
  String get yatraDiaryGallery => 'From gallery';

  @override
  String get yatraDiaryCamera => 'Take a photo';

  @override
  String get yatraDiaryRemovePhoto => 'Remove photo';

  @override
  String get yatraDiaryNote => 'My note';

  @override
  String get yatraDiaryNoteHint =>
      'Who you went with, what you liked, what you ate…';

  @override
  String get yatraDiarySave => 'Save';

  @override
  String get yatraDiaryOpenPlace => 'Place page';

  @override
  String get yatraDiaryPrivacy =>
      'The photo stays on this phone only and is never uploaded.';

  @override
  String yatraWantFull(int count) {
    return 'The list is full ($count places). Remove one and try again.';
  }

  @override
  String get yatraWantRemoved => 'Removed from Want to go';

  @override
  String get yatraWantAdded => 'Added to Want to go. See it on the Yatra tab.';

  @override
  String get yatraWantOn => 'Want to go ✓';

  @override
  String get yatraWantMark => 'Want to go';

  @override
  String get passportEntryVisits => 'A stamp for every place you visit';

  @override
  String passportShareVisits(int visits, int regions, String names) {
    return 'My Gujarat Safar passport: $visits places visited, in $regions of 6 regions. $names';
  }

  @override
  String get passportEmptyVisits =>
      'Your passport is still empty. At a place in Gujarat, tap “Stamp my passport” on its page to get your first stamp.';

  @override
  String get passportPlanYatra => 'Plan a yatra';

  @override
  String get passportNoteVisits =>
      'Every stamp is a real visit: only places marked “I\'ve been here”. Opening pages in the app earns nothing. A region\'s visa is stamped on the day of your first visit there.';

  @override
  String get msTenVisits => '10 places visited';

  @override
  String get msTwentyFiveVisits => '25 places visited';

  @override
  String get msThreeVisitRegions => 'Visited 3 regions';

  @override
  String get msAllVisitRegions => 'All of Gujarat: visited all 6 regions';

  @override
  String get checksTitle => 'Before you go';

  @override
  String checksWarnings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String get checksAllFine => 'Nothing to warn about for these dates.';

  @override
  String get checksNote =>
      'These checks come from the places\' pages, their map points and your dates. Check timings, fees and rules with the official source before you go.';

  @override
  String get checkNoDates =>
      'Set the trip\'s dates to also check seasons, closures and festivals on the way.';

  @override
  String checkClosed(String stop, int day, String from, String to) {
    return '$stop is closed on day $day: it shuts every year from $from to $to.';
  }

  @override
  String checkOffSeason(String stop, String months, int day) {
    return 'The good months for $stop are $months; day $day falls outside them.';
  }

  @override
  String checkLongDay(int day, int km) {
    return 'Day $day covers about $km km in a straight line. Roads are longer, so start early or split the day.';
  }

  @override
  String checkLongHop(int day, int next, int km) {
    return 'From day $day to day $next is about $km km in a straight line. Keep enough time for the drive.';
  }

  @override
  String get checkPermitGir =>
      'Gir safari: book the permit only on the official site; booking opens three months ahead and fills up fast.';

  @override
  String get checkPermitVelavadar =>
      'Velavadar: book the visit on the forest department\'s official site.';

  @override
  String get checkPermitRann =>
      'White Rann: an entry permit is needed. Indian citizens can get it online on the official site.';

  @override
  String get checkOfficialSite => 'Official site';

  @override
  String get checkLinkFailed => 'Couldn\'t open the website';

  @override
  String get checkHeat =>
      'April to June is very hot, more so in Kutch and Saurashtra. Keep outdoor visits for early morning and evening, and carry water.';

  @override
  String get checkMonsoon =>
      'July to September is the monsoon: paths get slippery and the sea is rough. Check the roads before you go.';

  @override
  String checkFestival(String name) {
    return '$name falls on your dates: expect crowds and busy roads around it.';
  }

  @override
  String get checkTemples =>
      'There are temples on the way: dress modestly, and check darshan timings before you go.';

  @override
  String tripDayKm(int km) {
    return 'about $km km';
  }

  @override
  String get kitTitle => 'Trip toolkit';

  @override
  String get kitPacking => 'Packing';

  @override
  String get kitBudget => 'Budget';

  @override
  String get kitBookings => 'Bookings';

  @override
  String get kitPackingStart => 'Make a list';

  @override
  String get kitBudgetStart => 'Note spending';

  @override
  String get kitBookingsStart => 'Keep PNRs';

  @override
  String kitBookingsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bookings',
      one: '1 booking',
    );
    return '$_temp0';
  }

  @override
  String kitPackedOf(int done, int total) {
    return '$done of $total packed';
  }

  @override
  String get kitPackingIntro =>
      'What to take. The ready-made list comes from the trip\'s months and places; add or remove anything.';

  @override
  String get kitPackingReadyMade => 'Add the ready-made list';

  @override
  String get kitPackingAddMore => 'Check the list again';

  @override
  String get kitPackingWhy =>
      'Without dates it adds things for every season. Temples, wildlife, the desert, beaches or hills add their own things too.';

  @override
  String get kitPackingAddHint => 'Add something else';

  @override
  String get kitAdd => 'Add';

  @override
  String get kitRemove => 'Remove';

  @override
  String get kitSave => 'Save';

  @override
  String get packIdCard => 'ID card (the original)';

  @override
  String get packCharger => 'Phone charger';

  @override
  String get packPowerBank => 'Power bank';

  @override
  String get packMedicines => 'Daily medicines and a first-aid kit';

  @override
  String get packWater => 'Water bottle';

  @override
  String get packCash => 'Some cash (useful in villages)';

  @override
  String get packWoollens => 'Warm clothes: nights get cold';

  @override
  String get packSunHat => 'Sun hat or umbrella';

  @override
  String get packSunscreen => 'Sunscreen';

  @override
  String get packCotton => 'Loose cotton clothes';

  @override
  String get packUmbrella => 'Umbrella or raincoat';

  @override
  String get packRainShoes => 'Shoes that can get wet';

  @override
  String get packTempleClothes => 'Modest clothes for temples';

  @override
  String get packSlipOns => 'Shoes that slip off easily';

  @override
  String get packBinoculars => 'Binoculars';

  @override
  String get packSafariPermit => 'Safari permit (printed or on the phone)';

  @override
  String get packEarthColours => 'Dull, earthy colours for the forest';

  @override
  String get packSunglasses => 'Sunglasses: the white Rann is dazzling';

  @override
  String get packLipBalm => 'Lip balm and moisturiser';

  @override
  String get packRannPermit => 'Rann entry permit';

  @override
  String get packSwimwear => 'A change of clothes for the sea';

  @override
  String get packWalkingShoes => 'Sturdy walking shoes';

  @override
  String get kitTotal => 'Spent in all';

  @override
  String kitPerPerson(String amount) {
    return '$amount each';
  }

  @override
  String kitPerDay(String amount) {
    return '$amount a day';
  }

  @override
  String kitPeople(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get kitEditPeople => 'Who\'s coming';

  @override
  String get kitPeopleNote => 'Every expense is shared equally by everyone.';

  @override
  String get kitPeopleWarn =>
      'Names only. If you take someone off, what they paid moves to the first person.';

  @override
  String get kitMe => 'Me';

  @override
  String kitPersonN(int n) {
    return 'Person $n';
  }

  @override
  String get kitAddPerson => 'Add a person';

  @override
  String kitPaid(String amount) {
    return 'paid $amount';
  }

  @override
  String kitPaidBy(String name) {
    return 'paid by $name';
  }

  @override
  String get kitSettleTitle => 'To settle up';

  @override
  String get kitSettledUp => 'Everyone is even.';

  @override
  String kitOwes(String from, String to, String amount) {
    return '$from pays $to $amount';
  }

  @override
  String get kitByKind => 'Where it went';

  @override
  String get kitNoSpend =>
      'No spending noted yet. Note bus, stay, food, tickets and shopping here.';

  @override
  String get kitAddSpend => 'Add spending';

  @override
  String get kitEditSpend => 'Change spending';

  @override
  String get kitSpendWhat => 'What for';

  @override
  String get kitSpendAmount => 'Amount (rupees)';

  @override
  String get kitWhoPaid => 'Who paid';

  @override
  String get spendTravel => 'Travel';

  @override
  String get spendStay => 'Stay';

  @override
  String get spendFood => 'Food';

  @override
  String get spendTickets => 'Tickets';

  @override
  String get spendShopping => 'Shopping';

  @override
  String get spendOther => 'Other';

  @override
  String get kitBookingsPrivate =>
      'Bookings stay on this phone only; they are not in the account backup. Never write Aadhaar, card or bank numbers here.';

  @override
  String get kitNoBookings =>
      'Keep the PNR of a bus, train or flight, and hotel, safari or permit numbers here, to find them quickly on the way.';

  @override
  String get kitAddBooking => 'Add a booking';

  @override
  String get kitBookingWhat => 'What it is (e.g. Ahmedabad → Bhuj bus)';

  @override
  String get kitBookingRef => 'PNR or booking number';

  @override
  String get kitBookingRefHelp =>
      'The booking number only. Not an ID, card or bank number.';

  @override
  String get kitBookingIdWarn =>
      'This looks like an ID, card or bank number. Don\'t keep it here.';

  @override
  String get kitBookingNote => 'Note (time, place)';

  @override
  String get kitCopyRef => 'Copy the number';

  @override
  String kitCopied(String ref) {
    return 'Copied $ref';
  }

  @override
  String get bookBus => 'Bus';

  @override
  String get bookTrain => 'Train';

  @override
  String get bookFlight => 'Flight';

  @override
  String get bookStay => 'Stay';

  @override
  String get bookSafari => 'Safari';

  @override
  String get bookPermit => 'Permit';

  @override
  String get bookOther => 'Other';

  @override
  String todayBadge(int day) {
    return 'Today · day $day';
  }

  @override
  String get todayOpenTrip => 'Open trip';

  @override
  String get todayNothing => 'Nothing planned for today.';

  @override
  String todaySeenOf(int seen, int total) {
    return '$seen of $total seen';
  }

  @override
  String get todayAllSeen => 'All of today seen. Well done!';

  @override
  String get todayNext => 'Next';

  @override
  String get todayGoNext => 'Go to the next stop';

  @override
  String get todayRoute => 'Today\'s route';

  @override
  String get todaySee => 'Seen it';

  @override
  String get todayUnsee => 'Not seen yet';

  @override
  String get todaySeenSnack => 'Seen, and added to your passport from memory';

  @override
  String get todayAddNote => 'Add a note';

  @override
  String get finderTitle => 'Find a yatra for me';

  @override
  String get finderTile => 'Tell it your days, city and likes';

  @override
  String get finderIntro =>
      'Pick how many days, from where, when and what you like. The app shows ready-made yatras and places within reach that are good that month; pick some and make a trip.';

  @override
  String get finderHowLong => 'How many days';

  @override
  String finderDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get finderDaysMore => '5+ days';

  @override
  String get finderFrom => 'Starting from';

  @override
  String get finderAnywhere => 'Anywhere';

  @override
  String get finderWhen => 'Which month';

  @override
  String get finderLikes => 'What you like';

  @override
  String get finderTemples => 'Temples and tirthas';

  @override
  String get finderWildlife => 'Wildlife and birds';

  @override
  String get finderHeritage => 'Heritage';

  @override
  String get finderNature => 'Hills, falls, lakes';

  @override
  String get finderBeaches => 'Beaches';

  @override
  String get finderDesert => 'Desert';

  @override
  String get finderVillages => 'Villages and museums';

  @override
  String get finderReadyMade => 'Ready-made yatras that fit';

  @override
  String finderPlaces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places',
      one: '1 place',
      zero: 'No places',
    );
    return '$_temp0';
  }

  @override
  String get finderPickHelp =>
      'Tick the places you like, then make a trip below. Pick a city to see distances too.';

  @override
  String get finderKmNote =>
      'Distances are straight lines; roads are longer. Tick the places you like.';

  @override
  String get finderNone =>
      'No place fits this choice. Try more days, another month or other likes.';

  @override
  String finderKm(int km) {
    return 'about $km km';
  }

  @override
  String get finderPick => 'Take on the trip';

  @override
  String finderMakeTrip(int n, int days) {
    return 'Make a $days-day trip with $n places';
  }

  @override
  String finderTripName(int days) {
    return '$days-day Gujarat yatra';
  }

  @override
  String finderTripNameFrom(int days, String city) {
    return '$days days from $city';
  }

  @override
  String get qrShowMenu => 'Share by QR code';

  @override
  String get qrShowTitle => 'Copy this trip to another phone';

  @override
  String get qrShowHelp =>
      'On the other phone open Gujarat Safar: Yatra → Scan a trip. Only the days and places go across; notes, spending and bookings stay on this phone.';

  @override
  String get qrTooBig =>
      'This trip is too big for one QR code. Remove a few places, or share it as text.';

  @override
  String get qrScanTitle => 'Scan a trip';

  @override
  String get qrScanTile => 'Scan family\'s QR code to get the same plan';

  @override
  String get qrScanHelp =>
      'On the other phone open the trip and tap “Share by QR code”, then hold the code inside this frame.';

  @override
  String get qrNotATrip => 'This isn\'t a Gujarat Safar trip code.';

  @override
  String get qrCameraFailed =>
      'Couldn\'t open the camera. Allow camera access in the phone\'s settings.';

  @override
  String qrFoundSummary(int days, int stops) {
    return '$days days · $stops stops';
  }

  @override
  String get qrSave => 'Add to my trips';

  @override
  String get remindTitle => 'Reminders';

  @override
  String get remindBody =>
      'The phone reminds you 3 days before a trip and the evening before, and 2 days before a saved fair or festival.';

  @override
  String get remindRefused =>
      'The phone didn\'t allow notifications. Turn them on for Gujarat Safar in the phone\'s settings.';

  @override
  String remindTripSoonTitle(String title) {
    return 'In 3 days: $title';
  }

  @override
  String get remindTripSoonBody =>
      'Check the packing list, permits and bookings.';

  @override
  String remindTripTomorrowTitle(String title) {
    return 'Tomorrow: $title';
  }

  @override
  String get remindTripTomorrowBody =>
      'Have a good yatra! Charge the phone and save the trip for offline.';

  @override
  String remindFairTitle(String name) {
    return 'In 2 days: $name';
  }

  @override
  String get remindFairBody => 'A fair or festival you saved is coming up.';

  @override
  String get memoryTitle => 'YATRA MEMORIES';

  @override
  String memoryDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String memorySeen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'places seen',
      one: 'place seen',
    );
    return '$_temp0';
  }

  @override
  String memoryRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'regions',
      one: 'region',
    );
    return '$_temp0';
  }

  @override
  String get memoryKm => 'km (straight line)';

  @override
  String get memoryFooter => 'Gujarat Safar · my yatra';

  @override
  String get memoryShare => 'Share the memory';

  @override
  String memoryShareText(String title) {
    return 'My yatra: $title';
  }

  @override
  String get offlineTripMenu => 'Save for offline';

  @override
  String get offlineTripNone =>
      'The regions of this trip\'s places aren\'t known yet. Save them from Profile → Offline regions.';

  @override
  String offlineTripStarted(String regions) {
    return 'Saving for offline: $regions';
  }

  @override
  String get offlineTripDone => 'Trip saved for offline';

  @override
  String offlineTripSome(int ok, int total) {
    return '$ok of $total regions saved. Try again with a better connection.';
  }

  @override
  String get aiThinking => 'AI is planning your yatra…';

  @override
  String get aiThinkingSub =>
      'Looking at distances, good months and closures of your places.';

  @override
  String get aiMark => 'AI';

  @override
  String get aiOff =>
      'AI planning isn\'t available right now, so the app planned it by distance.';

  @override
  String aiLimit(int count) {
    return 'You\'ve used today\'s $count AI plans, so the app planned it by distance. Try AI again tomorrow.';
  }

  @override
  String get aiFailed =>
      'The AI couldn\'t plan it this time, so the app planned it by distance.';

  @override
  String get aiReadyTitle => 'Your yatra is ready';

  @override
  String get aiLeftOut => 'Left out';

  @override
  String get aiCheckNote =>
      'Planned by Google Gemini AI from the app\'s own place data. Check timings, roads and permits before you go.';

  @override
  String get aiOpenTrip => 'Open the trip';

  @override
  String get aiNeedPlaces => 'Add at least two places with a map point first.';

  @override
  String get aiRearrangeMenu => 'Rearrange with AI';

  @override
  String get aiNotesMenu => 'Day notes with AI';

  @override
  String get aiRearrangeTitle => 'AI\'s new plan';

  @override
  String get aiKeepMine => 'Keep mine';

  @override
  String get aiUseThis => 'Use this plan';

  @override
  String get aiNotesDone => 'Notes added to each day.';

  @override
  String get aiFillButton => 'Ideas for free time';

  @override
  String aiFillTitle(int n) {
    return 'Ideas for Day $n';
  }

  @override
  String get aiNoNearby =>
      'No other places from the app are close to this day\'s stops.';

  @override
  String get aiAdd => 'Add';

  @override
  String get aiRearrangeSame =>
      'Your plan is already the best order. The AI kept it, see why below.';

  @override
  String aiRearrangeSaves(int km) {
    return 'Saves about $km km of driving.';
  }

  @override
  String get aiRearrangeBetterOrder =>
      'About the same distance, in a better order for the day.';

  @override
  String get aiChanged => 'Changed';

  @override
  String get aiWhyOff => 'AI isn\'t available right now.';

  @override
  String aiWhyLimit(int count) {
    return 'You\'ve used today\'s $count AI requests on this phone.';
  }

  @override
  String get aiWhyFailed => 'The AI couldn\'t answer this time.';

  @override
  String get aiThenUnchanged => 'Your trip is unchanged; try again later.';

  @override
  String get aiThenNearest => 'Showing the nearest places instead.';

  @override
  String get aiWhatChanged => 'What changed';

  @override
  String aiMoved(String place, int from, int to) {
    return '$place: Day $from → Day $to';
  }

  @override
  String aiReordered(int n) {
    return 'Day $n: new order';
  }

  @override
  String get stampButton => 'Stamp my passport';

  @override
  String get stampManageHint => 'Opens your stamp for this place';

  @override
  String stampCheckedInOn(String date) {
    return 'Checked in · $date';
  }

  @override
  String stampRememberedOn(String date) {
    return 'Visited · $date · from memory';
  }

  @override
  String get stampSheetIntro =>
      'Check in when you are here for a gold stamp, or add a past visit from memory.';

  @override
  String get stampSheetGold => 'You checked in here, so this stamp is gold.';

  @override
  String get stampSheetMemory =>
      'This stamp was added from memory. Check in when you are here to make it gold.';

  @override
  String get stampCheckIn => 'Check in here';

  @override
  String get stampMakeGold => 'Check in now to make it gold';

  @override
  String stampCheckInSub(String km) {
    return 'Gold stamp. Works within $km km of the place. Your location is checked once, on this phone only, and never saved.';
  }

  @override
  String get stampNoPoint =>
      'This page has no map point yet, so check-in isn\'t possible.';

  @override
  String get stampFromMemory => 'I visited before';

  @override
  String get stampFromMemorySub =>
      'A lighter stamp for a past visit. You can turn it gold later by checking in.';

  @override
  String get stampRemove => 'Remove this stamp';

  @override
  String get stampRemoveSub =>
      'Takes the place off your passport and travel diary.';

  @override
  String get stampLocating => 'Finding where you are…';

  @override
  String get stampTooFarTitle => 'Not here yet';

  @override
  String stampTooFar(String km, String radius) {
    return 'You are about $km km away. Check-in works within $radius km of the place. Come back when you are here, or add a past visit from memory.';
  }

  @override
  String get stampOk => 'OK';

  @override
  String get stampServiceOff => 'Turn on location on your phone to check in.';

  @override
  String get stampDenied =>
      'Check-in needs your location once. Allow it to get a gold stamp.';

  @override
  String get stampDeniedForever =>
      'Location is turned off for this app. Allow it in Settings to check in.';

  @override
  String get stampOpenSettings => 'Settings';

  @override
  String get stampFailed =>
      'Couldn\'t find your location. Try again in the open, away from tall walls.';

  @override
  String stampGoldDone(String place) {
    return 'Gold stamp! You checked in at $place.';
  }

  @override
  String stampMemoryDone(String place) {
    return '$place added to your passport from memory.';
  }

  @override
  String get stampKindGold => 'checked in';

  @override
  String get stampKindMemory => 'from memory';

  @override
  String get colUnesco => 'UNESCO World Heritage of Gujarat';

  @override
  String get colStepwells => 'Stepwells (vav)';

  @override
  String get colForts => 'Forts';

  @override
  String get colTemples => 'Temples and pilgrim places';

  @override
  String get colWildlife => 'Wildlife and bird sanctuaries';

  @override
  String get colBeaches => 'Beaches and islands';

  @override
  String get colRoute => 'Yatra';

  @override
  String passportShareCard(int stamps, int regions) {
    return 'My Gujarat Safar passport: $stamps stamps in $regions of 6 regions.';
  }

  @override
  String passportShareDone(String name) {
    return 'I completed $name in my Gujarat Safar passport!';
  }

  @override
  String get passportCompleted => 'COMPLETED';

  @override
  String get passportFigStamps => 'stamps';

  @override
  String get passportFigGold => 'checked in';

  @override
  String get passportFigRegions => 'regions';

  @override
  String get passportFigSets => 'sets done';

  @override
  String get passportNext => 'Next stamps for you';

  @override
  String get passportNextSub =>
      'Places that bring you closest to finishing a set, nearest your latest stamp first.';

  @override
  String get passportRegionsSub =>
      'A region\'s visa is stamped on your first visit there. The count shows how many of its places you have stamped.';

  @override
  String get passportCollections => 'Collections';

  @override
  String get passportCollectionsSub =>
      'Sets made from the app\'s own pages. Stamp every place in a set to earn its seal.';

  @override
  String passportStampSplit(int gold, int memory) {
    return '$gold checked in · $memory from memory';
  }

  @override
  String get passportNoteStamps =>
      'Gold stamps are check-ins: the phone was near the place when you tapped “Check in here”. Outline stamps were added from memory. Your location is checked only at that moment, on this phone, and is never saved or sent.';

  @override
  String get passportHowTitle => 'How your passport works';

  @override
  String get passportHowGold =>
      'At a place, open its page and tap “Stamp my passport” → “Check in here” for a gold stamp.';

  @override
  String get passportHowMemory =>
      'Been somewhere before? Add it with “I visited before” for a lighter stamp.';

  @override
  String get passportHowSets =>
      'Stamps fill your region visas and collections like the stepwells or UNESCO sites. Finish one to get a certificate you can share.';

  @override
  String passportNextFor(String set, int n, int total) {
    return '$set · would be $n of $total';
  }

  @override
  String passportVisaCount(int done, int total) {
    return '$done of $total places';
  }

  @override
  String get artisansHeroTitle => 'The hands behind Gujarat\'s crafts';

  @override
  String get artisansStatMakers => 'makers';

  @override
  String get artisansStatCrafts => 'crafts';

  @override
  String get artisansStatRegions => 'regions';

  @override
  String get artisansSearchHint => 'Search a name, craft or village';

  @override
  String get artisansWhy1 => 'See it made';

  @override
  String get artisansWhy1Body =>
      'Watch the weaving, printing or dyeing by hand.';

  @override
  String get artisansWhy2 => 'Buy direct';

  @override
  String get artisansWhy2Body => 'Pay the maker, with no shop in between.';

  @override
  String get artisansWhy3 => 'Hear the story';

  @override
  String get artisansWhy3Body => 'Learn how a family has kept a craft alive.';

  @override
  String get artisansByCraft => 'Crafts and their makers';

  @override
  String get artisansByCraftSub => 'Tap a craft to see only its makers.';

  @override
  String artisansMakerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count makers',
      one: '1 maker',
    );
    return '$_temp0';
  }

  @override
  String get artisansFind => 'Find a maker';

  @override
  String get artisansFilterShips => 'Ships across India';

  @override
  String get artisansFilterWorks => 'Has works to see';

  @override
  String get artisansClear => 'Clear';

  @override
  String artisansWorks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count works',
      one: '1 work',
    );
    return '$_temp0';
  }

  @override
  String artisansGenerations(int count) {
    return '$count generations';
  }

  @override
  String artisansYears(int count) {
    return '$count years at the craft';
  }

  @override
  String get artisansVisitTitle => 'Visiting a workshop';

  @override
  String get artisansVisitSub =>
      'Most workshops are family homes. A little care makes the visit good for everyone.';

  @override
  String get artisansTip1 =>
      'Call or message before you go, and say when you will arrive.';

  @override
  String get artisansTip2 =>
      'Take off your shoes where the family does, and keep the visit short if work is on.';

  @override
  String get artisansTip3 => 'Ask before photographing people or new designs.';

  @override
  String get artisansTip4 =>
      'A piece can take days or weeks by hand. Bargain gently, if at all.';

  @override
  String get artisansTip5 => 'Small workshops may take only cash or UPI.';

  @override
  String get artisansAddTitle => 'Know a maker? Are you one?';

  @override
  String get artisansAddBody =>
      'Tell us about them. Our team asks the artisan first, and a profile goes up only with their agreement.';

  @override
  String get artisansAddButton => 'Suggest an artisan';

  @override
  String get artisanAtGlance => 'AT A GLANCE';

  @override
  String get artisanFactPlace => 'Village';

  @override
  String get artisanFactRegion => 'Region';

  @override
  String get artisanFactYears => 'At the craft';

  @override
  String get artisanFactFamily => 'Family';

  @override
  String get artisanFactWorks => 'Works';

  @override
  String get artisanFactLanguages => 'Speaks';

  @override
  String get artisanForSale => 'Works for sale';

  @override
  String artisanForSaleSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces in the Haat bazaar, with their prices.',
      one: '1 piece in the Haat bazaar, with its price.',
    );
    return '$_temp0';
  }

  @override
  String get artisanAllInBazaar => 'See everything in the Haat bazaar';

  @override
  String get artisanMoreWorks => 'More of their works';

  @override
  String get artisanMoreMakers => 'More makers to meet';
}
