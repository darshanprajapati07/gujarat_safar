import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('gu'),
  ];

  /// Primary brand name. Must always remain 'ગુજરાત સફર'.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફર'**
  String get appName;

  /// No description provided for @onboardingSkip.
  ///
  /// In gu, this message translates to:
  /// **'છોડો'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In gu, this message translates to:
  /// **'શરૂ કરો'**
  String get onboardingStart;

  /// No description provided for @onboardingPageOf.
  ///
  /// In gu, this message translates to:
  /// **'પાનું {current} / {total}'**
  String onboardingPageOf(int current, int total);

  /// No description provided for @onboarding1Title.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતને ફરીથી શોધો'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In gu, this message translates to:
  /// **'દરેક ખૂણાની પરંપરા, કળા અને વાર્તાઓ, એક જ જગ્યાએ.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In gu, this message translates to:
  /// **'કળા પાછળના લોકોને મળો'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In gu, this message translates to:
  /// **'દરેક પરંપરા પાછળ એક કારીગર અને એક પરિવાર છે. તેમની વાર્તા જાણો.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In gu, this message translates to:
  /// **'તમારી ગુજરાત સફર શરૂ કરો'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળો સાચવો, વાર્તાઓ જુઓ અને તમારી પોતાની સફરનો નકશો બનાવો.'**
  String get onboarding3Body;

  /// No description provided for @navHome.
  ///
  /// In gu, this message translates to:
  /// **'હોમ'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In gu, this message translates to:
  /// **'શોધો'**
  String get navExplore;

  /// No description provided for @navJourney.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા'**
  String get navJourney;

  /// No description provided for @navSaved.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલું'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In gu, this message translates to:
  /// **'પ્રોફાઇલ'**
  String get navProfile;

  /// No description provided for @comingSoonBody.
  ///
  /// In gu, this message translates to:
  /// **'આ વિભાગ ટૂંક સમયમાં આવશે.'**
  String get comingSoonBody;

  /// No description provided for @commonLoading.
  ///
  /// In gu, this message translates to:
  /// **'લોડ થઈ રહ્યું છે'**
  String get commonLoading;

  /// No description provided for @homeGreeting.
  ///
  /// In gu, this message translates to:
  /// **'નમસ્તે'**
  String get homeGreeting;

  /// No description provided for @homeHeadline.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતને ફરીથી શોધો'**
  String get homeHeadline;

  /// No description provided for @homeSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'પરંપરા, કળા, કારીગર કે સ્થળ શોધો'**
  String get homeSearchHint;

  /// No description provided for @homeExploreTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત શોધો'**
  String get homeExploreTitle;

  /// No description provided for @homeSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું જુઓ'**
  String get homeSeeAll;

  /// No description provided for @homeSectionStories.
  ///
  /// In gu, this message translates to:
  /// **'ખાસ વાર્તા'**
  String get homeSectionStories;

  /// No description provided for @homeSectionCrafts.
  ///
  /// In gu, this message translates to:
  /// **'ખાસ કળા'**
  String get homeSectionCrafts;

  /// No description provided for @homeSectionArtisans.
  ///
  /// In gu, this message translates to:
  /// **'ખાસ કારીગર'**
  String get homeSectionArtisans;

  /// No description provided for @homeSectionPlaces.
  ///
  /// In gu, this message translates to:
  /// **'ખાસ સ્થળ'**
  String get homeSectionPlaces;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'વાર્તાઓ ભેગી થઈ રહી છે'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના દરેક ખૂણેથી કળા, કારીગરો અને વાર્તાઓ ઉમેરાઈ રહ્યાં છે. જલ્દી પાછા આવજો.'**
  String get homeEmptyBody;

  /// No description provided for @homeJourneyTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારી ગુજરાત યાત્રા'**
  String get homeJourneyTitle;

  /// No description provided for @homeJourneyBody.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ પ્રમાણે યાત્રા ગોઠવો, તૈયાર યાત્રા પસંદ કરો, અને જ્યાં ગયા તે સ્થળો ડાયરીમાં સાચવો.'**
  String get homeJourneyBody;

  /// No description provided for @homeJourneyOpen.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા ખોલો'**
  String get homeJourneyOpen;

  /// No description provided for @homeLoadError.
  ///
  /// In gu, this message translates to:
  /// **'સામગ્રી લોડ થઈ શકી નહીં'**
  String get homeLoadError;

  /// No description provided for @homeRetry.
  ///
  /// In gu, this message translates to:
  /// **'ફરી પ્રયત્ન કરો'**
  String get homeRetry;

  /// No description provided for @catCrafts.
  ///
  /// In gu, this message translates to:
  /// **'હસ્તકલા'**
  String get catCrafts;

  /// No description provided for @catFolkMusic.
  ///
  /// In gu, this message translates to:
  /// **'લોકસંગીત'**
  String get catFolkMusic;

  /// No description provided for @catFolkDance.
  ///
  /// In gu, this message translates to:
  /// **'લોકનૃત્ય'**
  String get catFolkDance;

  /// No description provided for @catFood.
  ///
  /// In gu, this message translates to:
  /// **'ખાણીપીણી'**
  String get catFood;

  /// No description provided for @catLiterature.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્ય'**
  String get catLiterature;

  /// No description provided for @catFestivals.
  ///
  /// In gu, this message translates to:
  /// **'તહેવારો'**
  String get catFestivals;

  /// No description provided for @catHeritage.
  ///
  /// In gu, this message translates to:
  /// **'વારસો'**
  String get catHeritage;

  /// No description provided for @catPlaces.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળો'**
  String get catPlaces;

  /// No description provided for @catPeople.
  ///
  /// In gu, this message translates to:
  /// **'લોકો અને વાર્તાઓ'**
  String get catPeople;

  /// No description provided for @catLocalProducts.
  ///
  /// In gu, this message translates to:
  /// **'સ્થાનિક વસ્તુઓ'**
  String get catLocalProducts;

  /// No description provided for @exploreTitle.
  ///
  /// In gu, this message translates to:
  /// **'શોધો'**
  String get exploreTitle;

  /// No description provided for @exploreSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની પરંપરાઓ, કળા અને લોકોને જાણો.'**
  String get exploreSubtitle;

  /// No description provided for @exploreCategoriesTitle.
  ///
  /// In gu, this message translates to:
  /// **'શ્રેણીઓ'**
  String get exploreCategoriesTitle;

  /// No description provided for @exploreRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get exploreRegionsTitle;

  /// No description provided for @regionKutch.
  ///
  /// In gu, this message translates to:
  /// **'કચ્છ'**
  String get regionKutch;

  /// No description provided for @regionNorthGujarat.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્તર ગુજરાત'**
  String get regionNorthGujarat;

  /// No description provided for @regionCentralGujarat.
  ///
  /// In gu, this message translates to:
  /// **'મધ્ય ગુજરાત'**
  String get regionCentralGujarat;

  /// No description provided for @regionEastGujarat.
  ///
  /// In gu, this message translates to:
  /// **'પૂર્વ ગુજરાત (પંચમહાલ)'**
  String get regionEastGujarat;

  /// No description provided for @regionSaurashtra.
  ///
  /// In gu, this message translates to:
  /// **'સૌરાષ્ટ્ર'**
  String get regionSaurashtra;

  /// No description provided for @regionSouthGujarat.
  ///
  /// In gu, this message translates to:
  /// **'દક્ષિણ ગુજરાત'**
  String get regionSouthGujarat;

  /// No description provided for @exploreEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'સામગ્રી ભેગી થઈ રહી છે'**
  String get exploreEmptyTitle;

  /// No description provided for @categoryEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'આ વિભાગમાં ચકાસેલી માહિતી ઉમેરાઈ રહી છે. જલ્દી પાછા આવજો.'**
  String get categoryEmptyBody;

  /// No description provided for @regionEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'આ પ્રદેશની ચકાસેલી કળા, લોકો અને વાર્તાઓ ઉમેરાઈ રહી છે. જલ્દી પાછા આવજો.'**
  String get regionEmptyBody;

  /// No description provided for @searchFieldHint.
  ///
  /// In gu, this message translates to:
  /// **'શોધો'**
  String get searchFieldHint;

  /// No description provided for @searchClear.
  ///
  /// In gu, this message translates to:
  /// **'સાફ કરો'**
  String get searchClear;

  /// No description provided for @searchPromptTitle.
  ///
  /// In gu, this message translates to:
  /// **'શું શોધવું છે?'**
  String get searchPromptTitle;

  /// No description provided for @searchPromptBody.
  ///
  /// In gu, this message translates to:
  /// **'કળા, કારીગર કે સ્થળનું નામ લખો, અથવા નીચેની શ્રેણી પસંદ કરો.'**
  String get searchPromptBody;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In gu, this message translates to:
  /// **'કંઈ મળ્યું નહીં'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsBody.
  ///
  /// In gu, this message translates to:
  /// **'“{query}” માટે પરિણામ મળ્યું નથી. બીજા શબ્દથી શોધો અથવા શ્રેણીઓ જુઓ. સામગ્રી હજી ઉમેરાઈ રહી છે.'**
  String searchNoResultsBody(String query);

  /// No description provided for @searchError.
  ///
  /// In gu, this message translates to:
  /// **'શોધ થઈ શકી નહીં'**
  String get searchError;

  /// No description provided for @regionOverline.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતનો પ્રદેશ'**
  String get regionOverline;

  /// No description provided for @regionDraftBadge.
  ///
  /// In gu, this message translates to:
  /// **'ડ્રાફ્ટ · ચકાસણી બાકી'**
  String get regionDraftBadge;

  /// No description provided for @regionSectionArtisans.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરો'**
  String get regionSectionArtisans;

  /// No description provided for @regionSectionStories.
  ///
  /// In gu, this message translates to:
  /// **'વાર્તાઓ'**
  String get regionSectionStories;

  /// No description provided for @regionOtherRegions.
  ///
  /// In gu, this message translates to:
  /// **'બીજા પ્રદેશો શોધો'**
  String get regionOtherRegions;

  /// No description provided for @cultureSectionAbout.
  ///
  /// In gu, this message translates to:
  /// **'પરિચય'**
  String get cultureSectionAbout;

  /// No description provided for @cultureSectionHistory.
  ///
  /// In gu, this message translates to:
  /// **'ઇતિહાસ'**
  String get cultureSectionHistory;

  /// No description provided for @cultureSectionHowMade.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે બને છે'**
  String get cultureSectionHowMade;

  /// No description provided for @cultureSectionSignificance.
  ///
  /// In gu, this message translates to:
  /// **'સાંસ્કૃતિક મહત્વ'**
  String get cultureSectionSignificance;

  /// No description provided for @cultureSectionMaker.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરને મળો'**
  String get cultureSectionMaker;

  /// No description provided for @cultureSectionProducts.
  ///
  /// In gu, this message translates to:
  /// **'સંબંધિત વસ્તુઓ'**
  String get cultureSectionProducts;

  /// No description provided for @cultureSectionPlaces.
  ///
  /// In gu, this message translates to:
  /// **'સંબંધિત સ્થળો'**
  String get cultureSectionPlaces;

  /// No description provided for @cultureSectionStories.
  ///
  /// In gu, this message translates to:
  /// **'સંબંધિત વાર્તાઓ'**
  String get cultureSectionStories;

  /// No description provided for @cultureSectionReferences.
  ///
  /// In gu, this message translates to:
  /// **'સ્ત્રોતો'**
  String get cultureSectionReferences;

  /// No description provided for @cultureSave.
  ///
  /// In gu, this message translates to:
  /// **'સાચવો'**
  String get cultureSave;

  /// No description provided for @cultureUnsave.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલું કાઢો'**
  String get cultureUnsave;

  /// No description provided for @share.
  ///
  /// In gu, this message translates to:
  /// **'શેર કરો'**
  String get share;

  /// No description provided for @shareInvite.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની જીવંત સંસ્કૃતિ ગુજરાત સફર પર શોધો.'**
  String get shareInvite;

  /// No description provided for @shareFailed.
  ///
  /// In gu, this message translates to:
  /// **'શેર કરી શકાયું નહીં'**
  String get shareFailed;

  /// No description provided for @cultureNotFoundTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ પાનું મળ્યું નથી'**
  String get cultureNotFoundTitle;

  /// No description provided for @cultureNotFoundBody.
  ///
  /// In gu, this message translates to:
  /// **'આ સામગ્રી હજી ઉપલબ્ધ નથી અથવા દૂર કરવામાં આવી છે.'**
  String get cultureNotFoundBody;

  /// No description provided for @artisanOverline.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર'**
  String get artisanOverline;

  /// No description provided for @artisanSectionStory.
  ///
  /// In gu, this message translates to:
  /// **'તેમની વાર્તા'**
  String get artisanSectionStory;

  /// No description provided for @artisanSectionFamily.
  ///
  /// In gu, this message translates to:
  /// **'પારિવારિક પરંપરા'**
  String get artisanSectionFamily;

  /// No description provided for @artisanSectionLearned.
  ///
  /// In gu, this message translates to:
  /// **'કળા કેવી રીતે શીખ્યા'**
  String get artisanSectionLearned;

  /// No description provided for @artisanSectionGallery.
  ///
  /// In gu, this message translates to:
  /// **'તેમનું કામ'**
  String get artisanSectionGallery;

  /// No description provided for @artisanSectionCrafts.
  ///
  /// In gu, this message translates to:
  /// **'તેમની કળા'**
  String get artisanSectionCrafts;

  /// No description provided for @artisanSectionProducts.
  ///
  /// In gu, this message translates to:
  /// **'તેમની બનાવટો'**
  String get artisanSectionProducts;

  /// No description provided for @artisanSectionContact.
  ///
  /// In gu, this message translates to:
  /// **'સંપર્ક કરો'**
  String get artisanSectionContact;

  /// No description provided for @artisanContactNote.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરની સંમતિથી તેમની સંપર્ક માહિતી અહીં દર્શાવી છે.'**
  String get artisanContactNote;

  /// No description provided for @artisanCall.
  ///
  /// In gu, this message translates to:
  /// **'ફોન કરો'**
  String get artisanCall;

  /// No description provided for @artisanWhatsApp.
  ///
  /// In gu, this message translates to:
  /// **'WhatsApp'**
  String get artisanWhatsApp;

  /// No description provided for @artisanEmail.
  ///
  /// In gu, this message translates to:
  /// **'ઈમેઇલ'**
  String get artisanEmail;

  /// No description provided for @artisanWebsite.
  ///
  /// In gu, this message translates to:
  /// **'વેબસાઇટ'**
  String get artisanWebsite;

  /// No description provided for @artisanContactFailed.
  ///
  /// In gu, this message translates to:
  /// **'આ ખોલી શકાયું નથી'**
  String get artisanContactFailed;

  /// No description provided for @artisanGenerations.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} પેઢી} other{{count} પેઢી}}'**
  String artisanGenerations(int count);

  /// No description provided for @artisanYears.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} વર્ષનો અનુભવ} other{{count} વર્ષનો અનુભવ}}'**
  String artisanYears(int count);

  /// No description provided for @productOverline.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તુ'**
  String get productOverline;

  /// No description provided for @productSectionMaterials.
  ///
  /// In gu, this message translates to:
  /// **'સામગ્રી'**
  String get productSectionMaterials;

  /// No description provided for @productSectionMaking.
  ///
  /// In gu, this message translates to:
  /// **'બનાવવાની પ્રક્રિયા'**
  String get productSectionMaking;

  /// No description provided for @productSectionBackground.
  ///
  /// In gu, this message translates to:
  /// **'સાંસ્કૃતિક પૃષ્ઠભૂમિ'**
  String get productSectionBackground;

  /// No description provided for @productSectionPhotos.
  ///
  /// In gu, this message translates to:
  /// **'વધુ ફોટા'**
  String get productSectionPhotos;

  /// No description provided for @productSectionMaker.
  ///
  /// In gu, this message translates to:
  /// **'બનાવનાર કારીગર'**
  String get productSectionMaker;

  /// No description provided for @productSectionCraft.
  ///
  /// In gu, this message translates to:
  /// **'સંબંધિત કળા'**
  String get productSectionCraft;

  /// No description provided for @productAvailable.
  ///
  /// In gu, this message translates to:
  /// **'ઉપલબ્ધ'**
  String get productAvailable;

  /// No description provided for @productMadeToOrder.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર મુજબ બને છે'**
  String get productMadeToOrder;

  /// No description provided for @productUnavailable.
  ///
  /// In gu, this message translates to:
  /// **'હાલ ઉપલબ્ધ નથી'**
  String get productUnavailable;

  /// No description provided for @productContactHint.
  ///
  /// In gu, this message translates to:
  /// **'ખરીદી કે પૂછપરછ માટે કારીગરનો સીધો સંપર્ક કરો.'**
  String get productContactHint;

  /// No description provided for @videoOverline.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ'**
  String get videoOverline;

  /// No description provided for @storyOverline.
  ///
  /// In gu, this message translates to:
  /// **'વાર્તા'**
  String get storyOverline;

  /// No description provided for @videoWatchProcess.
  ///
  /// In gu, this message translates to:
  /// **'પ્રક્રિયા જુઓ'**
  String get videoWatchProcess;

  /// No description provided for @videoWatchArtisan.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ જુઓ'**
  String get videoWatchArtisan;

  /// No description provided for @videoPlay.
  ///
  /// In gu, this message translates to:
  /// **'ચલાવો'**
  String get videoPlay;

  /// No description provided for @videoPause.
  ///
  /// In gu, this message translates to:
  /// **'થોભાવો'**
  String get videoPause;

  /// No description provided for @videoFullscreen.
  ///
  /// In gu, this message translates to:
  /// **'પૂર્ણ સ્ક્રીન'**
  String get videoFullscreen;

  /// No description provided for @videoCloseFullscreen.
  ///
  /// In gu, this message translates to:
  /// **'પૂર્ણ સ્ક્રીન બંધ કરો'**
  String get videoCloseFullscreen;

  /// No description provided for @videoLoadFailed.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ ચાલી શક્યો નહીં'**
  String get videoLoadFailed;

  /// No description provided for @videoNoSource.
  ///
  /// In gu, this message translates to:
  /// **'આ વિડિઓ હજી ઉપલબ્ધ નથી'**
  String get videoNoSource;

  /// No description provided for @videoTranscript.
  ///
  /// In gu, this message translates to:
  /// **'લખાણ (ટ્રાન્સક્રિપ્ટ)'**
  String get videoTranscript;

  /// No description provided for @videoRelatedTo.
  ///
  /// In gu, this message translates to:
  /// **'સંબંધિત'**
  String get videoRelatedTo;

  /// No description provided for @storySectionVideos.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ'**
  String get storySectionVideos;

  /// No description provided for @journeySubtitle.
  ///
  /// In gu, this message translates to:
  /// **'તમે જે જુઓ છો તે અહીં તમારી સફરની ડાયરીમાં જોડાતું જાય છે.'**
  String get journeySubtitle;

  /// No description provided for @journeyProgress.
  ///
  /// In gu, this message translates to:
  /// **'{explored} / {total} પ્રદેશ શોધ્યા'**
  String journeyProgress(int explored, int total);

  /// No description provided for @journeyRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારી સફરનો નકશો'**
  String get journeyRegionsTitle;

  /// No description provided for @journeyThreadNote.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતનો હાથે બનાવેલો કલાત્મક નકશો: આકાર અને સરહદો અંદાજિત છે, માપ મુજબ નથી. પ્રદેશ જોવા તેના પર ટૅપ કરો.'**
  String get journeyThreadNote;

  /// No description provided for @journeyRegionExplored.
  ///
  /// In gu, this message translates to:
  /// **'શોધ્યું'**
  String get journeyRegionExplored;

  /// No description provided for @journeyRegionPending.
  ///
  /// In gu, this message translates to:
  /// **'હજી બાકી'**
  String get journeyRegionPending;

  /// No description provided for @journeyContinueTitle.
  ///
  /// In gu, this message translates to:
  /// **'સફર ચાલુ રાખો'**
  String get journeyContinueTitle;

  /// No description provided for @journeyCultureArtisans.
  ///
  /// In gu, this message translates to:
  /// **'શોધેલી સંસ્કૃતિ અને કારીગરો'**
  String get journeyCultureArtisans;

  /// No description provided for @journeyStoriesVideos.
  ///
  /// In gu, this message translates to:
  /// **'ખોલેલી વાર્તાઓ અને વિડિઓ'**
  String get journeyStoriesVideos;

  /// No description provided for @journeyEmptySection.
  ///
  /// In gu, this message translates to:
  /// **'હજી કંઈ નથી.'**
  String get journeyEmptySection;

  /// No description provided for @journeyKindCulture.
  ///
  /// In gu, this message translates to:
  /// **'સંસ્કૃતિ'**
  String get journeyKindCulture;

  /// No description provided for @journeyClear.
  ///
  /// In gu, this message translates to:
  /// **'મારી સફર સાફ કરો'**
  String get journeyClear;

  /// No description provided for @journeyClearTitle.
  ///
  /// In gu, this message translates to:
  /// **'સફર સાફ કરવી છે?'**
  String get journeyClearTitle;

  /// No description provided for @journeyClearBody.
  ///
  /// In gu, this message translates to:
  /// **'આ તમે ખોલેલાં પાનાંનો ઇતિહાસ કાઢી નાખશે (હોમ પરના “તાજેતરમાં જોયેલું”). યાત્રાઓ, જવાની યાદી, મુલાકાતો, ડાયરી અને પાસપોર્ટ રહેશે.'**
  String get journeyClearBody;

  /// No description provided for @journeyClearConfirm.
  ///
  /// In gu, this message translates to:
  /// **'સાફ કરો'**
  String get journeyClearConfirm;

  /// No description provided for @journeyPrivacyNote.
  ///
  /// In gu, this message translates to:
  /// **'તમારી સફર આ ફોનમાં સંગ્રહાય છે. સાઇન ઇન કરશો તો તેનો બેકઅપ પણ લેવાશે.'**
  String get journeyPrivacyNote;

  /// No description provided for @savedTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારો ગુજરાત સંગ્રહ'**
  String get savedTitle;

  /// No description provided for @savedCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} વસ્તુ સાચવી} other{{count} વસ્તુ સાચવી}}'**
  String savedCount(int count);

  /// No description provided for @savedEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'હજી કંઈ સાચવ્યું નથી'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'કળા, કારીગર, વાર્તા કે વસ્તુ પર બુકમાર્કનું ચિહ્ન દબાવો. તે અહીં તમારા સંગ્રહમાં જોડાશે.'**
  String get savedEmptyBody;

  /// No description provided for @savedSectionCrafts.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલી કળા'**
  String get savedSectionCrafts;

  /// No description provided for @savedSectionArtisans.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલા કારીગરો'**
  String get savedSectionArtisans;

  /// No description provided for @savedSectionStories.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલી વાર્તાઓ અને વિડિઓ'**
  String get savedSectionStories;

  /// No description provided for @savedSectionProducts.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલી વસ્તુઓ'**
  String get savedSectionProducts;

  /// No description provided for @savedDetailsUnavailable.
  ///
  /// In gu, this message translates to:
  /// **'વિગતો સાચવાઈ નથી, ખોલવા ટેપ કરો'**
  String get savedDetailsUnavailable;

  /// No description provided for @savedRemoved.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલામાંથી કાઢ્યું'**
  String get savedRemoved;

  /// No description provided for @savedUndo.
  ///
  /// In gu, this message translates to:
  /// **'પાછું લાવો'**
  String get savedUndo;

  /// No description provided for @homeGreetingNamed.
  ///
  /// In gu, this message translates to:
  /// **'નમસ્તે, {name}'**
  String homeGreetingNamed(String name);

  /// No description provided for @profileTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારી પ્રોફાઇલ'**
  String get profileTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In gu, this message translates to:
  /// **'તમારું નામ'**
  String get profileNameLabel;

  /// No description provided for @profileNameAdd.
  ///
  /// In gu, this message translates to:
  /// **'નામ ઉમેરો'**
  String get profileNameAdd;

  /// No description provided for @profileNameFieldHint.
  ///
  /// In gu, this message translates to:
  /// **'તમારું નામ (વૈકલ્પિક)'**
  String get profileNameFieldHint;

  /// No description provided for @profileNameHelp.
  ///
  /// In gu, this message translates to:
  /// **'આ નામ ફક્ત આ ફોનમાં રહેશે અને હોમ પર શુભેચ્છામાં દેખાશે.'**
  String get profileNameHelp;

  /// No description provided for @profileEditName.
  ///
  /// In gu, this message translates to:
  /// **'નામ બદલો'**
  String get profileEditName;

  /// No description provided for @profileNotifications.
  ///
  /// In gu, this message translates to:
  /// **'સૂચનાઓ'**
  String get profileNotifications;

  /// No description provided for @profileSettings.
  ///
  /// In gu, this message translates to:
  /// **'સેટિંગ્સ'**
  String get profileSettings;

  /// No description provided for @profilePrivacy.
  ///
  /// In gu, this message translates to:
  /// **'ગોપનીયતા'**
  String get profilePrivacy;

  /// No description provided for @profileAbout.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફર વિશે'**
  String get profileAbout;

  /// No description provided for @profileContact.
  ///
  /// In gu, this message translates to:
  /// **'સંપર્ક'**
  String get profileContact;

  /// No description provided for @profileContactSoon.
  ///
  /// In gu, this message translates to:
  /// **'સંપર્ક માહિતી ટૂંક સમયમાં ઉમેરાશે'**
  String get profileContactSoon;

  /// No description provided for @profileComingSoon.
  ///
  /// In gu, this message translates to:
  /// **'ટૂંક સમયમાં'**
  String get profileComingSoon;

  /// No description provided for @settingsLanguage.
  ///
  /// In gu, this message translates to:
  /// **'ભાષા'**
  String get settingsLanguage;

  /// No description provided for @languageGujarati.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતી'**
  String get languageGujarati;

  /// No description provided for @languageEnglish.
  ///
  /// In gu, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsReplayOnboarding.
  ///
  /// In gu, this message translates to:
  /// **'પરિચય ફરી જુઓ'**
  String get settingsReplayOnboarding;

  /// No description provided for @aboutVersion.
  ///
  /// In gu, this message translates to:
  /// **'સંસ્કરણ {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutPurpose.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફર ગુજરાતના દરેક ભાગની સંસ્કૃતિને શોધવા, નોંધવા, સાચવવા, જોડવા અને ફેલાવવા માટેની એપ છે.'**
  String get aboutPurpose;

  /// No description provided for @aboutMission.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના દરેક ખૂણાની ઓળખ, ગુજરાતના દરેક ઘર સુધી.'**
  String get aboutMission;

  /// No description provided for @privacyIntro.
  ///
  /// In gu, this message translates to:
  /// **'એકાઉન્ટ વગર, એપ તમારું નામ, સંગ્રહ અને સફર ફક્ત આ ફોનમાં રાખે છે.'**
  String get privacyIntro;

  /// No description provided for @privacyNetwork.
  ///
  /// In gu, this message translates to:
  /// **'સામગ્રી, ફોટા અને વિડિઓ ઇન્ટરનેટ પરથી Google Firebase દ્વારા લોડ થાય છે. તેથી તમારું ઇન્ટરનેટ સરનામું (IP) અને ફોનની મૂળભૂત તકનીકી માહિતી તે સેવા સુધી પહોંચે છે.'**
  String get privacyNetwork;

  /// No description provided for @privacyStoredTitle.
  ///
  /// In gu, this message translates to:
  /// **'ફોનમાં શું સંગ્રહાય છે'**
  String get privacyStoredTitle;

  /// No description provided for @privacyItemName.
  ///
  /// In gu, this message translates to:
  /// **'તમારું નામ, જો તમે ઉમેર્યું હોય'**
  String get privacyItemName;

  /// No description provided for @privacyItemSaved.
  ///
  /// In gu, this message translates to:
  /// **'તમે સાચવેલી વસ્તુઓ'**
  String get privacyItemSaved;

  /// No description provided for @privacyItemJourney.
  ///
  /// In gu, this message translates to:
  /// **'તમે ખોલેલાં પાનાંનો સફર ઇતિહાસ'**
  String get privacyItemJourney;

  /// No description provided for @privacyItemSettings.
  ///
  /// In gu, this message translates to:
  /// **'ભાષાની પસંદગી, પરિચય જોયાની નોંધ અને રિપોર્ટ અંગેની તમારી પસંદગી'**
  String get privacyItemSettings;

  /// No description provided for @privacyControlTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારું નિયંત્રણ'**
  String get privacyControlTitle;

  /// No description provided for @privacyControlBody.
  ///
  /// In gu, this message translates to:
  /// **'નામ ખાલી કરીને કાઢી શકાય છે. સફર સેટિંગ્સમાંથી સાફ થાય છે. સાચવેલું દરેક વસ્તુમાંથી કાઢી શકાય છે. એપ કાઢી નાખવાથી બધું જતું રહે છે.'**
  String get privacyControlBody;

  /// No description provided for @analyticsPromptTitle.
  ///
  /// In gu, this message translates to:
  /// **'એપ સુધારવામાં મદદ કરશો?'**
  String get analyticsPromptTitle;

  /// No description provided for @analyticsPromptBody.
  ///
  /// In gu, this message translates to:
  /// **'ઉપયોગના આંકડા અને ક્રેશ રિપોર્ટ ભેગા કરવાની મંજૂરી આપશો? તે રેન્ડમ એપ ID સાથે જોડાય છે, તમારા નામ સાથે નહીં, અને તમારા સંગ્રહ કે સફરની માહિતી તેમાં હોતી નથી. સેટિંગ્સમાંથી ગમે ત્યારે બદલી શકાય છે.'**
  String get analyticsPromptBody;

  /// No description provided for @analyticsAllow.
  ///
  /// In gu, this message translates to:
  /// **'હા, મંજૂરી છે'**
  String get analyticsAllow;

  /// No description provided for @analyticsDeny.
  ///
  /// In gu, this message translates to:
  /// **'ના, આભાર'**
  String get analyticsDeny;

  /// No description provided for @settingsAnalytics.
  ///
  /// In gu, this message translates to:
  /// **'ઉપયોગના આંકડા અને ક્રેશ રિપોર્ટ'**
  String get settingsAnalytics;

  /// No description provided for @settingsAnalyticsHelp.
  ///
  /// In gu, this message translates to:
  /// **'રેન્ડમ એપ ID સાથે જોડાય છે, તમારા નામ સાથે નહીં.'**
  String get settingsAnalyticsHelp;

  /// No description provided for @privacyItemCache.
  ///
  /// In gu, this message translates to:
  /// **'સર્વરથી લીધેલી સામગ્રીની કામચલાઉ નકલ, ઑફલાઇન માટે'**
  String get privacyItemCache;

  /// No description provided for @privacyOptionalTitle.
  ///
  /// In gu, this message translates to:
  /// **'વૈકલ્પિક: ઉપયોગના આંકડા અને ક્રેશ રિપોર્ટ'**
  String get privacyOptionalTitle;

  /// No description provided for @privacyOptionalBody.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત તમારી મંજૂરી હોય તો જ મોકલાય છે. તેમાં ફોનનું મોડેલ, એપનું સંસ્કરણ, ક્રેશની વિગતો અને રેન્ડમ એપ ID હોય છે. સેટિંગ્સમાંથી ગમે ત્યારે બંધ કરી શકાય છે.'**
  String get privacyOptionalBody;

  /// No description provided for @authLoginTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાદર આવકાર'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની સાંસ્કૃતિક સફર માટે સાઇન ઇન કરો'**
  String get authLoginSubtitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In gu, this message translates to:
  /// **'ખાતું બનાવો'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફરમાં જોડાઓ અને તમારી શોધ સાચવો'**
  String get authRegisterSubtitle;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ ફરી સેટ કરો'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ સેટ કરવા માટે લિંક મેળવવા ઈમેઇલ નાખો'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In gu, this message translates to:
  /// **'ઈમેઇલ સરનામું'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In gu, this message translates to:
  /// **'તમારું ઈમેઇલ સરનામું લખો'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In gu, this message translates to:
  /// **'તમારો પાસવર્ડ લખો'**
  String get authPasswordHint;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડની ખાતરી કરો'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ ફરીથી લખો'**
  String get authConfirmPasswordHint;

  /// No description provided for @authFullNameLabel.
  ///
  /// In gu, this message translates to:
  /// **'પૂરું નામ'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In gu, this message translates to:
  /// **'તમારું પૂરું નામ લખો'**
  String get authFullNameHint;

  /// No description provided for @authLoginButton.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન ઇન કરો'**
  String get authLoginButton;

  /// No description provided for @authRegisterButton.
  ///
  /// In gu, this message translates to:
  /// **'ખાતું બનાવો'**
  String get authRegisterButton;

  /// No description provided for @authSendResetLinkButton.
  ///
  /// In gu, this message translates to:
  /// **'લિંક મોકલો'**
  String get authSendResetLinkButton;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ ભૂલી ગયા?'**
  String get authForgotPasswordLink;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In gu, this message translates to:
  /// **'ખાતું નથી?'**
  String get authNoAccountPrompt;

  /// No description provided for @authAlreadyHaveAccountPrompt.
  ///
  /// In gu, this message translates to:
  /// **'પહેલેથી ખાતું છે?'**
  String get authAlreadyHaveAccountPrompt;

  /// No description provided for @authRegisterLink.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન અપ કરો'**
  String get authRegisterLink;

  /// No description provided for @authLoginLink.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન ઇન કરો'**
  String get authLoginLink;

  /// No description provided for @authBackToLogin.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન ઇન તરફ પાછા જાઓ'**
  String get authBackToLogin;

  /// No description provided for @authResetEmailSent.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ રીસેટ લિંક ઈમેઇલ પર મોકલી છે.'**
  String get authResetEmailSent;

  /// No description provided for @authSignOut.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન આઉટ'**
  String get authSignOut;

  /// No description provided for @authSignOutConfirmTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન આઉટ કરવું છે?'**
  String get authSignOutConfirmTitle;

  /// No description provided for @authSignOutConfirmBody.
  ///
  /// In gu, this message translates to:
  /// **'શું તમે ગુજરાત સફરમાંથી સાઇન આઉટ કરવા માગો છો?'**
  String get authSignOutConfirmBody;

  /// No description provided for @authValEmailRequired.
  ///
  /// In gu, this message translates to:
  /// **'કૃપા કરીને ઈમેઇલ લખો'**
  String get authValEmailRequired;

  /// No description provided for @authValEmailInvalid.
  ///
  /// In gu, this message translates to:
  /// **'કૃપા કરીને સાચું ઈમેઇલ સરનામું લખો'**
  String get authValEmailInvalid;

  /// No description provided for @authValPasswordRequired.
  ///
  /// In gu, this message translates to:
  /// **'કૃપા કરીને પાસવર્ડ લખો'**
  String get authValPasswordRequired;

  /// No description provided for @authValPasswordLength.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ ઓછામાં ઓછો 6 અક્ષરનો હોવો જોઈએ'**
  String get authValPasswordLength;

  /// No description provided for @authValNameRequired.
  ///
  /// In gu, this message translates to:
  /// **'કૃપા કરીને તમારું નામ લખો'**
  String get authValNameRequired;

  /// No description provided for @authValPasswordMatch.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ સરખા નથી'**
  String get authValPasswordMatch;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In gu, this message translates to:
  /// **'આ ઈમેઇલવાળું ખાતું મળ્યું નથી'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ ખોટો છે. ફરી પ્રયત્ન કરો.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In gu, this message translates to:
  /// **'આ ઈમેઇલથી ખાતું પહેલેથી જ નોંધાયેલું છે'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In gu, this message translates to:
  /// **'આ પાસવર્ડ ખૂબ નબળો છે'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In gu, this message translates to:
  /// **'ઈમેઇલનું ફોર્મેટ સાચું નથી'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorDefault.
  ///
  /// In gu, this message translates to:
  /// **'પ્રમાણીકરણ નિષ્ફળ ગયું. માહિતી ચકાસી ફરી પ્રયાસ કરો.'**
  String get authErrorDefault;

  /// No description provided for @visitedMark.
  ///
  /// In gu, this message translates to:
  /// **'મેં અહીં મુલાકાત લીધી છે'**
  String get visitedMark;

  /// No description provided for @visitedOn.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત લીધી · {date}'**
  String visitedOn(Object date);

  /// No description provided for @visitedRemoveHint.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત લીધેલાં સ્થળોમાંથી કાઢવા ટૅપ કરો'**
  String get visitedRemoveHint;

  /// No description provided for @visitedRemoved.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત લીધેલાં સ્થળોમાંથી કાઢ્યું'**
  String get visitedRemoved;

  /// No description provided for @journeyVisitedTitle.
  ///
  /// In gu, this message translates to:
  /// **'મેં મુલાકાત લીધેલાં સ્થળો'**
  String get journeyVisitedTitle;

  /// No description provided for @journeyVisitedEmpty.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ સ્થળ ખોલો અને “મારા પાસપોર્ટમાં સિક્કો” દબાવો: તે તમારી પ્રવાસ ડાયરીમાં ઉમેરાશે.'**
  String get journeyVisitedEmpty;

  /// No description provided for @journeyVisitedCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{હજી કોઈ સ્થળની મુલાકાત નથી} other{{count} સ્થળોની મુલાકાત}}'**
  String journeyVisitedCount(num count);

  /// No description provided for @homeRecentTitle.
  ///
  /// In gu, this message translates to:
  /// **'તાજેતરમાં શોધ્યું'**
  String get homeRecentTitle;

  /// No description provided for @homeHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના દરેક ખૂણાની ઓળખ'**
  String get homeHeroTitle;

  /// No description provided for @journeyKindPlace.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ'**
  String get journeyKindPlace;

  /// No description provided for @syncBackedUp.
  ///
  /// In gu, this message translates to:
  /// **'તમારા એકાઉન્ટમાં બેકઅપ લેવાયો'**
  String get syncBackedUp;

  /// No description provided for @syncSyncing.
  ///
  /// In gu, this message translates to:
  /// **'બેકઅપ લઈ રહ્યાં છીએ…'**
  String get syncSyncing;

  /// No description provided for @syncFailed.
  ///
  /// In gu, this message translates to:
  /// **'બેકઅપ લઈ શકાયો નહીં. ફરી પ્રયાસ કરવા ટૅપ કરો.'**
  String get syncFailed;

  /// No description provided for @syncSignInHint.
  ///
  /// In gu, this message translates to:
  /// **'તમારો સંગ્રહ અને સફર દરેક ફોનમાં સુરક્ષિત રાખવા સાઇન ઇન કરો.'**
  String get syncSignInHint;

  /// No description provided for @accountDelete.
  ///
  /// In gu, this message translates to:
  /// **'એકાઉન્ટ કાઢી નાખો'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારું એકાઉન્ટ કાઢી નાખવું છે?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારું એકાઉન્ટ, પ્રોફાઇલ અને બેકઅપ કાઢી નખાશે. આ ફોનમાં સાચવેલું અહીં જ રહેશે. આ પાછું લાવી શકાશે નહીં.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteRelogin.
  ///
  /// In gu, this message translates to:
  /// **'તમારી સુરક્ષા માટે, સાઇન આઉટ કરી ફરી સાઇન ઇન કરો, પછી કાઢી નાખો.'**
  String get accountDeleteRelogin;

  /// No description provided for @accountDeleted.
  ///
  /// In gu, this message translates to:
  /// **'તમારું એકાઉન્ટ કાઢી નખાયું'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In gu, this message translates to:
  /// **'એકાઉન્ટ કાઢી શકાયું નહીં. ફરી પ્રયાસ કરો.'**
  String get accountDeleteFailed;

  /// No description provided for @placeVisitTitle.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાતનું આયોજન'**
  String get placeVisitTitle;

  /// No description provided for @placeBestTime.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાતનો શ્રેષ્ઠ સમય'**
  String get placeBestTime;

  /// No description provided for @placeTimings.
  ///
  /// In gu, this message translates to:
  /// **'સમય'**
  String get placeTimings;

  /// No description provided for @placeEntry.
  ///
  /// In gu, this message translates to:
  /// **'પ્રવેશ'**
  String get placeEntry;

  /// No description provided for @placeHowToReach.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે પહોંચવું'**
  String get placeHowToReach;

  /// No description provided for @placeOpenMaps.
  ///
  /// In gu, this message translates to:
  /// **'નકશામાં ખોલો'**
  String get placeOpenMaps;

  /// No description provided for @placeMapsFailed.
  ///
  /// In gu, this message translates to:
  /// **'નકશો ખોલી શકાયો નહીં'**
  String get placeMapsFailed;

  /// No description provided for @placeSectionHighlights.
  ///
  /// In gu, this message translates to:
  /// **'વિશેષતા'**
  String get placeSectionHighlights;

  /// No description provided for @placeWatchVideo.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ જુઓ'**
  String get placeWatchVideo;

  /// No description provided for @searchFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું'**
  String get searchFilterAll;

  /// No description provided for @searchFilterPlaces.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળો'**
  String get searchFilterPlaces;

  /// No description provided for @searchFilterCulture.
  ///
  /// In gu, this message translates to:
  /// **'સંસ્કૃતિ'**
  String get searchFilterCulture;

  /// No description provided for @searchFilterArtisans.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરો'**
  String get searchFilterArtisans;

  /// No description provided for @searchFilterProducts.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તુઓ'**
  String get searchFilterProducts;

  /// No description provided for @searchFilterStories.
  ///
  /// In gu, this message translates to:
  /// **'વાર્તાઓ અને વિડિઓ'**
  String get searchFilterStories;

  /// No description provided for @searchRecentTitle.
  ///
  /// In gu, this message translates to:
  /// **'તાજેતરની શોધ'**
  String get searchRecentTitle;

  /// No description provided for @searchRecentClear.
  ///
  /// In gu, this message translates to:
  /// **'બધું સાફ કરો'**
  String get searchRecentClear;

  /// No description provided for @searchResultCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} પરિણામ} =1{1 પરિણામ} other{{count} પરિણામ}}'**
  String searchResultCount(num count);

  /// No description provided for @eventsTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવ કેલેન્ડર'**
  String get eventsTitle;

  /// No description provided for @eventsSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતભરના મેળા અને ઉત્સવો'**
  String get eventsSubtitle;

  /// No description provided for @eventsNow.
  ///
  /// In gu, this message translates to:
  /// **'હાલ ચાલુ છે'**
  String get eventsNow;

  /// No description provided for @eventsUpcoming.
  ///
  /// In gu, this message translates to:
  /// **'આવનારા'**
  String get eventsUpcoming;

  /// No description provided for @eventsEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવોની તારીખો ઉમેરાઈ રહી છે'**
  String get eventsEmptyTitle;

  /// No description provided for @eventsEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત સત્તાવાર સ્રોતમાંથી પુષ્ટિ થયેલી તારીખો જ બતાવાય છે. થોડા સમય પછી ફરી જુઓ.'**
  String get eventsEmptyBody;

  /// No description provided for @eventsTypeFestival.
  ///
  /// In gu, this message translates to:
  /// **'તહેવાર'**
  String get eventsTypeFestival;

  /// No description provided for @eventsTypeFair.
  ///
  /// In gu, this message translates to:
  /// **'મેળો'**
  String get eventsTypeFair;

  /// No description provided for @eventsTypeUtsav.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવ'**
  String get eventsTypeUtsav;

  /// No description provided for @eventsAddToCalendar.
  ///
  /// In gu, this message translates to:
  /// **'કેલેન્ડરમાં ઉમેરો'**
  String get eventsAddToCalendar;

  /// No description provided for @eventsOpenFailed.
  ///
  /// In gu, this message translates to:
  /// **'ખોલી શકાયું નહીં'**
  String get eventsOpenFailed;

  /// No description provided for @eventsDays.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} દિવસ} =1{1 દિવસ} other{{count} દિવસ}}'**
  String eventsDays(num count);

  /// No description provided for @eventsStartsIn.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{આજથી શરૂ} =1{આવતીકાલથી શરૂ} other{{count} દિવસ પછી}}'**
  String eventsStartsIn(num count);

  /// No description provided for @eventsEndsIn.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{આજે પૂરો} =1{આવતીકાલે પૂરો} other{{count} દિવસમાં પૂરો}}'**
  String eventsEndsIn(num count);

  /// No description provided for @eventsRelated.
  ///
  /// In gu, this message translates to:
  /// **'સંબંધિત સંસ્કૃતિ'**
  String get eventsRelated;

  /// No description provided for @eventsDatesNote.
  ///
  /// In gu, this message translates to:
  /// **'તારીખો આયોજકોએ જાહેર કર્યા મુજબ છે. પ્રવાસ પહેલાં ખાતરી કરી લો.'**
  String get eventsDatesNote;

  /// No description provided for @homeEventsTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ મોસમમાં ગુજરાત'**
  String get homeEventsTitle;

  /// No description provided for @journeyMapNotYet.
  ///
  /// In gu, this message translates to:
  /// **'હજી શોધવાનું બાકી'**
  String get journeyMapNotYet;

  /// No description provided for @journeyMapSea.
  ///
  /// In gu, this message translates to:
  /// **'અરબી સમુદ્ર'**
  String get journeyMapSea;

  /// No description provided for @tripAdd.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રામાં ઉમેરો'**
  String get tripAdd;

  /// No description provided for @tripAddTitle.
  ///
  /// In gu, this message translates to:
  /// **'કઈ યાત્રામાં ઉમેરવું?'**
  String get tripAddTitle;

  /// No description provided for @tripNew.
  ///
  /// In gu, this message translates to:
  /// **'નવી યાત્રા'**
  String get tripNew;

  /// No description provided for @tripNameLabel.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાનું નામ'**
  String get tripNameLabel;

  /// No description provided for @tripDefaultName.
  ///
  /// In gu, this message translates to:
  /// **'મારી ગુજરાત યાત્રા'**
  String get tripDefaultName;

  /// No description provided for @tripCreate.
  ///
  /// In gu, this message translates to:
  /// **'બનાવો'**
  String get tripCreate;

  /// No description provided for @tripAdded.
  ///
  /// In gu, this message translates to:
  /// **'{trip}માં ઉમેર્યું'**
  String tripAdded(String trip);

  /// No description provided for @tripAlready.
  ///
  /// In gu, this message translates to:
  /// **'{trip}માં પહેલેથી છે'**
  String tripAlready(String trip);

  /// No description provided for @tripFull.
  ///
  /// In gu, this message translates to:
  /// **'આ યાત્રા ભરાઈ ગઈ છે ({max} સ્થળ).'**
  String tripFull(int max);

  /// No description provided for @tripView.
  ///
  /// In gu, this message translates to:
  /// **'જુઓ'**
  String get tripView;

  /// No description provided for @tripsTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારી યાત્રાઓ'**
  String get tripsTitle;

  /// No description provided for @tripsSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતમાં તમારા દિવસોનું આયોજન'**
  String get tripsSubtitle;

  /// No description provided for @tripsEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'હજી કોઈ યાત્રા નથી'**
  String get tripsEmptyTitle;

  /// No description provided for @tripsEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા બનાવો, પછી કોઈ પણ સ્થળ, કળા, કારીગર કે ઉત્સવના પાના પર “યાત્રામાં ઉમેરો” ટૅપ કરો.'**
  String get tripsEmptyBody;

  /// No description provided for @tripStops.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{હજી કોઈ સ્થળ નથી} other{{count} સ્થળ}}'**
  String tripStops(int count);

  /// No description provided for @tripDays.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} દિવસ} other{{count} દિવસ}}'**
  String tripDays(int count);

  /// No description provided for @tripDay.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n}'**
  String tripDay(int n);

  /// No description provided for @tripAddDay.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ ઉમેરો'**
  String get tripAddDay;

  /// No description provided for @tripRemoveDay.
  ///
  /// In gu, this message translates to:
  /// **'આ દિવસ દૂર કરો'**
  String get tripRemoveDay;

  /// No description provided for @tripRemoveDayConfirm.
  ///
  /// In gu, this message translates to:
  /// **'આ દિવસ અને તેનાં સ્થળો દૂર કરવાં?'**
  String get tripRemoveDayConfirm;

  /// No description provided for @tripRemove.
  ///
  /// In gu, this message translates to:
  /// **'દૂર કરો'**
  String get tripRemove;

  /// No description provided for @tripMoveTo.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n}માં ખસેડો'**
  String tripMoveTo(int n);

  /// No description provided for @tripMoveUp.
  ///
  /// In gu, this message translates to:
  /// **'ઉપર ખસેડો'**
  String get tripMoveUp;

  /// No description provided for @tripMoveDown.
  ///
  /// In gu, this message translates to:
  /// **'નીચે ખસેડો'**
  String get tripMoveDown;

  /// No description provided for @tripRoute.
  ///
  /// In gu, this message translates to:
  /// **'નકશામાં માર્ગ'**
  String get tripRoute;

  /// No description provided for @tripOpenInMaps.
  ///
  /// In gu, this message translates to:
  /// **'નકશામાં ખોલો'**
  String get tripOpenInMaps;

  /// No description provided for @tripDayEmpty.
  ///
  /// In gu, this message translates to:
  /// **'આ દિવસ માટે હજી કંઈ નક્કી નથી.'**
  String get tripDayEmpty;

  /// No description provided for @tripExplore.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળો શોધો'**
  String get tripExplore;

  /// No description provided for @tripSetDate.
  ///
  /// In gu, this message translates to:
  /// **'શરૂઆતની તારીખ નક્કી કરો'**
  String get tripSetDate;

  /// No description provided for @tripChangeDate.
  ///
  /// In gu, this message translates to:
  /// **'તારીખ બદલો'**
  String get tripChangeDate;

  /// No description provided for @tripClearDate.
  ///
  /// In gu, this message translates to:
  /// **'તારીખ કાઢો'**
  String get tripClearDate;

  /// No description provided for @tripNoDate.
  ///
  /// In gu, this message translates to:
  /// **'તારીખ નક્કી નથી'**
  String get tripNoDate;

  /// No description provided for @tripRename.
  ///
  /// In gu, this message translates to:
  /// **'નામ બદલો'**
  String get tripRename;

  /// No description provided for @tripDelete.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા કાઢી નાખો'**
  String get tripDelete;

  /// No description provided for @tripDeleteConfirm.
  ///
  /// In gu, this message translates to:
  /// **'“{trip}” કાઢી નાખવી? આ પાછું નહીં થાય.'**
  String tripDeleteConfirm(String trip);

  /// No description provided for @tripDuring.
  ///
  /// In gu, this message translates to:
  /// **'તમારી યાત્રા દરમિયાનના ઉત્સવો'**
  String get tripDuring;

  /// No description provided for @tripNotes.
  ///
  /// In gu, this message translates to:
  /// **'નોંધ'**
  String get tripNotes;

  /// No description provided for @tripNotesHint.
  ///
  /// In gu, this message translates to:
  /// **'બુકિંગ, મળવાના લોકો, સાથે લેવાની વસ્તુઓ…'**
  String get tripNotesHint;

  /// No description provided for @tripNotFound.
  ///
  /// In gu, this message translates to:
  /// **'આ યાત્રા કાઢી નાખવામાં આવી છે.'**
  String get tripNotFound;

  /// No description provided for @tripMore.
  ///
  /// In gu, this message translates to:
  /// **'વધુ વિકલ્પો'**
  String get tripMore;

  /// No description provided for @tripChooseDay.
  ///
  /// In gu, this message translates to:
  /// **'કયા દિવસે?'**
  String get tripChooseDay;

  /// No description provided for @tripKindEvent.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવ / મેળો'**
  String get tripKindEvent;

  /// No description provided for @tripLimitTrips.
  ///
  /// In gu, this message translates to:
  /// **'તમે વધુમાં વધુ {max} યાત્રાઓ રાખી શકો.'**
  String tripLimitTrips(int max);

  /// No description provided for @tripRouteNote.
  ///
  /// In gu, this message translates to:
  /// **'નકશો તમે જ્યાં છો ત્યાંથી માર્ગ બતાવે છે. જતાં પહેલાં સમય અને ખુલવાના કલાકો તપાસી લો.'**
  String get tripRouteNote;

  /// No description provided for @supportBuyDirect.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફર કંઈ વેચતું નથી કે કમિશન લેતું નથી. તમે સીધો કારીગર સાથે વ્યવહાર કરો છો, એટલે ચૂકવણી પહેલાં કિંમત, ડિલિવરી અને પરત આપવા વિશે નક્કી કરી લો.'**
  String get supportBuyDirect;

  /// No description provided for @supportMessageArtisan.
  ///
  /// In gu, this message translates to:
  /// **'નમસ્તે {name}, મેં ગુજરાત સફર એપમાં તમારું કામ જોયું અને વધુ જાણવા માગું છું.'**
  String supportMessageArtisan(String name);

  /// No description provided for @supportMessageProduct.
  ///
  /// In gu, this message translates to:
  /// **'નમસ્તે {name}, મેં ગુજરાત સફર એપમાં તમારું “{product}” જોયું. શું તે ઉપલબ્ધ છે? કિંમત અને ડિલિવરી વિશે જણાવશો?'**
  String supportMessageProduct(String name, String product);

  /// No description provided for @supportTitle.
  ///
  /// In gu, this message translates to:
  /// **'સહયોગ કરવાની રીતો'**
  String get supportTitle;

  /// No description provided for @supportVisits.
  ///
  /// In gu, this message translates to:
  /// **'કાર્યશાળાની મુલાકાત આવકાર્ય'**
  String get supportVisits;

  /// No description provided for @supportOrders.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર પર બનાવી આપે છે'**
  String get supportOrders;

  /// No description provided for @supportShips.
  ///
  /// In gu, this message translates to:
  /// **'આખા ભારતમાં મોકલે છે'**
  String get supportShips;

  /// No description provided for @supportLanguages.
  ///
  /// In gu, this message translates to:
  /// **'બોલે છે: {languages}'**
  String supportLanguages(String languages);

  /// No description provided for @supportVisitNote.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત કેવી રીતે'**
  String get supportVisitNote;

  /// No description provided for @supportAgreed.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરની સંમતિથી દર્શાવેલ.'**
  String get supportAgreed;

  /// No description provided for @supportShare.
  ///
  /// In gu, this message translates to:
  /// **'તેમની વાર્તા શેર કરો'**
  String get supportShare;

  /// No description provided for @supportPlanVisit.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાતનું આયોજન'**
  String get supportPlanVisit;

  /// No description provided for @artisansTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરોને મળો'**
  String get artisansTitle;

  /// No description provided for @artisansSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની કળા પાછળના લોકો અને પરિવારો'**
  String get artisansSubtitle;

  /// No description provided for @artisansFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા'**
  String get artisansFilterAll;

  /// No description provided for @artisansFilterVisits.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત આવકાર્ય'**
  String get artisansFilterVisits;

  /// No description provided for @artisansFilterOrders.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર લે છે'**
  String get artisansFilterOrders;

  /// No description provided for @artisansEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરોની માહિતી ઉમેરાઈ રહી છે'**
  String get artisansEmptyTitle;

  /// No description provided for @artisansEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક માહિતી કારીગરની સંમતિથી ઉમેરાય છે અને અમારી ટીમ ચકાસે છે.'**
  String get artisansEmptyBody;

  /// No description provided for @artisansNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગી સાથે કોઈ કારીગર નથી.'**
  String get artisansNoMatch;

  /// No description provided for @artisansCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} કારીગર} other{{count} કારીગર}}'**
  String artisansCount(int count);

  /// No description provided for @listenTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાંભળો'**
  String get listenTitle;

  /// No description provided for @listenNarratedBy.
  ///
  /// In gu, this message translates to:
  /// **'વાચન: {name}'**
  String listenNarratedBy(String name);

  /// No description provided for @listenNarration.
  ///
  /// In gu, this message translates to:
  /// **'રેકોર્ડ કરેલું વાચન'**
  String get listenNarration;

  /// No description provided for @listenReadAloud.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ફોનના અવાજમાં વાંચન'**
  String get listenReadAloud;

  /// No description provided for @listenReadAloudNote.
  ///
  /// In gu, this message translates to:
  /// **'આ કમ્પ્યુટરનો અવાજ છે, એટલે કેટલાંક નામોના ઉચ્ચાર જુદા લાગી શકે.'**
  String get listenReadAloudNote;

  /// No description provided for @listenPlay.
  ///
  /// In gu, this message translates to:
  /// **'ચલાવો'**
  String get listenPlay;

  /// No description provided for @listenPause.
  ///
  /// In gu, this message translates to:
  /// **'થોભાવો'**
  String get listenPause;

  /// No description provided for @listenClose.
  ///
  /// In gu, this message translates to:
  /// **'સાંભળવાનું બંધ કરો'**
  String get listenClose;

  /// No description provided for @listenSpeed.
  ///
  /// In gu, this message translates to:
  /// **'ઝડપ {speed}×'**
  String listenSpeed(String speed);

  /// No description provided for @listenNoVoice.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ફોનમાં આ ભાષાનો અવાજ નથી. ફોનના સેટિંગ્સ → ટેક્સ્ટ-ટુ-સ્પીચમાં ઉમેરો, અથવા એપની ભાષા બદલો.'**
  String get listenNoVoice;

  /// No description provided for @listenFailed.
  ///
  /// In gu, this message translates to:
  /// **'આ ચલાવી શકાયું નથી. ઇન્ટરનેટ તપાસીને ફરી પ્રયાસ કરો.'**
  String get listenFailed;

  /// No description provided for @listenLoading.
  ///
  /// In gu, this message translates to:
  /// **'તૈયાર થાય છે…'**
  String get listenLoading;

  /// No description provided for @listenAgain.
  ///
  /// In gu, this message translates to:
  /// **'ફરી સાંભળો'**
  String get listenAgain;

  /// No description provided for @listenOpen.
  ///
  /// In gu, this message translates to:
  /// **'પાનું ખોલો'**
  String get listenOpen;

  /// No description provided for @listenVoiceFailed.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ફોનનો અવાજ આ વાંચી શક્યો નહીં. આ ભાષાના અવાજને ઇન્ટરનેટ જોઈએ, અથવા તે હજી ડાઉનલોડ થયો નથી: સેટિંગ્સ → ટેક્સ્ટ-ટુ-સ્પીચ → Google સ્પીચ એન્જિન → વૉઇસ ડેટા ઇન્સ્ટૉલ કરો.'**
  String get listenVoiceFailed;

  /// No description provided for @offlineTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઑફલાઇન પ્રદેશો'**
  String get offlineTitle;

  /// No description provided for @offlineSaveTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઑફલાઇન માટે સાચવો'**
  String get offlineSaveTitle;

  /// No description provided for @offlineSaveBody.
  ///
  /// In gu, this message translates to:
  /// **'{region}નાં સ્થળો, કલા અને કારીગરો ફોટા સાથે સાચવો, જેથી ઇન્ટરનેટ વગર પણ વાંચી શકાય.'**
  String offlineSaveBody(String region);

  /// No description provided for @offlineDownload.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ કરો'**
  String get offlineDownload;

  /// No description provided for @offlineSaving.
  ///
  /// In gu, this message translates to:
  /// **'સચવાય છે…'**
  String get offlineSaving;

  /// No description provided for @offlineSavingPhotos.
  ///
  /// In gu, this message translates to:
  /// **'ફોટા સચવાય છે: {total}માંથી {done}'**
  String offlineSavingPhotos(int done, int total);

  /// No description provided for @offlineSaved.
  ///
  /// In gu, this message translates to:
  /// **'ઑફલાઇન માટે સાચવેલું'**
  String get offlineSaved;

  /// No description provided for @offlineSavedInfo.
  ///
  /// In gu, this message translates to:
  /// **'{date}એ સાચવ્યું · {items} પાનાં · {size}'**
  String offlineSavedInfo(String date, int items, String size);

  /// No description provided for @offlineUpdate.
  ///
  /// In gu, this message translates to:
  /// **'અપડેટ કરો'**
  String get offlineUpdate;

  /// No description provided for @offlineRemove.
  ///
  /// In gu, this message translates to:
  /// **'દૂર કરો'**
  String get offlineRemove;

  /// No description provided for @offlineFailed.
  ///
  /// In gu, this message translates to:
  /// **'સાચવી શકાયું નહીં. ઇન્ટરનેટ તપાસીને ફરી પ્રયાસ કરો.'**
  String get offlineFailed;

  /// No description provided for @offlinePhotosMissed.
  ///
  /// In gu, this message translates to:
  /// **'{count} ફોટા સાચવી શકાયા નહીં. ફરી પ્રયાસ કરવા અપડેટ કરો.'**
  String offlinePhotosMissed(int count);

  /// No description provided for @offlineRemoved.
  ///
  /// In gu, this message translates to:
  /// **'{region} ઑફલાઇનમાંથી દૂર કર્યું'**
  String offlineRemoved(String region);

  /// No description provided for @offlineNote.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલાં પાનાં ડાઉનલોડ કર્યા તે દિવસનાં છે. નવું જોવા પ્રદેશ અપડેટ કરો. વિડિઓ અને રેકોર્ડિંગ માટે હજી ઇન્ટરનેટ જોઈએ.'**
  String get offlineNote;

  /// No description provided for @offlineTotal.
  ///
  /// In gu, this message translates to:
  /// **'વપરાયેલી જગ્યા: {size}'**
  String offlineTotal(String size);

  /// No description provided for @offlineNow.
  ///
  /// In gu, this message translates to:
  /// **'તમે ઑફલાઇન છો. સાચવેલા પ્રદેશો હજી ખૂલશે.'**
  String get offlineNow;

  /// No description provided for @offlineNeedsNetwork.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ કરવા ઇન્ટરનેટ ચાલુ કરો.'**
  String get offlineNeedsNetwork;

  /// No description provided for @offlineRowSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ઇન્ટરનેટ વગર પ્રદેશો વાંચો'**
  String get offlineRowSubtitle;

  /// No description provided for @passportTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારો ગુજરાત પાસપોર્ટ'**
  String get passportTitle;

  /// No description provided for @passportBrand.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફર · પાસપોર્ટ'**
  String get passportBrand;

  /// No description provided for @passportHolder.
  ///
  /// In gu, this message translates to:
  /// **'પ્રવાસી'**
  String get passportHolder;

  /// No description provided for @passportStamps.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =1{1 સિક્કો} other{{count} સિક્કા}}'**
  String passportStamps(int count);

  /// No description provided for @passportEntrySubtitle.
  ///
  /// In gu, this message translates to:
  /// **'તમે શોધેલી પરંપરાઓ અને સ્થળોના સિક્કા'**
  String get passportEntrySubtitle;

  /// No description provided for @passportRegions.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ વિઝા'**
  String get passportRegions;

  /// No description provided for @passportEntry.
  ///
  /// In gu, this message translates to:
  /// **'પ્રવેશ'**
  String get passportEntry;

  /// No description provided for @passportTraditions.
  ///
  /// In gu, this message translates to:
  /// **'પરંપરાઓ'**
  String get passportTraditions;

  /// No description provided for @passportOther.
  ///
  /// In gu, this message translates to:
  /// **'અન્ય પરંપરાઓ'**
  String get passportOther;

  /// No description provided for @passportDiscover.
  ///
  /// In gu, this message translates to:
  /// **'{category} શોધો'**
  String passportDiscover(String category);

  /// No description provided for @passportVisits.
  ///
  /// In gu, this message translates to:
  /// **'મેં મુલાકાત લીધેલાં સ્થળો'**
  String get passportVisits;

  /// No description provided for @passportVisitsEmpty.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળના પાના પર “મારા પાસપોર્ટમાં સિક્કો” દબાવો તો સિક્કો મળે.'**
  String get passportVisitsEmpty;

  /// No description provided for @passportArtisans.
  ///
  /// In gu, this message translates to:
  /// **'શોધેલા કારીગરો'**
  String get passportArtisans;

  /// No description provided for @passportMilestones.
  ///
  /// In gu, this message translates to:
  /// **'સિદ્ધિઓ'**
  String get passportMilestones;

  /// No description provided for @passportEmpty.
  ///
  /// In gu, this message translates to:
  /// **'તમારો પાસપોર્ટ ખાલી છે. પહેલો સિક્કો મેળવવા કોઈ કલા, ગીત, નૃત્ય કે પ્રદેશ ખોલો.'**
  String get passportEmpty;

  /// No description provided for @passportNote.
  ///
  /// In gu, this message translates to:
  /// **'સિક્કા તમે એપમાં ખોલેલાં પાનાં અને મુલાકાત લીધેલાં સ્થળો પરથી બને છે, એટલે સફર સાફ કરવાથી તે પણ સાફ થાય છે.'**
  String get passportNote;

  /// No description provided for @passportShare.
  ///
  /// In gu, this message translates to:
  /// **'મારો ગુજરાત સફર પાસપોર્ટ: {stamps} સિક્કા · 6માંથી {regions} પ્રદેશ · {traditions} પરંપરાઓ · {visits} સ્થળોની મુલાકાત.'**
  String passportShare(int stamps, int regions, int traditions, int visits);

  /// No description provided for @msFirstStamp.
  ///
  /// In gu, this message translates to:
  /// **'પહેલો સિક્કો'**
  String get msFirstStamp;

  /// No description provided for @msThreeRegions.
  ///
  /// In gu, this message translates to:
  /// **'3 પ્રદેશ શોધ્યા'**
  String get msThreeRegions;

  /// No description provided for @msAllRegions.
  ///
  /// In gu, this message translates to:
  /// **'આખું ગુજરાત: 6 પ્રદેશ'**
  String get msAllRegions;

  /// No description provided for @msFiveTraditions.
  ///
  /// In gu, this message translates to:
  /// **'5 પરંપરાઓ'**
  String get msFiveTraditions;

  /// No description provided for @msTenTraditions.
  ///
  /// In gu, this message translates to:
  /// **'10 પરંપરાઓ'**
  String get msTenTraditions;

  /// No description provided for @msEveryCategory.
  ///
  /// In gu, this message translates to:
  /// **'દરેક શ્રેણીની એક પરંપરા'**
  String get msEveryCategory;

  /// No description provided for @msFirstVisit.
  ///
  /// In gu, this message translates to:
  /// **'પહેલી સાચી મુલાકાત'**
  String get msFirstVisit;

  /// No description provided for @msFiveVisits.
  ///
  /// In gu, this message translates to:
  /// **'5 સ્થળોની મુલાકાત'**
  String get msFiveVisits;

  /// No description provided for @passportProgress.
  ///
  /// In gu, this message translates to:
  /// **'{goal}માંથી {done}'**
  String passportProgress(int done, int goal);

  /// No description provided for @passportEarned.
  ///
  /// In gu, this message translates to:
  /// **'મેળવ્યું'**
  String get passportEarned;

  /// No description provided for @passportStillToFind.
  ///
  /// In gu, this message translates to:
  /// **'હજી શોધવાનું'**
  String get passportStillToFind;

  /// No description provided for @suggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'સૂચન મોકલો'**
  String get suggestTitle;

  /// No description provided for @suggestCorrectionTitle.
  ///
  /// In gu, this message translates to:
  /// **'સુધારો સૂચવો'**
  String get suggestCorrectionTitle;

  /// No description provided for @suggestFixLink.
  ///
  /// In gu, this message translates to:
  /// **'આ પાનામાં સુધારો સૂચવો'**
  String get suggestFixLink;

  /// No description provided for @suggestAbout.
  ///
  /// In gu, this message translates to:
  /// **'વિષય: {title}'**
  String suggestAbout(String title);

  /// No description provided for @suggestKindQuestion.
  ///
  /// In gu, this message translates to:
  /// **'તમે શું સૂચવવા માંગો છો?'**
  String get suggestKindQuestion;

  /// No description provided for @suggestKindPlace.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ સ્થળ'**
  String get suggestKindPlace;

  /// No description provided for @suggestKindTradition.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ કલા કે પરંપરા'**
  String get suggestKindTradition;

  /// No description provided for @suggestKindArtisan.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ કારીગર'**
  String get suggestKindArtisan;

  /// No description provided for @suggestKindOther.
  ///
  /// In gu, this message translates to:
  /// **'બીજું કંઈ'**
  String get suggestKindOther;

  /// No description provided for @suggestTextLabel.
  ///
  /// In gu, this message translates to:
  /// **'તમારું સૂચન'**
  String get suggestTextLabel;

  /// No description provided for @suggestTextHintCorrection.
  ///
  /// In gu, this message translates to:
  /// **'શું ખોટું કે અધૂરું છે, અને સાચું શું હોવું જોઈએ?'**
  String get suggestTextHintCorrection;

  /// No description provided for @suggestTextHint.
  ///
  /// In gu, this message translates to:
  /// **'નામ, ક્યાં છે, અને ગુજરાતની સંસ્કૃતિમાં તેનું મહત્વ.'**
  String get suggestTextHint;

  /// No description provided for @suggestTextShort.
  ///
  /// In gu, this message translates to:
  /// **'ઓછામાં ઓછા 10 અક્ષર લખો.'**
  String get suggestTextShort;

  /// No description provided for @suggestSourceLabel.
  ///
  /// In gu, this message translates to:
  /// **'સ્રોતની લિંક (વૈકલ્પિક)'**
  String get suggestSourceLabel;

  /// No description provided for @suggestSourceHint.
  ///
  /// In gu, this message translates to:
  /// **'https://… તેની પુષ્ટિ કરતું પાનું'**
  String get suggestSourceHint;

  /// No description provided for @suggestSourceInvalid.
  ///
  /// In gu, this message translates to:
  /// **'https:// થી શરૂ થતી લિંક લખો'**
  String get suggestSourceInvalid;

  /// No description provided for @suggestPrivacy.
  ///
  /// In gu, this message translates to:
  /// **'તમારું સૂચન ગુજરાત સફરની ટીમ પાસે જાય છે, જે એપમાં કંઈ બદલતાં પહેલાં તેને તપાસે છે. કૃપા કરીને બીજા લોકોના ફોન નંબર કે સરનામાં ન લખો.'**
  String get suggestPrivacy;

  /// No description provided for @suggestSend.
  ///
  /// In gu, this message translates to:
  /// **'મોકલો'**
  String get suggestSend;

  /// No description provided for @suggestSending.
  ///
  /// In gu, this message translates to:
  /// **'મોકલાય છે…'**
  String get suggestSending;

  /// No description provided for @suggestThanks.
  ///
  /// In gu, this message translates to:
  /// **'આભાર! અમારી ટીમ તમારું સૂચન તપાસશે.'**
  String get suggestThanks;

  /// No description provided for @suggestFailed.
  ///
  /// In gu, this message translates to:
  /// **'મોકલી શકાયું નહીં. ઇન્ટરનેટ તપાસીને ફરી પ્રયાસ કરો.'**
  String get suggestFailed;

  /// No description provided for @suggestSignIn.
  ///
  /// In gu, this message translates to:
  /// **'સૂચન મોકલવા સાઇન ઇન કરો, જેથી ટીમ તમને જણાવી શકે કે તેનું શું થયું.'**
  String get suggestSignIn;

  /// No description provided for @suggestSignInButton.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન ઇન'**
  String get suggestSignInButton;

  /// No description provided for @suggestEntryTitle.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ કે પરંપરા સૂચવો'**
  String get suggestEntryTitle;

  /// No description provided for @suggestEntrySubtitle.
  ///
  /// In gu, this message translates to:
  /// **'જે ખૂટે છે તે ઉમેરવામાં મદદ કરો'**
  String get suggestEntrySubtitle;

  /// No description provided for @mySuggestionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારાં સૂચનો'**
  String get mySuggestionsTitle;

  /// No description provided for @mySuggestionsEmpty.
  ///
  /// In gu, this message translates to:
  /// **'તમે હજી કોઈ સૂચન મોકલ્યું નથી.'**
  String get mySuggestionsEmpty;

  /// No description provided for @mySuggestionsLoadError.
  ///
  /// In gu, this message translates to:
  /// **'તમારાં સૂચનો લાવી શકાયાં નહીં.'**
  String get mySuggestionsLoadError;

  /// No description provided for @suggestStatusNew.
  ///
  /// In gu, this message translates to:
  /// **'તપાસની રાહ'**
  String get suggestStatusNew;

  /// No description provided for @suggestStatusAccepted.
  ///
  /// In gu, this message translates to:
  /// **'સ્વીકાર્યું: તપાસ ચાલુ'**
  String get suggestStatusAccepted;

  /// No description provided for @suggestStatusDeclined.
  ///
  /// In gu, this message translates to:
  /// **'ઉમેર્યું નથી'**
  String get suggestStatusDeclined;

  /// No description provided for @suggestStatusDone.
  ///
  /// In gu, this message translates to:
  /// **'એપમાં ઉમેર્યું'**
  String get suggestStatusDone;

  /// No description provided for @suggestTeamNote.
  ///
  /// In gu, this message translates to:
  /// **'ટીમ તરફથી: {note}'**
  String suggestTeamNote(String note);

  /// No description provided for @suggestDelete.
  ///
  /// In gu, this message translates to:
  /// **'કાઢી નાખો'**
  String get suggestDelete;

  /// No description provided for @suggestDeleted.
  ///
  /// In gu, this message translates to:
  /// **'સૂચન કાઢી નાખ્યું'**
  String get suggestDeleted;

  /// No description provided for @privacyItemOffline.
  ///
  /// In gu, this message translates to:
  /// **'ઑફલાઇન માટે સાચવેલા પ્રદેશો, તેમના ફોટા સાથે'**
  String get privacyItemOffline;

  /// No description provided for @privacyAccountTitle.
  ///
  /// In gu, this message translates to:
  /// **'જો તમે સાઇન ઇન કરો'**
  String get privacyAccountTitle;

  /// No description provided for @privacyAccountBody.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન અપ વખતે આપેલી પ્રોફાઇલ (નામ, તમે ક્યાંથી છો, અને જો આપ્યું હોય તો શહેર, મોબાઇલ નંબર, ઉંમરનો ગાળો, રસના વિષયો અને “મારા વિશે”) Google Firebaseમાં રહે છે; ફક્ત તમે જ તે વાંચી કે બદલી શકો, ટીમ પણ નહીં. મોબાઇલ નંબરનો ઉપયોગ કૉલ કે SMS માટે થતો નથી. તમારું સાચવેલું, સફર, મુલાકાત લીધેલાં સ્થળો, યાત્રાઓ અને મારું સંગીત (ગમતાં અને હમણાં સાંભળેલાં ગીતો, ફૉલો કરેલા ગાયકો, યાદીઓ) અને નૃત્યનો અભ્યાસ પણ તમારા એકાઉન્ટમાં બેકઅપ થાય છે, જેથી નવા ફોન પર પાછાં આવે. તમે મોકલેલાં સૂચનો તમારા એકાઉન્ટ ID સાથે રહે છે, જેથી ગુજરાત સફરની ટીમ તેને તપાસી શકે. એકાઉન્ટ કાઢી નાખવાથી (પ્રોફાઇલ → એકાઉન્ટ કાઢી નાખો) પ્રોફાઇલ, બેકઅપ અને સૂચનો દૂર થાય છે.'**
  String get privacyAccountBody;

  /// No description provided for @signupStepOf.
  ///
  /// In gu, this message translates to:
  /// **'પગલું {step} / {total}'**
  String signupStepOf(int step, int total);

  /// No description provided for @signupStepAccount.
  ///
  /// In gu, this message translates to:
  /// **'ખાતું'**
  String get signupStepAccount;

  /// No description provided for @signupStepAbout.
  ///
  /// In gu, this message translates to:
  /// **'તમારા વિશે'**
  String get signupStepAbout;

  /// No description provided for @signupStepInterests.
  ///
  /// In gu, this message translates to:
  /// **'રસના વિષયો'**
  String get signupStepInterests;

  /// No description provided for @signupAccountIntro.
  ///
  /// In gu, this message translates to:
  /// **'તમારું નામ, ઈમેઇલ અને પાસવર્ડ લખો. ઈમેઇલ અને પાસવર્ડથી તમે ગમે ત્યારે સાઇન ઇન કરી શકશો.'**
  String get signupAccountIntro;

  /// No description provided for @signupAboutIntro.
  ///
  /// In gu, this message translates to:
  /// **'આ માહિતીથી ગુજરાત સફર તમારા માટે વધુ ઉપયોગી બને છે. તે ફક્ત તમે જ જોઈ શકો છો.'**
  String get signupAboutIntro;

  /// No description provided for @signupInterestsIntro.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની કઈ બાબતોમાં તમને રસ છે? જેટલા ગમે તેટલા પસંદ કરો.'**
  String get signupInterestsIntro;

  /// No description provided for @signupNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get signupNext;

  /// No description provided for @signupBack.
  ///
  /// In gu, this message translates to:
  /// **'પાછળ'**
  String get signupBack;

  /// No description provided for @signupWelcome.
  ///
  /// In gu, this message translates to:
  /// **'સ્વાગત છે, {name}!'**
  String signupWelcome(String name);

  /// No description provided for @signupVerifySent.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ઈમેઇલ પર ખાતરી માટેની લિંક મોકલી છે.'**
  String get signupVerifySent;

  /// No description provided for @signupProfileSaveFailed.
  ///
  /// In gu, this message translates to:
  /// **'ખાતું બન્યું, પણ માહિતી સાચવી શકાઈ નહીં. પ્રોફાઇલમાંથી ફરી પ્રયાસ કરો.'**
  String get signupProfileSaveFailed;

  /// No description provided for @signupEditEmail.
  ///
  /// In gu, this message translates to:
  /// **'ઈમેઇલ બદલો'**
  String get signupEditEmail;

  /// No description provided for @signupConsent.
  ///
  /// In gu, this message translates to:
  /// **'હું 13 વર્ષ કે તેથી વધુ ઉંમરનો/ની છું અને ગોપનીયતા નીતિ સાથે સહમત છું.'**
  String get signupConsent;

  /// No description provided for @signupConsentRequired.
  ///
  /// In gu, this message translates to:
  /// **'આગળ વધવા માટે આ સ્વીકારવું જરૂરી છે'**
  String get signupConsentRequired;

  /// No description provided for @signupReadPrivacy.
  ///
  /// In gu, this message translates to:
  /// **'ગોપનીયતા નીતિ વાંચો'**
  String get signupReadPrivacy;

  /// No description provided for @authValPasswordRule.
  ///
  /// In gu, this message translates to:
  /// **'ઓછામાં ઓછા 8 અક્ષર રાખો, જેમાં અક્ષર અને અંક બંને હોય'**
  String get authValPasswordRule;

  /// No description provided for @authPasswordHelp.
  ///
  /// In gu, this message translates to:
  /// **'ઓછામાં ઓછા 8 અક્ષર, અક્ષર અને અંક બંને સાથે'**
  String get authPasswordHelp;

  /// No description provided for @authPasswordWeak.
  ///
  /// In gu, this message translates to:
  /// **'નબળો પાસવર્ડ'**
  String get authPasswordWeak;

  /// No description provided for @authPasswordFair.
  ///
  /// In gu, this message translates to:
  /// **'ઠીક પાસવર્ડ'**
  String get authPasswordFair;

  /// No description provided for @authPasswordStrong.
  ///
  /// In gu, this message translates to:
  /// **'મજબૂત પાસવર્ડ'**
  String get authPasswordStrong;

  /// No description provided for @authErrorTooMany.
  ///
  /// In gu, this message translates to:
  /// **'ઘણા પ્રયાસો થયા. થોડી વાર પછી ફરી પ્રયાસ કરો.'**
  String get authErrorTooMany;

  /// No description provided for @authErrorNetwork.
  ///
  /// In gu, this message translates to:
  /// **'ઇન્ટરનેટ કનેક્શન નથી. ફરી પ્રયાસ કરો.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorDisabled.
  ///
  /// In gu, this message translates to:
  /// **'આ ખાતું બંધ કરાયું છે'**
  String get authErrorDisabled;

  /// No description provided for @profileFieldPhone.
  ///
  /// In gu, this message translates to:
  /// **'મોબાઇલ નંબર'**
  String get profileFieldPhone;

  /// No description provided for @profilePhoneHint.
  ///
  /// In gu, this message translates to:
  /// **'+91 98XXXXXXXX'**
  String get profilePhoneHint;

  /// No description provided for @profilePhoneHelp.
  ///
  /// In gu, this message translates to:
  /// **'વૈકલ્પિક. ફક્ત તમારી પ્રોફાઇલમાં રહે છે; અમે કૉલ કે SMS કરતા નથી.'**
  String get profilePhoneHelp;

  /// No description provided for @profileValPhone.
  ///
  /// In gu, this message translates to:
  /// **'સાચો મોબાઇલ નંબર લખો (7 થી 15 અંક)'**
  String get profileValPhone;

  /// No description provided for @profileFieldFrom.
  ///
  /// In gu, this message translates to:
  /// **'તમે ક્યાંથી છો?'**
  String get profileFieldFrom;

  /// No description provided for @homeAreaGujarat.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત'**
  String get homeAreaGujarat;

  /// No description provided for @homeAreaIndia.
  ///
  /// In gu, this message translates to:
  /// **'ભારતનું બીજું રાજ્ય'**
  String get homeAreaIndia;

  /// No description provided for @homeAreaAbroad.
  ///
  /// In gu, this message translates to:
  /// **'વિદેશ'**
  String get homeAreaAbroad;

  /// No description provided for @profileFieldDistrict.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લો'**
  String get profileFieldDistrict;

  /// No description provided for @profileDistrictHint.
  ///
  /// In gu, this message translates to:
  /// **'તમારો જિલ્લો પસંદ કરો'**
  String get profileDistrictHint;

  /// No description provided for @profileFieldState.
  ///
  /// In gu, this message translates to:
  /// **'રાજ્ય'**
  String get profileFieldState;

  /// No description provided for @profileFieldCountry.
  ///
  /// In gu, this message translates to:
  /// **'દેશ'**
  String get profileFieldCountry;

  /// No description provided for @profileFieldCity.
  ///
  /// In gu, this message translates to:
  /// **'શહેર કે ગામ'**
  String get profileFieldCity;

  /// No description provided for @profileFieldAge.
  ///
  /// In gu, this message translates to:
  /// **'ઉંમર'**
  String get profileFieldAge;

  /// No description provided for @profileFieldLanguage.
  ///
  /// In gu, this message translates to:
  /// **'એપની ભાષા'**
  String get profileFieldLanguage;

  /// No description provided for @profileFieldAbout.
  ///
  /// In gu, this message translates to:
  /// **'મારા વિશે'**
  String get profileFieldAbout;

  /// No description provided for @profileAboutHint.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સાથે તમારો નાતો, એક-બે વાક્યમાં'**
  String get profileAboutHint;

  /// No description provided for @profileFieldInterests.
  ///
  /// In gu, this message translates to:
  /// **'રસના વિષયો'**
  String get profileFieldInterests;

  /// No description provided for @profileOptional.
  ///
  /// In gu, this message translates to:
  /// **'વૈકલ્પિક'**
  String get profileOptional;

  /// No description provided for @profileJoinTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફરમાં જોડાઓ'**
  String get profileJoinTitle;

  /// No description provided for @profileJoinBenefitBackup.
  ///
  /// In gu, this message translates to:
  /// **'તમારો સંગ્રહ, સફર અને યાત્રાઓ દરેક ફોન પર સુરક્ષિત'**
  String get profileJoinBenefitBackup;

  /// No description provided for @profileJoinBenefitInterests.
  ///
  /// In gu, this message translates to:
  /// **'તમારા રસ મુજબ ગુજરાત શોધો'**
  String get profileJoinBenefitInterests;

  /// No description provided for @profileJoinBenefitSuggest.
  ///
  /// In gu, this message translates to:
  /// **'સુધારા અને નવાં સ્થળો સૂચવો'**
  String get profileJoinBenefitSuggest;

  /// No description provided for @profileMemberSince.
  ///
  /// In gu, this message translates to:
  /// **'{date}થી સભ્ય'**
  String profileMemberSince(String date);

  /// No description provided for @profileEmailVerified.
  ///
  /// In gu, this message translates to:
  /// **'ખાતરી થયેલ'**
  String get profileEmailVerified;

  /// No description provided for @profileEmailNotVerified.
  ///
  /// In gu, this message translates to:
  /// **'ઈમેઇલની ખાતરી બાકી છે'**
  String get profileEmailNotVerified;

  /// No description provided for @profileVerifyResend.
  ///
  /// In gu, this message translates to:
  /// **'લિંક ફરી મોકલો'**
  String get profileVerifyResend;

  /// No description provided for @profileVerifyCheck.
  ///
  /// In gu, this message translates to:
  /// **'મેં ખાતરી કરી'**
  String get profileVerifyCheck;

  /// No description provided for @profileVerifyStill.
  ///
  /// In gu, this message translates to:
  /// **'હજી ખાતરી થઈ નથી. ઈમેઇલમાંની લિંક ખોલો.'**
  String get profileVerifyStill;

  /// No description provided for @profileVerifyDone.
  ///
  /// In gu, this message translates to:
  /// **'ઈમેઇલની ખાતરી થઈ ગઈ'**
  String get profileVerifyDone;

  /// No description provided for @profileEdit.
  ///
  /// In gu, this message translates to:
  /// **'પ્રોફાઇલ બદલો'**
  String get profileEdit;

  /// No description provided for @profileDetails.
  ///
  /// In gu, this message translates to:
  /// **'મારી માહિતી'**
  String get profileDetails;

  /// No description provided for @profileNotAdded.
  ///
  /// In gu, this message translates to:
  /// **'ઉમેર્યું નથી'**
  String get profileNotAdded;

  /// No description provided for @profileStatRegions.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get profileStatRegions;

  /// No description provided for @profileStatSaved.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલું'**
  String get profileStatSaved;

  /// No description provided for @profileStatVisited.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત'**
  String get profileStatVisited;

  /// No description provided for @profileCompleteTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારી પ્રોફાઇલ પૂરી કરો'**
  String get profileCompleteTitle;

  /// No description provided for @profileCompleteBody.
  ///
  /// In gu, this message translates to:
  /// **'થોડી માહિતી ઉમેરો જેથી ગુજરાત સફર તમારા માટે વધુ ઉપયોગી બને.'**
  String get profileCompleteBody;

  /// No description provided for @profileCompleteButton.
  ///
  /// In gu, this message translates to:
  /// **'પ્રોફાઇલ પૂરી કરો'**
  String get profileCompleteButton;

  /// No description provided for @profileSectionActivity.
  ///
  /// In gu, this message translates to:
  /// **'મારી પ્રવૃત્તિ'**
  String get profileSectionActivity;

  /// No description provided for @profileSectionApp.
  ///
  /// In gu, this message translates to:
  /// **'એપ'**
  String get profileSectionApp;

  /// No description provided for @profileSectionAccount.
  ///
  /// In gu, this message translates to:
  /// **'ખાતું'**
  String get profileSectionAccount;

  /// No description provided for @profileChangePassword.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ બદલો'**
  String get profileChangePassword;

  /// No description provided for @profileChangePasswordBody.
  ///
  /// In gu, this message translates to:
  /// **'{email} પર પાસવર્ડ બદલવાની લિંક મોકલીએ?'**
  String profileChangePasswordBody(String email);

  /// No description provided for @profileSend.
  ///
  /// In gu, this message translates to:
  /// **'મોકલો'**
  String get profileSend;

  /// No description provided for @profileSave.
  ///
  /// In gu, this message translates to:
  /// **'સાચવો'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In gu, this message translates to:
  /// **'પ્રોફાઇલ સાચવી'**
  String get profileSaved;

  /// No description provided for @profileSaveFailed.
  ///
  /// In gu, this message translates to:
  /// **'પ્રોફાઇલ સાચવી શકાઈ નહીં. ફરી પ્રયાસ કરો.'**
  String get profileSaveFailed;

  /// No description provided for @profileSignedOut.
  ///
  /// In gu, this message translates to:
  /// **'તમે સાઇન આઉટ થયા'**
  String get profileSignedOut;

  /// No description provided for @profileLoadFailed.
  ///
  /// In gu, this message translates to:
  /// **'પ્રોફાઇલ લોડ થઈ નહીં'**
  String get profileLoadFailed;

  /// No description provided for @authShowPassword.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ બતાવો'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In gu, this message translates to:
  /// **'પાસવર્ડ છુપાવો'**
  String get authHidePassword;

  /// No description provided for @travellerLevel0.
  ///
  /// In gu, this message translates to:
  /// **'નવો મુસાફર'**
  String get travellerLevel0;

  /// No description provided for @travellerLevel1.
  ///
  /// In gu, this message translates to:
  /// **'મુસાફર'**
  String get travellerLevel1;

  /// No description provided for @travellerLevel2.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રી'**
  String get travellerLevel2;

  /// No description provided for @travellerLevel3.
  ///
  /// In gu, this message translates to:
  /// **'પ્રવાસી'**
  String get travellerLevel3;

  /// No description provided for @travellerLevel4.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના જાણકાર'**
  String get travellerLevel4;

  /// No description provided for @travellerLevel5.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના મિત્ર'**
  String get travellerLevel5;

  /// No description provided for @travellerLevelLabel.
  ///
  /// In gu, this message translates to:
  /// **'સ્તર {level}'**
  String travellerLevelLabel(int level);

  /// No description provided for @travellerPoints.
  ///
  /// In gu, this message translates to:
  /// **'{points} પોઇન્ટ'**
  String travellerPoints(int points);

  /// No description provided for @travellerNext.
  ///
  /// In gu, this message translates to:
  /// **'“{name}” બનવા માટે હજી {points} પોઇન્ટ'**
  String travellerNext(int points, String name);

  /// No description provided for @travellerMax.
  ///
  /// In gu, this message translates to:
  /// **'તમે સૌથી ઊંચા સ્તરે પહોંચ્યા છો!'**
  String get travellerMax;

  /// No description provided for @travellerHowTitle.
  ///
  /// In gu, this message translates to:
  /// **'પોઇન્ટ કેવી રીતે મળે?'**
  String get travellerHowTitle;

  /// No description provided for @travellerHowRegion.
  ///
  /// In gu, this message translates to:
  /// **'નવો પ્રદેશ શોધો'**
  String get travellerHowRegion;

  /// No description provided for @travellerHowVisit.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ સ્થળે જઈને “મારા પાસપોર્ટમાં સિક્કો” દબાવો'**
  String get travellerHowVisit;

  /// No description provided for @travellerHowCategory.
  ///
  /// In gu, this message translates to:
  /// **'નવી શ્રેણીની પહેલી પરંપરા ખોલો'**
  String get travellerHowCategory;

  /// No description provided for @travellerHowPage.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ પરંપરા કે કારીગરનું પાનું ખોલો'**
  String get travellerHowPage;

  /// No description provided for @travellerHowNote.
  ///
  /// In gu, this message translates to:
  /// **'પોઇન્ટ તમારી સફર અને મુલાકાતોમાંથી ગણાય છે, તેથી સફર સાફ કરવાથી તે પણ ઘટે.'**
  String get travellerHowNote;

  /// No description provided for @ringRegions.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get ringRegions;

  /// No description provided for @ringCategories.
  ///
  /// In gu, this message translates to:
  /// **'શ્રેણીઓ'**
  String get ringCategories;

  /// No description provided for @ringVisits.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાતો'**
  String get ringVisits;

  /// No description provided for @journeyRecentTitle.
  ///
  /// In gu, this message translates to:
  /// **'તાજેતરમાં જોયેલું'**
  String get journeyRecentTitle;

  /// No description provided for @regionTripTitle.
  ///
  /// In gu, this message translates to:
  /// **'{region}ની યાત્રાનું આયોજન'**
  String regionTripTitle(String region);

  /// No description provided for @regionTripBody.
  ///
  /// In gu, this message translates to:
  /// **'અહીંનાં {places} સ્થળો {days} દિવસમાં ગોઠવીને તમારી યાત્રા બનાવીએ. પછી દિવસ, ક્રમ અને સ્થળો ગમે તેમ બદલી શકો.'**
  String regionTripBody(int places, int days);

  /// No description provided for @regionTripButton.
  ///
  /// In gu, this message translates to:
  /// **'મારી યાત્રા બનાવો'**
  String get regionTripButton;

  /// No description provided for @regionTripName.
  ///
  /// In gu, this message translates to:
  /// **'{region} યાત્રા'**
  String regionTripName(String region);

  /// No description provided for @regionTripCreated.
  ///
  /// In gu, this message translates to:
  /// **'તમારી યાત્રા તૈયાર છે'**
  String get regionTripCreated;

  /// No description provided for @tripStartsIn.
  ///
  /// In gu, this message translates to:
  /// **'{days} દિવસ પછી શરૂ'**
  String tripStartsIn(int days);

  /// No description provided for @tripStartsTomorrow.
  ///
  /// In gu, this message translates to:
  /// **'કાલે શરૂ'**
  String get tripStartsTomorrow;

  /// No description provided for @tripStartsToday.
  ///
  /// In gu, this message translates to:
  /// **'આજે શરૂ'**
  String get tripStartsToday;

  /// No description provided for @tripOnDay.
  ///
  /// In gu, this message translates to:
  /// **'આજે દિવસ {day} / {total}'**
  String tripOnDay(int day, int total);

  /// No description provided for @tripFinished.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા પૂરી થઈ'**
  String get tripFinished;

  /// No description provided for @tripToday.
  ///
  /// In gu, this message translates to:
  /// **'આજે'**
  String get tripToday;

  /// No description provided for @tripAddPlaces.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળો ઉમેરો'**
  String get tripAddPlaces;

  /// No description provided for @tripAddPlacesTo.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n}માં વધુ ઉમેરો'**
  String tripAddPlacesTo(int n);

  /// No description provided for @tripPickerTitle.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n}માં ઉમેરો'**
  String tripPickerTitle(int n);

  /// No description provided for @tripPickerSearch.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ, પરંપરા કે કારીગર શોધો'**
  String get tripPickerSearch;

  /// No description provided for @tripPickerDone.
  ///
  /// In gu, this message translates to:
  /// **'થઈ ગયું'**
  String get tripPickerDone;

  /// No description provided for @tripPickerAdd.
  ///
  /// In gu, this message translates to:
  /// **'ઉમેરો'**
  String get tripPickerAdd;

  /// No description provided for @tripPickerAdded.
  ///
  /// In gu, this message translates to:
  /// **'ઉમેર્યું, ફરી દબાવીને કાઢો'**
  String get tripPickerAdded;

  /// No description provided for @tripPickerInOtherDay.
  ///
  /// In gu, this message translates to:
  /// **'આ યાત્રાના બીજા દિવસમાં છે'**
  String get tripPickerInOtherDay;

  /// No description provided for @tripPickerOtherDay.
  ///
  /// In gu, this message translates to:
  /// **'આ આ યાત્રાના બીજા દિવસમાં પહેલેથી છે'**
  String get tripPickerOtherDay;

  /// No description provided for @tripPickerNone.
  ///
  /// In gu, this message translates to:
  /// **'અહીં હજી કંઈ પ્રકાશિત થયું નથી.'**
  String get tripPickerNone;

  /// No description provided for @tripPickerNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'કંઈ મળ્યું નહીં. બીજો શબ્દ કે બીજી શ્રેણી અજમાવો.'**
  String get tripPickerNoMatch;

  /// No description provided for @tripPickerError.
  ///
  /// In gu, this message translates to:
  /// **'યાદી લાવી શકાઈ નહીં. ઇન્ટરનેટ તપાસો.'**
  String get tripPickerError;

  /// No description provided for @tripPickerRetry.
  ///
  /// In gu, this message translates to:
  /// **'ફરી પ્રયાસ કરો'**
  String get tripPickerRetry;

  /// No description provided for @journeyPrivacyBackedUp.
  ///
  /// In gu, this message translates to:
  /// **'તમારી સફર આ ફોનમાં છે અને તમારા એકાઉન્ટમાં બેકઅપ લેવાય છે.'**
  String get journeyPrivacyBackedUp;

  /// No description provided for @journeyShowAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું બતાવો ({count})'**
  String journeyShowAll(int count);

  /// No description provided for @journeyShowLess.
  ///
  /// In gu, this message translates to:
  /// **'ઓછું બતાવો'**
  String get journeyShowLess;

  /// No description provided for @journeyToday.
  ///
  /// In gu, this message translates to:
  /// **'આજે'**
  String get journeyToday;

  /// No description provided for @journeyYesterday.
  ///
  /// In gu, this message translates to:
  /// **'ગઈકાલે'**
  String get journeyYesterday;

  /// No description provided for @journeyDaysAgo.
  ///
  /// In gu, this message translates to:
  /// **'{days} દિવસ પહેલાં'**
  String journeyDaysAgo(int days);

  /// No description provided for @journeyNextRegion.
  ///
  /// In gu, this message translates to:
  /// **'હવે {region} શોધો'**
  String journeyNextRegion(String region);

  /// No description provided for @journeyStartTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારી સફર શરૂ કરો'**
  String get journeyStartTitle;

  /// No description provided for @journeyStartStep1.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ પ્રદેશ, હસ્તકલા કે સ્થળ ખોલો: તે અહીં તમારી સફરમાં ઉમેરાશે.'**
  String get journeyStartStep1;

  /// No description provided for @journeyStartStep2.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળે જાઓ ત્યારે “મારા પાસપોર્ટમાં સિક્કો” દબાવીને ચેક-ઇન કરો: સોનેરી સિક્કો મળશે.'**
  String get journeyStartStep2;

  /// No description provided for @journeyStartStep3.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશમાંથી એક ટેપમાં યાત્રા બનાવો.'**
  String get journeyStartStep3;

  /// No description provided for @journeyStartButton.
  ///
  /// In gu, this message translates to:
  /// **'શોધવાનું શરૂ કરો'**
  String get journeyStartButton;

  /// No description provided for @eventsViewList.
  ///
  /// In gu, this message translates to:
  /// **'યાદી'**
  String get eventsViewList;

  /// No description provided for @eventsViewMonth.
  ///
  /// In gu, this message translates to:
  /// **'મહિનો'**
  String get eventsViewMonth;

  /// No description provided for @eventsFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા'**
  String get eventsFilterAll;

  /// No description provided for @eventsAllRegions.
  ///
  /// In gu, this message translates to:
  /// **'બધા પ્રદેશ'**
  String get eventsAllRegions;

  /// No description provided for @eventsToday.
  ///
  /// In gu, this message translates to:
  /// **'આજે'**
  String get eventsToday;

  /// No description provided for @eventsThisMonth.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિને {count} ઉત્સવ-મેળા'**
  String eventsThisMonth(int count);

  /// No description provided for @eventsNextUp.
  ///
  /// In gu, this message translates to:
  /// **'આગળ આવી રહ્યું છે'**
  String get eventsNextUp;

  /// No description provided for @eventsPrevMonth.
  ///
  /// In gu, this message translates to:
  /// **'પાછલો મહિનો'**
  String get eventsPrevMonth;

  /// No description provided for @eventsNextMonth.
  ///
  /// In gu, this message translates to:
  /// **'આગલો મહિનો'**
  String get eventsNextMonth;

  /// No description provided for @eventsBackToToday.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિને પાછા જાઓ'**
  String get eventsBackToToday;

  /// No description provided for @eventsInMonth.
  ///
  /// In gu, this message translates to:
  /// **'{month}માં'**
  String eventsInMonth(String month);

  /// No description provided for @eventsNoneInMonth.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિના માટે હજી કોઈ ઉત્સવ ઉમેરાયો નથી.'**
  String get eventsNoneInMonth;

  /// No description provided for @eventsNoneOnDay.
  ///
  /// In gu, this message translates to:
  /// **'આ દિવસે કોઈ ઉત્સવ નથી.'**
  String get eventsNoneOnDay;

  /// No description provided for @eventsOnDayCount.
  ///
  /// In gu, this message translates to:
  /// **'{count} ઉત્સવ'**
  String eventsOnDayCount(int count);

  /// No description provided for @eventsSuggest.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવ કે મેળો સૂચવો'**
  String get eventsSuggest;

  /// No description provided for @eventsNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગી માટે કોઈ ઉત્સવ નથી.'**
  String get eventsNoMatch;

  /// No description provided for @eventsClearFilters.
  ///
  /// In gu, this message translates to:
  /// **'પસંદગી દૂર કરો'**
  String get eventsClearFilters;

  /// No description provided for @eventsMoreThisMonth.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિનાના બીજા ઉત્સવો'**
  String get eventsMoreThisMonth;

  /// No description provided for @suggestHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારું ગુજરાત, અમારી સાથે વહેંચો'**
  String get suggestHeroTitle;

  /// No description provided for @suggestHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'જે સ્થળ, કલા કે કારીગર એપમાં નથી, તે અમને જણાવો. અમારી ટીમ ખાતરી કરીને ઉમેરશે.'**
  String get suggestHeroBody;

  /// No description provided for @suggestFixHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ પાનું વધુ સાચું બનાવો'**
  String get suggestFixHeroTitle;

  /// No description provided for @suggestFixHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'કંઈ ખોટું, જૂનું કે અધૂરું લાગે તો જણાવો. ટીમ સ્રોત સાથે તપાસીને સુધારશે.'**
  String get suggestFixHeroBody;

  /// No description provided for @suggestStepSend.
  ///
  /// In gu, this message translates to:
  /// **'તમે મોકલો'**
  String get suggestStepSend;

  /// No description provided for @suggestStepCheck.
  ///
  /// In gu, this message translates to:
  /// **'ટીમ તપાસે'**
  String get suggestStepCheck;

  /// No description provided for @suggestStepAdded.
  ///
  /// In gu, this message translates to:
  /// **'એપમાં ઉમેરાય'**
  String get suggestStepAdded;

  /// No description provided for @suggestSectionKind.
  ///
  /// In gu, this message translates to:
  /// **'તમે શું સૂચવવા માંગો છો?'**
  String get suggestSectionKind;

  /// No description provided for @suggestSectionIssue.
  ///
  /// In gu, this message translates to:
  /// **'શું ખોટું છે?'**
  String get suggestSectionIssue;

  /// No description provided for @suggestSectionDetails.
  ///
  /// In gu, this message translates to:
  /// **'વિગતો'**
  String get suggestSectionDetails;

  /// No description provided for @suggestSectionText.
  ///
  /// In gu, this message translates to:
  /// **'તમારી વાત'**
  String get suggestSectionText;

  /// No description provided for @suggestSectionBasis.
  ///
  /// In gu, this message translates to:
  /// **'તમને કેવી રીતે ખબર?'**
  String get suggestSectionBasis;

  /// No description provided for @suggestKindPlaceHint.
  ///
  /// In gu, this message translates to:
  /// **'મંદિર, વાવ, કિલ્લો, ગામ'**
  String get suggestKindPlaceHint;

  /// No description provided for @suggestKindTraditionHint.
  ///
  /// In gu, this message translates to:
  /// **'કલા, નૃત્ય, ગીત, વાનગી'**
  String get suggestKindTraditionHint;

  /// No description provided for @suggestKindArtisanHint.
  ///
  /// In gu, this message translates to:
  /// **'હુન્નર સાચવતા લોકો'**
  String get suggestKindArtisanHint;

  /// No description provided for @suggestKindOtherHint.
  ///
  /// In gu, this message translates to:
  /// **'એપ માટે કોઈ વિચાર'**
  String get suggestKindOtherHint;

  /// No description provided for @suggestIssueWrongInfo.
  ///
  /// In gu, this message translates to:
  /// **'ખોટી માહિતી'**
  String get suggestIssueWrongInfo;

  /// No description provided for @suggestIssueSpelling.
  ///
  /// In gu, this message translates to:
  /// **'જોડણી કે ભાષા'**
  String get suggestIssueSpelling;

  /// No description provided for @suggestIssuePhoto.
  ///
  /// In gu, this message translates to:
  /// **'ફોટો'**
  String get suggestIssuePhoto;

  /// No description provided for @suggestIssueMissing.
  ///
  /// In gu, this message translates to:
  /// **'માહિતી ખૂટે છે'**
  String get suggestIssueMissing;

  /// No description provided for @suggestIssueChanged.
  ///
  /// In gu, this message translates to:
  /// **'સમય કે વિગત બદલાઈ'**
  String get suggestIssueChanged;

  /// No description provided for @suggestIssueOther.
  ///
  /// In gu, this message translates to:
  /// **'બીજું'**
  String get suggestIssueOther;

  /// No description provided for @suggestNamePlace.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળનું નામ'**
  String get suggestNamePlace;

  /// No description provided for @suggestNameTradition.
  ///
  /// In gu, this message translates to:
  /// **'કલા કે પરંપરાનું નામ'**
  String get suggestNameTradition;

  /// No description provided for @suggestNameArtisan.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરનું નામ કે તેમની કલા'**
  String get suggestNameArtisan;

  /// No description provided for @suggestNameNeeded.
  ///
  /// In gu, this message translates to:
  /// **'નામ લખો'**
  String get suggestNameNeeded;

  /// No description provided for @suggestRegionLabel.
  ///
  /// In gu, this message translates to:
  /// **'કયા પ્રદેશમાં? (વૈકલ્પિક)'**
  String get suggestRegionLabel;

  /// No description provided for @suggestPlaceLabel.
  ///
  /// In gu, this message translates to:
  /// **'ગામ, શહેર કે જિલ્લો (વૈકલ્પિક)'**
  String get suggestPlaceLabel;

  /// No description provided for @suggestTipsTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ લખશો તો ટીમને મદદ મળશે'**
  String get suggestTipsTitle;

  /// No description provided for @suggestTipsPlace.
  ///
  /// In gu, this message translates to:
  /// **'તે શા માટે ખાસ છે\nનજીકનું ગામ કે કેવી રીતે પહોંચવું\nક્યારે જવું સારું'**
  String get suggestTipsPlace;

  /// No description provided for @suggestTipsTradition.
  ///
  /// In gu, this message translates to:
  /// **'તે શું છે અને કેવી રીતે થાય છે\nક્યાં અને ક્યારે જોવા મળે\nકોણ તેને સાચવે છે'**
  String get suggestTipsTradition;

  /// No description provided for @suggestTipsArtisan.
  ///
  /// In gu, this message translates to:
  /// **'તેઓ કઈ કલા કરે છે\nકયા ગામ કે શહેરમાં\nતેમનો ફોન નંબર ન લખો: ટીમ જાતે ખાતરી કરશે'**
  String get suggestTipsArtisan;

  /// No description provided for @suggestTipsCorrection.
  ///
  /// In gu, this message translates to:
  /// **'શું ખોટું કે અધૂરું છે\nસાચું શું હોવું જોઈએ\nતમને ક્યાંથી ખબર પડી'**
  String get suggestTipsCorrection;

  /// No description provided for @suggestTipsOther.
  ///
  /// In gu, this message translates to:
  /// **'તમારો વિચાર\nતે કોને ઉપયોગી થશે'**
  String get suggestTipsOther;

  /// No description provided for @suggestBasisSeen.
  ///
  /// In gu, this message translates to:
  /// **'મેં જાતે જોયું છે'**
  String get suggestBasisSeen;

  /// No description provided for @suggestBasisLocal.
  ///
  /// In gu, this message translates to:
  /// **'સ્થાનિક જાણકારી'**
  String get suggestBasisLocal;

  /// No description provided for @suggestBasisOnline.
  ///
  /// In gu, this message translates to:
  /// **'ઓનલાઈન સ્રોત'**
  String get suggestBasisOnline;

  /// No description provided for @suggestPrivacyTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારું સૂચન સુરક્ષિત છે'**
  String get suggestPrivacyTitle;

  /// No description provided for @suggestLeaveTitle.
  ///
  /// In gu, this message translates to:
  /// **'સૂચન છોડી દેવું?'**
  String get suggestLeaveTitle;

  /// No description provided for @suggestLeaveBody.
  ///
  /// In gu, this message translates to:
  /// **'તમે લખેલું હજી મોકલાયું નથી અને ગુમાવાશે.'**
  String get suggestLeaveBody;

  /// No description provided for @suggestLeaveStay.
  ///
  /// In gu, this message translates to:
  /// **'લખતા રહો'**
  String get suggestLeaveStay;

  /// No description provided for @suggestLeaveGo.
  ///
  /// In gu, this message translates to:
  /// **'છોડી દો'**
  String get suggestLeaveGo;

  /// No description provided for @suggestThanksTitle.
  ///
  /// In gu, this message translates to:
  /// **'આભાર!'**
  String get suggestThanksTitle;

  /// No description provided for @suggestThanksBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારું સૂચન ટીમ પાસે પહોંચી ગયું છે. તપાસ પછી જવાબ \"મારાં સૂચનો\"માં દેખાશે.'**
  String get suggestThanksBody;

  /// No description provided for @suggestThanksMine.
  ///
  /// In gu, this message translates to:
  /// **'મારાં સૂચનો જુઓ'**
  String get suggestThanksMine;

  /// No description provided for @suggestThanksAnother.
  ///
  /// In gu, this message translates to:
  /// **'બીજું સૂચન મોકલો'**
  String get suggestThanksAnother;

  /// No description provided for @suggestThanksBack.
  ///
  /// In gu, this message translates to:
  /// **'પાછા જાઓ'**
  String get suggestThanksBack;

  /// No description provided for @suggestSignInTitle.
  ///
  /// In gu, this message translates to:
  /// **'સૂચન મોકલવા સાઇન ઇન કરો'**
  String get suggestSignInTitle;

  /// No description provided for @suggestRegister.
  ///
  /// In gu, this message translates to:
  /// **'નવું એકાઉન્ટ બનાવો'**
  String get suggestRegister;

  /// No description provided for @mySuggestionsCount.
  ///
  /// In gu, this message translates to:
  /// **'{count} સૂચન · {added} એપમાં ઉમેર્યાં'**
  String mySuggestionsCount(int count, int added);

  /// No description provided for @mySuggestionsFirst.
  ///
  /// In gu, this message translates to:
  /// **'પહેલું સૂચન મોકલો'**
  String get mySuggestionsFirst;

  /// No description provided for @mySuggestionsEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'તમે જાણતા હો એવું સ્થળ, કલા કે કારીગર એપમાં ઉમેરવામાં મદદ કરો.'**
  String get mySuggestionsEmptyBody;

  /// No description provided for @suggestDeleteConfirm.
  ///
  /// In gu, this message translates to:
  /// **'આ સૂચન કાઢી નાખવું?'**
  String get suggestDeleteConfirm;

  /// No description provided for @suggestDeleteBody.
  ///
  /// In gu, this message translates to:
  /// **'ટીમ તેને હવે જોઈ શકશે નહીં.'**
  String get suggestDeleteBody;

  /// No description provided for @suggestCancel.
  ///
  /// In gu, this message translates to:
  /// **'રદ કરો'**
  String get suggestCancel;

  /// No description provided for @suggestTeamFrom.
  ///
  /// In gu, this message translates to:
  /// **'ટીમ તરફથી'**
  String get suggestTeamFrom;

  /// No description provided for @routesTitle.
  ///
  /// In gu, this message translates to:
  /// **'તૈયાર યાત્રા માર્ગ'**
  String get routesTitle;

  /// No description provided for @routesSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફરની ટીમે તપાસીને બનાવેલા'**
  String get routesSubtitle;

  /// No description provided for @routesForRegion.
  ///
  /// In gu, this message translates to:
  /// **'{region}ના તૈયાર માર્ગ'**
  String routesForRegion(String region);

  /// No description provided for @routeMeta.
  ///
  /// In gu, this message translates to:
  /// **'{days} દિવસ · {stops} સ્થળ'**
  String routeMeta(int days, int stops);

  /// No description provided for @routeByTeam.
  ///
  /// In gu, this message translates to:
  /// **'ટીમે તપાસેલો માર્ગ'**
  String get routeByTeam;

  /// No description provided for @routeBestTime.
  ///
  /// In gu, this message translates to:
  /// **'જવાનો સારો સમય'**
  String get routeBestTime;

  /// No description provided for @routeTips.
  ///
  /// In gu, this message translates to:
  /// **'ટીમની સલાહ'**
  String get routeTips;

  /// No description provided for @routeDay.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n}'**
  String routeDay(int n);

  /// No description provided for @routeCopy.
  ///
  /// In gu, this message translates to:
  /// **'મારી યાત્રામાં ઉમેરો'**
  String get routeCopy;

  /// No description provided for @routeCopied.
  ///
  /// In gu, this message translates to:
  /// **'\"{title}\" તમારી યાત્રાઓમાં ઉમેર્યો'**
  String routeCopied(String title);

  /// No description provided for @routeCopyFull.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાઓની મર્યાદા પૂરી થઈ. કોઈ જૂની યાત્રા કાઢી નાખો.'**
  String get routeCopyFull;

  /// No description provided for @routeCopyNote.
  ///
  /// In gu, this message translates to:
  /// **'તમારી નકલમાં સ્થળો ઉમેરી, કાઢી કે ફેરવી શકો છો.'**
  String get routeCopyNote;

  /// No description provided for @routeView.
  ///
  /// In gu, this message translates to:
  /// **'જુઓ'**
  String get routeView;

  /// No description provided for @routeNotFound.
  ///
  /// In gu, this message translates to:
  /// **'આ માર્ગ હવે ઉપલબ્ધ નથી.'**
  String get routeNotFound;

  /// No description provided for @routeCheckTimes.
  ///
  /// In gu, this message translates to:
  /// **'જતાં પહેલાં સમય અને ખુલવાના દિવસો તપાસી લો.'**
  String get routeCheckTimes;

  /// No description provided for @craftsHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની હસ્તકલા'**
  String get craftsHeroTitle;

  /// No description provided for @craftsHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'હાથના હુન્નર, પેઢીઓની પરંપરા: દરેક ટાંકો, દરેક છાપ એક વાર્તા કહે છે.'**
  String get craftsHeroBody;

  /// No description provided for @craftsStatCrafts.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} હસ્તકલા} =1{1 હસ્તકલા} other{{n} હસ્તકલા}}'**
  String craftsStatCrafts(int n);

  /// No description provided for @craftsStatMakers.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} કારીગરો} =1{1 કારીગર} other{{n} કારીગરો}}'**
  String craftsStatMakers(int n);

  /// No description provided for @craftsStatProducts.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} ઉત્પાદનો} =1{1 ઉત્પાદન} other{{n} ઉત્પાદનો}}'**
  String craftsStatProducts(int n);

  /// No description provided for @craftsProgress.
  ///
  /// In gu, this message translates to:
  /// **'તમે {total}માંથી {seen} હસ્તકલા શોધી'**
  String craftsProgress(int seen, int total);

  /// No description provided for @craftsProgressAll.
  ///
  /// In gu, this message translates to:
  /// **'વાહ! તમે બધી હસ્તકલા શોધી લીધી'**
  String get craftsProgressAll;

  /// No description provided for @craftsProgressNone.
  ///
  /// In gu, this message translates to:
  /// **'હસ્તકલા ખોલો અને તમારા પાસપોર્ટમાં સિક્કો મેળવો'**
  String get craftsProgressNone;

  /// No description provided for @craftsPassport.
  ///
  /// In gu, this message translates to:
  /// **'પાસપોર્ટ'**
  String get craftsPassport;

  /// No description provided for @craftsSpotlight.
  ///
  /// In gu, this message translates to:
  /// **'આજની ખાસ હસ્તકલા'**
  String get craftsSpotlight;

  /// No description provided for @craftsLearnMore.
  ///
  /// In gu, this message translates to:
  /// **'વધુ જાણો'**
  String get craftsLearnMore;

  /// No description provided for @craftsAll.
  ///
  /// In gu, this message translates to:
  /// **'બધી હસ્તકલા'**
  String get craftsAll;

  /// No description provided for @craftsAllChip.
  ///
  /// In gu, this message translates to:
  /// **'બધું'**
  String get craftsAllChip;

  /// No description provided for @craftsNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ હસ્તકલા નથી.'**
  String get craftsNoMatch;

  /// No description provided for @craftsDiscovered.
  ///
  /// In gu, this message translates to:
  /// **'શોધ્યું'**
  String get craftsDiscovered;

  /// No description provided for @craftsMakersCount.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} કારીગરો} =1{1 કારીગર} other{{n} કારીગરો}}'**
  String craftsMakersCount(int n);

  /// No description provided for @craftsMakersTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરોને મળો'**
  String get craftsMakersTitle;

  /// No description provided for @craftsMakersBody.
  ///
  /// In gu, this message translates to:
  /// **'આ હુન્નર જીવંત રાખનારા લોકો.'**
  String get craftsMakersBody;

  /// No description provided for @craftsSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા જુઓ'**
  String get craftsSeeAll;

  /// No description provided for @craftsBuyTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર પાસેથી સીધું ખરીદો'**
  String get craftsBuyTitle;

  /// No description provided for @craftsBuyBody.
  ///
  /// In gu, this message translates to:
  /// **'એપ કંઈ વેચતી નથી અને કમિશન લેતી નથી: કિંમત અને ડિલિવરી કારીગર સાથે નક્કી કરો.'**
  String get craftsBuyBody;

  /// No description provided for @craftsSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ હસ્તકલા ખૂટે છે?'**
  String get craftsSuggestTitle;

  /// No description provided for @craftsSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'પટોળા, બાંધણી, અજરખ, કે તમારા ગામની કોઈ કળા: અમને જણાવો. અમારી ટીમ તપાસીને ઉમેરશે.'**
  String get craftsSuggestBody;

  /// No description provided for @craftsSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'હસ્તકલા સૂચવો'**
  String get craftsSuggestButton;

  /// No description provided for @craftsEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'હસ્તકલાની માહિતી ઉમેરાઈ રહી છે'**
  String get craftsEmptyTitle;

  /// No description provided for @craftsEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'અમારી ટીમ દરેક હસ્તકલા વિશ્વસનીય સ્ત્રોત સાથે તપાસીને ઉમેરે છે. ત્યાં સુધી તમે જાણો છો તે હસ્તકલા સૂચવો.'**
  String get craftsEmptyBody;

  /// No description provided for @musicHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતનું સંગીત'**
  String get musicHeroTitle;

  /// No description provided for @musicHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'ગરબાના તાલથી હાલરડાની હૂંફ સુધી: સાંભળો, ગાયકને ઓળખો, ગીતનો અર્થ જાણો.'**
  String get musicHeroBody;

  /// No description provided for @musicStatSongs.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} ગીતો} =1{1 ગીત} other{{n} ગીતો}}'**
  String musicStatSongs(int n);

  /// No description provided for @musicStatSingers.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} ગાયકો} =1{1 ગાયક} other{{n} ગાયકો}}'**
  String musicStatSingers(int n);

  /// No description provided for @musicShuffleAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું મિક્સ વગાડો'**
  String get musicShuffleAll;

  /// No description provided for @musicPlayAll.
  ///
  /// In gu, this message translates to:
  /// **'વગાડો'**
  String get musicPlayAll;

  /// No description provided for @musicShuffle.
  ///
  /// In gu, this message translates to:
  /// **'મિક્સ'**
  String get musicShuffle;

  /// No description provided for @musicSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'ગીત, ગાયક, ગામ કે શબ્દો શોધો'**
  String get musicSearchHint;

  /// No description provided for @musicLiked.
  ///
  /// In gu, this message translates to:
  /// **'ગમતાં ગીતો'**
  String get musicLiked;

  /// No description provided for @musicLibrary.
  ///
  /// In gu, this message translates to:
  /// **'મારું સંગીત'**
  String get musicLibrary;

  /// No description provided for @musicDownloads.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ કરેલાં'**
  String get musicDownloads;

  /// No description provided for @musicAllSongs.
  ///
  /// In gu, this message translates to:
  /// **'બધાં ગીતો'**
  String get musicAllSongs;

  /// No description provided for @musicRecent.
  ///
  /// In gu, this message translates to:
  /// **'હમણાં સાંભળેલું'**
  String get musicRecent;

  /// No description provided for @musicHourMorning.
  ///
  /// In gu, this message translates to:
  /// **'સવારનાં ગીતો'**
  String get musicHourMorning;

  /// No description provided for @musicHourEvening.
  ///
  /// In gu, this message translates to:
  /// **'સાંજનાં ગીતો'**
  String get musicHourEvening;

  /// No description provided for @musicHourNight.
  ///
  /// In gu, this message translates to:
  /// **'સૂતા પહેલાં'**
  String get musicHourNight;

  /// No description provided for @musicPlaylists.
  ///
  /// In gu, this message translates to:
  /// **'ખાસ તૈયાર કરેલી યાદીઓ'**
  String get musicPlaylists;

  /// No description provided for @musicSingers.
  ///
  /// In gu, this message translates to:
  /// **'ગાયકો'**
  String get musicSingers;

  /// No description provided for @musicSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા જુઓ'**
  String get musicSeeAll;

  /// No description provided for @musicNew.
  ///
  /// In gu, this message translates to:
  /// **'નવાં ઉમેરેલાં'**
  String get musicNew;

  /// No description provided for @musicRegions.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ રેડિયો'**
  String get musicRegions;

  /// No description provided for @musicRegionsBody.
  ///
  /// In gu, this message translates to:
  /// **'એક પ્રદેશ પસંદ કરો અને ત્યાંનાં ગીતો સાંભળો.'**
  String get musicRegionsBody;

  /// No description provided for @musicRegionPlay.
  ///
  /// In gu, this message translates to:
  /// **'{region} રેડિયો વગાડો'**
  String musicRegionPlay(String region);

  /// No description provided for @musicDecades.
  ///
  /// In gu, this message translates to:
  /// **'દાયકાઓની સફર'**
  String get musicDecades;

  /// No description provided for @musicDecade.
  ///
  /// In gu, this message translates to:
  /// **'{year}નો દાયકો'**
  String musicDecade(String year);

  /// No description provided for @musicReading.
  ///
  /// In gu, this message translates to:
  /// **'સંગીત વિશે જાણો'**
  String get musicReading;

  /// No description provided for @musicSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામનું કોઈ ગીત છે?'**
  String get musicSuggestTitle;

  /// No description provided for @musicSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'લોકગીત, ગાયક કે મંડળી વિશે જણાવો. પરવાનગી અને સ્ત્રોત તપાસીને અમારી ટીમ ઉમેરશે.'**
  String get musicSuggestBody;

  /// No description provided for @musicSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'ગીત સૂચવો'**
  String get musicSuggestButton;

  /// No description provided for @musicEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગીતો ઉમેરાઈ રહ્યાં છે'**
  String get musicEmptyTitle;

  /// No description provided for @musicEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'અહીં એવાં જ ગીતો આવશે જેને વગાડવાની પરવાનગી છે, ગાયકના નામ અને સાચી માહિતી સાથે.'**
  String get musicEmptyBody;

  /// No description provided for @musicTypeGarba.
  ///
  /// In gu, this message translates to:
  /// **'ગરબા'**
  String get musicTypeGarba;

  /// No description provided for @musicTypeRaas.
  ///
  /// In gu, this message translates to:
  /// **'રાસ'**
  String get musicTypeRaas;

  /// No description provided for @musicTypeBhajan.
  ///
  /// In gu, this message translates to:
  /// **'ભજન'**
  String get musicTypeBhajan;

  /// No description provided for @musicTypePrabhatiya.
  ///
  /// In gu, this message translates to:
  /// **'પ્રભાતિયાં'**
  String get musicTypePrabhatiya;

  /// No description provided for @musicTypeLagnaGeet.
  ///
  /// In gu, this message translates to:
  /// **'લગ્નગીત'**
  String get musicTypeLagnaGeet;

  /// No description provided for @musicTypeHalarda.
  ///
  /// In gu, this message translates to:
  /// **'હાલરડાં'**
  String get musicTypeHalarda;

  /// No description provided for @musicTypeDayro.
  ///
  /// In gu, this message translates to:
  /// **'ડાયરો'**
  String get musicTypeDayro;

  /// No description provided for @musicTypeLokgeet.
  ///
  /// In gu, this message translates to:
  /// **'લોકગીત'**
  String get musicTypeLokgeet;

  /// No description provided for @musicTypeDuhaChhand.
  ///
  /// In gu, this message translates to:
  /// **'દુહા-છંદ'**
  String get musicTypeDuhaChhand;

  /// No description provided for @musicTypeSugamSangeet.
  ///
  /// In gu, this message translates to:
  /// **'સુગમ સંગીત'**
  String get musicTypeSugamSangeet;

  /// No description provided for @musicTypeInstrumental.
  ///
  /// In gu, this message translates to:
  /// **'વાદ્ય સંગીત'**
  String get musicTypeInstrumental;

  /// No description provided for @musicTypeOther.
  ///
  /// In gu, this message translates to:
  /// **'અન્ય'**
  String get musicTypeOther;

  /// No description provided for @musicOccasionNavratri.
  ///
  /// In gu, this message translates to:
  /// **'નવરાત્રિ'**
  String get musicOccasionNavratri;

  /// No description provided for @musicOccasionWedding.
  ///
  /// In gu, this message translates to:
  /// **'લગ્ન'**
  String get musicOccasionWedding;

  /// No description provided for @musicOccasionUttarayan.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્તરાયણ'**
  String get musicOccasionUttarayan;

  /// No description provided for @musicOccasionHoli.
  ///
  /// In gu, this message translates to:
  /// **'હોળી'**
  String get musicOccasionHoli;

  /// No description provided for @musicOccasionJanmashtami.
  ///
  /// In gu, this message translates to:
  /// **'જન્માષ્ટમી'**
  String get musicOccasionJanmashtami;

  /// No description provided for @musicOccasionMorning.
  ///
  /// In gu, this message translates to:
  /// **'સવાર'**
  String get musicOccasionMorning;

  /// No description provided for @musicOccasionEvening.
  ///
  /// In gu, this message translates to:
  /// **'સાંજ'**
  String get musicOccasionEvening;

  /// No description provided for @musicOccasionBedtime.
  ///
  /// In gu, this message translates to:
  /// **'સૂવાનો સમય'**
  String get musicOccasionBedtime;

  /// No description provided for @musicPlay.
  ///
  /// In gu, this message translates to:
  /// **'વગાડો'**
  String get musicPlay;

  /// No description provided for @musicPause.
  ///
  /// In gu, this message translates to:
  /// **'થોભાવો'**
  String get musicPause;

  /// No description provided for @musicNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળનું ગીત'**
  String get musicNext;

  /// No description provided for @musicPrevious.
  ///
  /// In gu, this message translates to:
  /// **'પાછલું ગીત'**
  String get musicPrevious;

  /// No description provided for @musicClose.
  ///
  /// In gu, this message translates to:
  /// **'સંગીત બંધ કરો'**
  String get musicClose;

  /// No description provided for @musicOpenPlayer.
  ///
  /// In gu, this message translates to:
  /// **'પ્લેયર ખોલો'**
  String get musicOpenPlayer;

  /// No description provided for @musicNowPlaying.
  ///
  /// In gu, this message translates to:
  /// **'હમણાં વાગે છે'**
  String get musicNowPlaying;

  /// No description provided for @musicPlayingFrom.
  ///
  /// In gu, this message translates to:
  /// **'{source}માંથી'**
  String musicPlayingFrom(String source);

  /// No description provided for @musicShuffleOn.
  ///
  /// In gu, this message translates to:
  /// **'મિક્સ ચાલુ'**
  String get musicShuffleOn;

  /// No description provided for @musicShuffleOff.
  ///
  /// In gu, this message translates to:
  /// **'મિક્સ બંધ'**
  String get musicShuffleOff;

  /// No description provided for @musicRepeatOff.
  ///
  /// In gu, this message translates to:
  /// **'ફરી વગાડવું બંધ'**
  String get musicRepeatOff;

  /// No description provided for @musicRepeatAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં ફરી વગાડો'**
  String get musicRepeatAll;

  /// No description provided for @musicRepeatOne.
  ///
  /// In gu, this message translates to:
  /// **'આ ગીત ફરી વગાડો'**
  String get musicRepeatOne;

  /// No description provided for @musicSpeed.
  ///
  /// In gu, this message translates to:
  /// **'ઝડપ'**
  String get musicSpeed;

  /// No description provided for @musicSpeedNote.
  ///
  /// In gu, this message translates to:
  /// **'ગરબાનાં સ્ટેપ કે ગીતના શબ્દો શીખવા માટે ધીમું કરો.'**
  String get musicSpeedNote;

  /// No description provided for @musicSleep.
  ///
  /// In gu, this message translates to:
  /// **'સ્લીપ ટાઇમર'**
  String get musicSleep;

  /// No description provided for @musicSleepMinutes.
  ///
  /// In gu, this message translates to:
  /// **'{n} મિનિટ'**
  String musicSleepMinutes(int n);

  /// No description provided for @musicSleepSong.
  ///
  /// In gu, this message translates to:
  /// **'આ ગીત પૂરું થાય ત્યારે'**
  String get musicSleepSong;

  /// No description provided for @musicSleepOff.
  ///
  /// In gu, this message translates to:
  /// **'ટાઇમર બંધ કરો'**
  String get musicSleepOff;

  /// No description provided for @musicSleepSet.
  ///
  /// In gu, this message translates to:
  /// **'{n} મિનિટ પછી સંગીત બંધ થશે'**
  String musicSleepSet(int n);

  /// No description provided for @musicSleepSongSet.
  ///
  /// In gu, this message translates to:
  /// **'આ ગીત પછી સંગીત બંધ થશે'**
  String get musicSleepSongSet;

  /// No description provided for @musicLyrics.
  ///
  /// In gu, this message translates to:
  /// **'ગીતના શબ્દો'**
  String get musicLyrics;

  /// No description provided for @musicLyricsOpen.
  ///
  /// In gu, this message translates to:
  /// **'આખા શબ્દો જુઓ'**
  String get musicLyricsOpen;

  /// No description provided for @musicLyricsSync.
  ///
  /// In gu, this message translates to:
  /// **'પંક્તિ પર ટૅપ કરો, ગીત ત્યાં પહોંચશે.'**
  String get musicLyricsSync;

  /// No description provided for @musicQueue.
  ///
  /// In gu, this message translates to:
  /// **'આગળ શું વાગશે'**
  String get musicQueue;

  /// No description provided for @musicQueueEmpty.
  ///
  /// In gu, this message translates to:
  /// **'આ છેલ્લું ગીત છે. કોઈ ગીતના મેનૂમાંથી \"કતારમાં ઉમેરો\" પસંદ કરો.'**
  String get musicQueueEmpty;

  /// No description provided for @musicQueueRemove.
  ///
  /// In gu, this message translates to:
  /// **'કતારમાંથી કાઢો'**
  String get musicQueueRemove;

  /// No description provided for @musicMeaning.
  ///
  /// In gu, this message translates to:
  /// **'ગીતનો અર્થ અને વાર્તા'**
  String get musicMeaning;

  /// No description provided for @musicCredits.
  ///
  /// In gu, this message translates to:
  /// **'ગીતની વિગત'**
  String get musicCredits;

  /// No description provided for @musicSimilar.
  ///
  /// In gu, this message translates to:
  /// **'આવાં જ બીજાં ગીતો'**
  String get musicSimilar;

  /// No description provided for @musicRelated.
  ///
  /// In gu, this message translates to:
  /// **'આ સાથે જોડાયેલું'**
  String get musicRelated;

  /// No description provided for @musicFieldSinger.
  ///
  /// In gu, this message translates to:
  /// **'ગાયક'**
  String get musicFieldSinger;

  /// No description provided for @musicFieldType.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર'**
  String get musicFieldType;

  /// No description provided for @musicFieldRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get musicFieldRegion;

  /// No description provided for @musicFieldPlace.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ'**
  String get musicFieldPlace;

  /// No description provided for @musicFieldReleased.
  ///
  /// In gu, this message translates to:
  /// **'રજૂ થયું'**
  String get musicFieldReleased;

  /// No description provided for @musicFieldRecorded.
  ///
  /// In gu, this message translates to:
  /// **'રેકોર્ડિંગ'**
  String get musicFieldRecorded;

  /// No description provided for @musicFieldOccasion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રસંગ'**
  String get musicFieldOccasion;

  /// No description provided for @musicFieldLyricist.
  ///
  /// In gu, this message translates to:
  /// **'ગીતકાર'**
  String get musicFieldLyricist;

  /// No description provided for @musicFieldComposer.
  ///
  /// In gu, this message translates to:
  /// **'સંગીતકાર'**
  String get musicFieldComposer;

  /// No description provided for @musicFieldAlbum.
  ///
  /// In gu, this message translates to:
  /// **'આલ્બમ'**
  String get musicFieldAlbum;

  /// No description provided for @musicFieldInstruments.
  ///
  /// In gu, this message translates to:
  /// **'વાદ્યો'**
  String get musicFieldInstruments;

  /// No description provided for @musicFieldLanguage.
  ///
  /// In gu, this message translates to:
  /// **'ભાષા / બોલી'**
  String get musicFieldLanguage;

  /// No description provided for @musicFieldLength.
  ///
  /// In gu, this message translates to:
  /// **'લંબાઈ'**
  String get musicFieldLength;

  /// No description provided for @musicFieldKind.
  ///
  /// In gu, this message translates to:
  /// **'રચના'**
  String get musicFieldKind;

  /// No description provided for @musicTraditional.
  ///
  /// In gu, this message translates to:
  /// **'પારંપરિક'**
  String get musicTraditional;

  /// No description provided for @musicLive.
  ///
  /// In gu, this message translates to:
  /// **'લાઇવ રેકોર્ડિંગ'**
  String get musicLive;

  /// No description provided for @musicFieldRights.
  ///
  /// In gu, this message translates to:
  /// **'પરવાનગી'**
  String get musicFieldRights;

  /// No description provided for @musicFieldSources.
  ///
  /// In gu, this message translates to:
  /// **'સ્ત્રોત'**
  String get musicFieldSources;

  /// No description provided for @musicMenu.
  ///
  /// In gu, this message translates to:
  /// **'{title}: વધુ વિકલ્પો'**
  String musicMenu(String title);

  /// No description provided for @musicPlayNext.
  ///
  /// In gu, this message translates to:
  /// **'આ પછી વગાડો'**
  String get musicPlayNext;

  /// No description provided for @musicAddQueue.
  ///
  /// In gu, this message translates to:
  /// **'કતારમાં ઉમેરો'**
  String get musicAddQueue;

  /// No description provided for @musicQueued.
  ///
  /// In gu, this message translates to:
  /// **'કતારમાં ઉમેર્યું'**
  String get musicQueued;

  /// No description provided for @musicAddPlaylist.
  ///
  /// In gu, this message translates to:
  /// **'યાદીમાં ઉમેરો'**
  String get musicAddPlaylist;

  /// No description provided for @musicRemovePlaylist.
  ///
  /// In gu, this message translates to:
  /// **'આ યાદીમાંથી કાઢો'**
  String get musicRemovePlaylist;

  /// No description provided for @musicLike.
  ///
  /// In gu, this message translates to:
  /// **'ગમે છે'**
  String get musicLike;

  /// No description provided for @musicUnlike.
  ///
  /// In gu, this message translates to:
  /// **'ગમતામાંથી કાઢો'**
  String get musicUnlike;

  /// No description provided for @musicDownload.
  ///
  /// In gu, this message translates to:
  /// **'ઇન્ટરનેટ વગર સાંભળવા ડાઉનલોડ કરો'**
  String get musicDownload;

  /// No description provided for @musicDownloading.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ થાય છે…'**
  String get musicDownloading;

  /// No description provided for @musicDownloaded.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ થઈ ગયું'**
  String get musicDownloaded;

  /// No description provided for @musicDownloadFailed.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ ન થયું. ઇન્ટરનેટ તપાસો.'**
  String get musicDownloadFailed;

  /// No description provided for @musicDownloadRemove.
  ///
  /// In gu, this message translates to:
  /// **'ડાઉનલોડ દૂર કરો'**
  String get musicDownloadRemove;

  /// No description provided for @musicGoSinger.
  ///
  /// In gu, this message translates to:
  /// **'{name} જુઓ'**
  String musicGoSinger(String name);

  /// No description provided for @musicShare.
  ///
  /// In gu, this message translates to:
  /// **'શેર કરો'**
  String get musicShare;

  /// No description provided for @musicShareSinger.
  ///
  /// In gu, this message translates to:
  /// **'ગાયક: {name}'**
  String musicShareSinger(String name);

  /// No description provided for @musicFailed.
  ///
  /// In gu, this message translates to:
  /// **'આ ગીત વાગ્યું નહીં. ઇન્ટરનેટ તપાસીને ફરી પ્રયત્ન કરો.'**
  String get musicFailed;

  /// No description provided for @musicRetry.
  ///
  /// In gu, this message translates to:
  /// **'ફરી પ્રયત્ન કરો'**
  String get musicRetry;

  /// No description provided for @musicNewPlaylist.
  ///
  /// In gu, this message translates to:
  /// **'નવી યાદી બનાવો'**
  String get musicNewPlaylist;

  /// No description provided for @musicPlaylistName.
  ///
  /// In gu, this message translates to:
  /// **'યાદીનું નામ'**
  String get musicPlaylistName;

  /// No description provided for @musicPlaylistNameHint.
  ///
  /// In gu, this message translates to:
  /// **'દા.ત. ઘરના પ્રસંગનાં ગીતો'**
  String get musicPlaylistNameHint;

  /// No description provided for @musicCreate.
  ///
  /// In gu, this message translates to:
  /// **'બનાવો'**
  String get musicCreate;

  /// No description provided for @musicSave.
  ///
  /// In gu, this message translates to:
  /// **'સાચવો'**
  String get musicSave;

  /// No description provided for @musicCancel.
  ///
  /// In gu, this message translates to:
  /// **'રદ કરો'**
  String get musicCancel;

  /// No description provided for @musicRename.
  ///
  /// In gu, this message translates to:
  /// **'નામ બદલો'**
  String get musicRename;

  /// No description provided for @musicDelete.
  ///
  /// In gu, this message translates to:
  /// **'યાદી કાઢી નાખો'**
  String get musicDelete;

  /// No description provided for @musicDeleteAsk.
  ///
  /// In gu, this message translates to:
  /// **'\"{title}\" યાદી કાઢી નાખવી છે? ગીતો એપમાં રહેશે.'**
  String musicDeleteAsk(String title);

  /// No description provided for @musicDeleteYes.
  ///
  /// In gu, this message translates to:
  /// **'કાઢી નાખો'**
  String get musicDeleteYes;

  /// No description provided for @musicAddedTo.
  ///
  /// In gu, this message translates to:
  /// **'\"{title}\"માં ઉમેર્યું'**
  String musicAddedTo(String title);

  /// No description provided for @musicAlreadyIn.
  ///
  /// In gu, this message translates to:
  /// **'આ ગીત \"{title}\"માં છે જ'**
  String musicAlreadyIn(String title);

  /// No description provided for @musicPlaylistFull.
  ///
  /// In gu, this message translates to:
  /// **'આ યાદી ભરાઈ ગઈ છે'**
  String get musicPlaylistFull;

  /// No description provided for @musicPlaylistLimit.
  ///
  /// In gu, this message translates to:
  /// **'તમે 50 યાદી બનાવી શકો છો'**
  String get musicPlaylistLimit;

  /// No description provided for @musicMyPlaylists.
  ///
  /// In gu, this message translates to:
  /// **'મારી યાદીઓ'**
  String get musicMyPlaylists;

  /// No description provided for @musicNoPlaylists.
  ///
  /// In gu, this message translates to:
  /// **'હજી કોઈ યાદી નથી. મનગમતાં ગીતો ભેગાં કરીને પહેલી યાદી બનાવો.'**
  String get musicNoPlaylists;

  /// No description provided for @musicLikedEmpty.
  ///
  /// In gu, this message translates to:
  /// **'ગીત પાસેના હૃદય પર ટૅપ કરો, તે અહીં સચવાશે.'**
  String get musicLikedEmpty;

  /// No description provided for @musicRecentEmpty.
  ///
  /// In gu, this message translates to:
  /// **'તમે સાંભળેલાં ગીતો અહીં દેખાશે.'**
  String get musicRecentEmpty;

  /// No description provided for @musicDownloadsEmpty.
  ///
  /// In gu, this message translates to:
  /// **'જે ગીત ડાઉનલોડ થઈ શકે તેના મેનૂમાં ડાઉનલોડનો વિકલ્પ હોય છે.'**
  String get musicDownloadsEmpty;

  /// No description provided for @musicPlaylistEmpty.
  ///
  /// In gu, this message translates to:
  /// **'આ યાદી ખાલી છે. ગીતના મેનૂમાંથી \"યાદીમાં ઉમેરો\" પસંદ કરો.'**
  String get musicPlaylistEmpty;

  /// No description provided for @musicFollow.
  ///
  /// In gu, this message translates to:
  /// **'ફૉલો કરો'**
  String get musicFollow;

  /// No description provided for @musicFollowing.
  ///
  /// In gu, this message translates to:
  /// **'ફૉલો કરો છો'**
  String get musicFollowing;

  /// No description provided for @musicFollowedSingers.
  ///
  /// In gu, this message translates to:
  /// **'ફૉલો કરેલા ગાયકો'**
  String get musicFollowedSingers;

  /// No description provided for @musicGroup.
  ///
  /// In gu, this message translates to:
  /// **'મંડળી / જૂથ'**
  String get musicGroup;

  /// No description provided for @musicAboutSinger.
  ///
  /// In gu, this message translates to:
  /// **'પરિચય'**
  String get musicAboutSinger;

  /// No description provided for @musicNotFound.
  ///
  /// In gu, this message translates to:
  /// **'આ પાનું હવે ઉપલબ્ધ નથી.'**
  String get musicNotFound;

  /// No description provided for @musicFilter.
  ///
  /// In gu, this message translates to:
  /// **'ફિલ્ટર'**
  String get musicFilter;

  /// No description provided for @musicFilterCount.
  ///
  /// In gu, this message translates to:
  /// **'ફિલ્ટર ({n})'**
  String musicFilterCount(int n);

  /// No description provided for @musicFilterClear.
  ///
  /// In gu, this message translates to:
  /// **'બધું સાફ કરો'**
  String get musicFilterClear;

  /// No description provided for @musicFilterShow.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{કોઈ ગીત નથી} =1{1 ગીત બતાવો} other{{n} ગીતો બતાવો}}'**
  String musicFilterShow(int n);

  /// No description provided for @musicFilterFindSinger.
  ///
  /// In gu, this message translates to:
  /// **'ગાયકનું નામ લખો'**
  String get musicFilterFindSinger;

  /// No description provided for @musicFieldDecade.
  ///
  /// In gu, this message translates to:
  /// **'દાયકો'**
  String get musicFieldDecade;

  /// No description provided for @musicSort.
  ///
  /// In gu, this message translates to:
  /// **'ક્રમ'**
  String get musicSort;

  /// No description provided for @musicSortTitle.
  ///
  /// In gu, this message translates to:
  /// **'નામ પ્રમાણે'**
  String get musicSortTitle;

  /// No description provided for @musicSortNewest.
  ///
  /// In gu, this message translates to:
  /// **'નવાં પહેલાં'**
  String get musicSortNewest;

  /// No description provided for @musicSortOldest.
  ///
  /// In gu, this message translates to:
  /// **'જૂનાં પહેલાં'**
  String get musicSortOldest;

  /// No description provided for @musicSortAdded.
  ///
  /// In gu, this message translates to:
  /// **'છેલ્લે ઉમેરેલાં'**
  String get musicSortAdded;

  /// No description provided for @musicNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ ગીત મળ્યું નહીં.'**
  String get musicNoMatch;

  /// No description provided for @musicClearSearch.
  ///
  /// In gu, this message translates to:
  /// **'શોધ સાફ કરો'**
  String get musicClearSearch;

  /// No description provided for @danceHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'તાલે તાલે ગુજરાત'**
  String get danceHeroTitle;

  /// No description provided for @danceHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'ગરબાનું વર્તુળ, રાસના દાંડિયા, ગામેગામનાં લોકનૃત્યો: જાણો, તાલ પકડો અને જોડાઓ.'**
  String get danceHeroBody;

  /// No description provided for @danceStat.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} નૃત્યો} =1{1 નૃત્ય} other{{n} નૃત્યો}}'**
  String danceStat(int n);

  /// No description provided for @danceStatLearned.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} આવડે છે} =1{1 આવડે છે} other{{n} આવડે છે}}'**
  String danceStatLearned(int n);

  /// No description provided for @dancePractise.
  ///
  /// In gu, this message translates to:
  /// **'તાલ પકડો'**
  String get dancePractise;

  /// No description provided for @dancePractiseThis.
  ///
  /// In gu, this message translates to:
  /// **'આ તાલનો અભ્યાસ કરો'**
  String get dancePractiseThis;

  /// No description provided for @danceLampsTitle.
  ///
  /// In gu, this message translates to:
  /// **'નવ રાતના નવ દીવા'**
  String get danceLampsTitle;

  /// No description provided for @danceLampsBody.
  ///
  /// In gu, this message translates to:
  /// **'દરરોજ એક મિનિટ અભ્યાસ કરો અને એક દીવો પ્રગટાવો.'**
  String get danceLampsBody;

  /// No description provided for @danceLampsCount.
  ///
  /// In gu, this message translates to:
  /// **'9માંથી {n} દીવા પ્રગટ્યા'**
  String danceLampsCount(int n);

  /// No description provided for @danceLampsDone.
  ///
  /// In gu, this message translates to:
  /// **'વાહ! નવે નવ દીવા ઝળહળે છે.'**
  String get danceLampsDone;

  /// No description provided for @danceLampLit.
  ///
  /// In gu, this message translates to:
  /// **'આજનો દીવો પ્રગટ્યો!'**
  String get danceLampLit;

  /// No description provided for @danceFeatured.
  ///
  /// In gu, this message translates to:
  /// **'ચોકમાં આજે'**
  String get danceFeatured;

  /// No description provided for @danceAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં નૃત્યો'**
  String get danceAll;

  /// No description provided for @danceAllChip.
  ///
  /// In gu, this message translates to:
  /// **'બધાં'**
  String get danceAllChip;

  /// No description provided for @danceFilterRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get danceFilterRegion;

  /// No description provided for @danceFilterWho.
  ///
  /// In gu, this message translates to:
  /// **'કોણ રમે'**
  String get danceFilterWho;

  /// No description provided for @danceNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ નૃત્ય નથી.'**
  String get danceNoMatch;

  /// No description provided for @danceClearFilters.
  ///
  /// In gu, this message translates to:
  /// **'પસંદગી હટાવો'**
  String get danceClearFilters;

  /// No description provided for @danceProgress.
  ///
  /// In gu, this message translates to:
  /// **'તમે {total}માંથી {seen} નૃત્યો શોધ્યાં'**
  String danceProgress(int total, int seen);

  /// No description provided for @danceProgressAll.
  ///
  /// In gu, this message translates to:
  /// **'વાહ! તમે બધાં નૃત્યો શોધી લીધાં'**
  String get danceProgressAll;

  /// No description provided for @danceProgressNone.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્ય ખોલો અને તમારા પાસપોર્ટમાં સિક્કો મેળવો'**
  String get danceProgressNone;

  /// No description provided for @danceSongsTitle.
  ///
  /// In gu, this message translates to:
  /// **'રમવા માટેનાં ગીતો'**
  String get danceSongsTitle;

  /// No description provided for @danceEventsTitle.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં જોવા કે રમવા મળશે'**
  String get danceEventsTitle;

  /// No description provided for @danceEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્યોની માહિતી ઉમેરાઈ રહી છે'**
  String get danceEmptyTitle;

  /// No description provided for @danceEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'અમારી ટીમ દરેક નૃત્ય વિશ્વસનીય સ્ત્રોત સાથે તપાસીને ઉમેરે છે. ત્યાં સુધી તાલનો અભ્યાસ કરો.'**
  String get danceEmptyBody;

  /// No description provided for @danceSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામનું નૃત્ય ખૂટે છે?'**
  String get danceSuggestTitle;

  /// No description provided for @danceSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'કોણ રમે છે, ક્યારે રમે છે, કયા વાદ્ય વાગે છે: અમને જણાવો. અમારી ટીમ તપાસીને ઉમેરશે.'**
  String get danceSuggestBody;

  /// No description provided for @danceSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્ય સૂચવો'**
  String get danceSuggestButton;

  /// No description provided for @danceTypeGarba.
  ///
  /// In gu, this message translates to:
  /// **'ગરબા'**
  String get danceTypeGarba;

  /// No description provided for @danceTypeRaas.
  ///
  /// In gu, this message translates to:
  /// **'રાસ'**
  String get danceTypeRaas;

  /// No description provided for @danceTypeAdivasi.
  ///
  /// In gu, this message translates to:
  /// **'આદિવાસી નૃત્ય'**
  String get danceTypeAdivasi;

  /// No description provided for @danceTypeWork.
  ///
  /// In gu, this message translates to:
  /// **'શ્રમનું નૃત્ય'**
  String get danceTypeWork;

  /// No description provided for @danceTypeDevotional.
  ///
  /// In gu, this message translates to:
  /// **'ભક્તિ નૃત્ય'**
  String get danceTypeDevotional;

  /// No description provided for @danceTypeTheatre.
  ///
  /// In gu, this message translates to:
  /// **'લોકનાટ્ય'**
  String get danceTypeTheatre;

  /// No description provided for @danceTypeOther.
  ///
  /// In gu, this message translates to:
  /// **'અન્ય'**
  String get danceTypeOther;

  /// No description provided for @danceFormCircle.
  ///
  /// In gu, this message translates to:
  /// **'ગોળાકારે'**
  String get danceFormCircle;

  /// No description provided for @danceFormRows.
  ///
  /// In gu, this message translates to:
  /// **'સામસામી હરોળમાં'**
  String get danceFormRows;

  /// No description provided for @danceFormPairs.
  ///
  /// In gu, this message translates to:
  /// **'જોડીમાં'**
  String get danceFormPairs;

  /// No description provided for @danceFormSeated.
  ///
  /// In gu, this message translates to:
  /// **'બેસીને'**
  String get danceFormSeated;

  /// No description provided for @danceFormFree.
  ///
  /// In gu, this message translates to:
  /// **'છૂટથી'**
  String get danceFormFree;

  /// No description provided for @danceByWomen.
  ///
  /// In gu, this message translates to:
  /// **'સ્ત્રીઓ'**
  String get danceByWomen;

  /// No description provided for @danceByMen.
  ///
  /// In gu, this message translates to:
  /// **'પુરુષો'**
  String get danceByMen;

  /// No description provided for @danceByEveryone.
  ///
  /// In gu, this message translates to:
  /// **'સ્ત્રી-પુરુષ સૌ'**
  String get danceByEveryone;

  /// No description provided for @danceHandsClaps.
  ///
  /// In gu, this message translates to:
  /// **'તાળી'**
  String get danceHandsClaps;

  /// No description provided for @danceHandsSticks.
  ///
  /// In gu, this message translates to:
  /// **'દાંડિયા'**
  String get danceHandsSticks;

  /// No description provided for @danceHandsCymbals.
  ///
  /// In gu, this message translates to:
  /// **'મંજીરા'**
  String get danceHandsCymbals;

  /// No description provided for @danceHandsPoles.
  ///
  /// In gu, this message translates to:
  /// **'ટિપ્પણી'**
  String get danceHandsPoles;

  /// No description provided for @danceHandsSwords.
  ///
  /// In gu, this message translates to:
  /// **'તલવાર'**
  String get danceHandsSwords;

  /// No description provided for @danceHandsEmpty.
  ///
  /// In gu, this message translates to:
  /// **'ખાલી હાથ'**
  String get danceHandsEmpty;

  /// No description provided for @dancePaceSlow.
  ///
  /// In gu, this message translates to:
  /// **'ધીમી'**
  String get dancePaceSlow;

  /// No description provided for @dancePaceMedium.
  ///
  /// In gu, this message translates to:
  /// **'મધ્યમ'**
  String get dancePaceMedium;

  /// No description provided for @dancePaceFast.
  ///
  /// In gu, this message translates to:
  /// **'ઝડપી'**
  String get dancePaceFast;

  /// No description provided for @dancePaceRising.
  ///
  /// In gu, this message translates to:
  /// **'ધીમેથી ઝડપી'**
  String get dancePaceRising;

  /// No description provided for @danceFactsTitle.
  ///
  /// In gu, this message translates to:
  /// **'એક નજરે'**
  String get danceFactsTitle;

  /// No description provided for @danceFactWho.
  ///
  /// In gu, this message translates to:
  /// **'કોણ રમે'**
  String get danceFactWho;

  /// No description provided for @danceFactForm.
  ///
  /// In gu, this message translates to:
  /// **'ગોઠવણ'**
  String get danceFactForm;

  /// No description provided for @danceFactHands.
  ///
  /// In gu, this message translates to:
  /// **'હાથમાં'**
  String get danceFactHands;

  /// No description provided for @danceFactPace.
  ///
  /// In gu, this message translates to:
  /// **'ગતિ'**
  String get danceFactPace;

  /// No description provided for @danceFactCommunity.
  ///
  /// In gu, this message translates to:
  /// **'સમુદાય'**
  String get danceFactCommunity;

  /// No description provided for @danceFactWhen.
  ///
  /// In gu, this message translates to:
  /// **'ક્યારે'**
  String get danceFactWhen;

  /// No description provided for @danceFactRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get danceFactRegion;

  /// No description provided for @danceTaalTitle.
  ///
  /// In gu, this message translates to:
  /// **'તાલ'**
  String get danceTaalTitle;

  /// No description provided for @danceTaalBeats.
  ///
  /// In gu, this message translates to:
  /// **'એક આવર્તનમાં {n} માત્રા'**
  String danceTaalBeats(int n);

  /// No description provided for @danceStepsTitle.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે રમાય'**
  String get danceStepsTitle;

  /// No description provided for @danceStepsNote.
  ///
  /// In gu, this message translates to:
  /// **'સ્ટેપ ગામ અને શીખવનાર પ્રમાણે બદલાય છે.'**
  String get danceStepsNote;

  /// No description provided for @danceWearTitle.
  ///
  /// In gu, this message translates to:
  /// **'પહેરવેશ'**
  String get danceWearTitle;

  /// No description provided for @danceInstrumentsTitle.
  ///
  /// In gu, this message translates to:
  /// **'વાદ્યો'**
  String get danceInstrumentsTitle;

  /// No description provided for @danceSectionHow.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્યની રીત'**
  String get danceSectionHow;

  /// No description provided for @danceSectionPeople.
  ///
  /// In gu, this message translates to:
  /// **'કલાકારો અને મંડળીઓ'**
  String get danceSectionPeople;

  /// No description provided for @danceWatch.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્ય જુઓ અને શીખો'**
  String get danceWatch;

  /// No description provided for @danceKnow.
  ///
  /// In gu, this message translates to:
  /// **'મને આ આવડે છે'**
  String get danceKnow;

  /// No description provided for @danceKnowMark.
  ///
  /// In gu, this message translates to:
  /// **'આવડી ગયું? નોંધો'**
  String get danceKnowMark;

  /// No description provided for @danceKnowUndo.
  ///
  /// In gu, this message translates to:
  /// **'નોંધ હટાવવા ટેપ કરો'**
  String get danceKnowUndo;

  /// No description provided for @videoMirror.
  ///
  /// In gu, this message translates to:
  /// **'અરીસાની જેમ'**
  String get videoMirror;

  /// No description provided for @videoMirrorHint.
  ///
  /// In gu, this message translates to:
  /// **'ડાબું-જમણું ઉલટાવો, જેથી સામે જોઈને શીખી શકાય'**
  String get videoMirrorHint;

  /// No description provided for @videoSpeed.
  ///
  /// In gu, this message translates to:
  /// **'ઝડપ'**
  String get videoSpeed;

  /// No description provided for @practiceTitle.
  ///
  /// In gu, this message translates to:
  /// **'તાલનો અભ્યાસ'**
  String get practiceTitle;

  /// No description provided for @practiceIntro.
  ///
  /// In gu, this message translates to:
  /// **'દીવા સાથે પગલાં લો. હાથના નિશાન પર તાળી પાડો.'**
  String get practiceIntro;

  /// No description provided for @practiceStart.
  ///
  /// In gu, this message translates to:
  /// **'શરૂ કરો'**
  String get practiceStart;

  /// No description provided for @practiceStop.
  ///
  /// In gu, this message translates to:
  /// **'રોકો'**
  String get practiceStop;

  /// No description provided for @practiceTwoClaps.
  ///
  /// In gu, this message translates to:
  /// **'બે તાળી'**
  String get practiceTwoClaps;

  /// No description provided for @practiceThreeClaps.
  ///
  /// In gu, this message translates to:
  /// **'ત્રણ તાળી'**
  String get practiceThreeClaps;

  /// No description provided for @practicePattern.
  ///
  /// In gu, this message translates to:
  /// **'તાળીની ગોઠવણ'**
  String get practicePattern;

  /// No description provided for @practiceMoveClaps.
  ///
  /// In gu, this message translates to:
  /// **'દીવા પર ટેપ કરો: તાળી ઉમેરો કે હટાવો. દરેક ગામ અને ગુરુની રીત જુદી હોય છે, એટલે તમારી રીત પ્રમાણે ગોઠવો.'**
  String get practiceMoveClaps;

  /// No description provided for @practiceBeatClap.
  ///
  /// In gu, this message translates to:
  /// **'માત્રા {n}, તાળી'**
  String practiceBeatClap(int n);

  /// No description provided for @practiceBeatPlain.
  ///
  /// In gu, this message translates to:
  /// **'માત્રા {n}'**
  String practiceBeatPlain(int n);

  /// No description provided for @practiceBeats.
  ///
  /// In gu, this message translates to:
  /// **'માત્રા: {n}'**
  String practiceBeats(int n);

  /// No description provided for @practiceBeatsMore.
  ///
  /// In gu, this message translates to:
  /// **'એક માત્રા વધારો'**
  String get practiceBeatsMore;

  /// No description provided for @practiceBeatsLess.
  ///
  /// In gu, this message translates to:
  /// **'એક માત્રા ઘટાડો'**
  String get practiceBeatsLess;

  /// No description provided for @practiceTempo.
  ///
  /// In gu, this message translates to:
  /// **'મિનિટે {n} માત્રા'**
  String practiceTempo(int n);

  /// No description provided for @practiceRising.
  ///
  /// In gu, this message translates to:
  /// **'ધીમે ધીમે ઝડપ વધારો'**
  String get practiceRising;

  /// No description provided for @practiceRisingBody.
  ///
  /// In gu, this message translates to:
  /// **'ગરબાની જેમ: ધીમી શરૂઆત, પછી રમઝટ.'**
  String get practiceRisingBody;

  /// No description provided for @practiceSound.
  ///
  /// In gu, this message translates to:
  /// **'અવાજ'**
  String get practiceSound;

  /// No description provided for @practiceSoundOn.
  ///
  /// In gu, this message translates to:
  /// **'અવાજ ચાલુ કરો'**
  String get practiceSoundOn;

  /// No description provided for @practiceSoundOff.
  ///
  /// In gu, this message translates to:
  /// **'અવાજ બંધ કરો'**
  String get practiceSoundOff;

  /// No description provided for @practiceBuzz.
  ///
  /// In gu, this message translates to:
  /// **'તાળી પર ફોન ધ્રૂજે'**
  String get practiceBuzz;

  /// No description provided for @videoCredit.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ: {by} · YouTube'**
  String videoCredit(String by);

  /// No description provided for @videoOpenYouTube.
  ///
  /// In gu, this message translates to:
  /// **'YouTube પર ખોલો'**
  String get videoOpenYouTube;

  /// No description provided for @videoBlocked.
  ///
  /// In gu, this message translates to:
  /// **'આ વિડિઓ અહીં ચાલી શકતો નથી. તેને YouTube પર જોઈ શકાશે.'**
  String get videoBlocked;

  /// No description provided for @videoMore.
  ///
  /// In gu, this message translates to:
  /// **'બીજા વિડિઓ'**
  String get videoMore;

  /// No description provided for @danceWatchTitle.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્ય જુઓ'**
  String get danceWatchTitle;

  /// No description provided for @danceHasVideo.
  ///
  /// In gu, this message translates to:
  /// **'વિડિઓ સાથે'**
  String get danceHasVideo;

  /// No description provided for @danceGroupAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં {n} જુઓ'**
  String danceGroupAll(int n);

  /// No description provided for @danceGroupLess.
  ///
  /// In gu, this message translates to:
  /// **'ઓછાં બતાવો'**
  String get danceGroupLess;

  /// No description provided for @danceMoreLike.
  ///
  /// In gu, this message translates to:
  /// **'આવાં બીજાં નૃત્યો'**
  String get danceMoreLike;

  /// No description provided for @danceHandsPots.
  ///
  /// In gu, this message translates to:
  /// **'ઘડો'**
  String get danceHandsPots;

  /// No description provided for @danceHandsScarves.
  ///
  /// In gu, this message translates to:
  /// **'રૂમાલ'**
  String get danceHandsScarves;

  /// No description provided for @danceHandsProps.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્યનાં સાધનો'**
  String get danceHandsProps;

  /// No description provided for @privacyYouTube.
  ///
  /// In gu, this message translates to:
  /// **'નૃત્ય અને રસોઈ જેવા કેટલાક વિડિઓ YouTube પરથી આવે છે. તેનું ચિત્ર દેખાય ત્યારે તમારું IP સરનામું YouTube સુધી પહોંચે છે, અને વિડિઓ ચલાવો ત્યારે YouTubeની શરતો (youtube.com/t/terms) અને Googleની ગોપનીયતા નીતિ (policies.google.com/privacy) લાગુ પડે છે.'**
  String get privacyYouTube;

  /// No description provided for @foodHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'આવો, જમવા બેસો'**
  String get foodHeroTitle;

  /// No description provided for @foodHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'કાઠિયાવાડના રોટલાથી સુરતના જમણ સુધી, ગામેગામનો સ્વાદ એક ભાણામાં.'**
  String get foodHeroBody;

  /// No description provided for @foodThaliButton.
  ///
  /// In gu, this message translates to:
  /// **'તમારી થાળી બનાવો'**
  String get foodThaliButton;

  /// No description provided for @foodSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'વાનગી, શહેર કે ઘરમાં પડેલી ચીજ શોધો'**
  String get foodSearchHint;

  /// No description provided for @foodSearchClear.
  ///
  /// In gu, this message translates to:
  /// **'શોધ હટાવો'**
  String get foodSearchClear;

  /// No description provided for @foodFeatured.
  ///
  /// In gu, this message translates to:
  /// **'આજનું ભાણું'**
  String get foodFeatured;

  /// No description provided for @foodSeasonWinter.
  ///
  /// In gu, this message translates to:
  /// **'શિયાળાનો સ્વાદ'**
  String get foodSeasonWinter;

  /// No description provided for @foodSeasonSummer.
  ///
  /// In gu, this message translates to:
  /// **'ઉનાળાનો સ્વાદ'**
  String get foodSeasonSummer;

  /// No description provided for @foodSeasonMonsoon.
  ///
  /// In gu, this message translates to:
  /// **'ચોમાસાનો સ્વાદ'**
  String get foodSeasonMonsoon;

  /// No description provided for @foodSeasonBody.
  ///
  /// In gu, this message translates to:
  /// **'અત્યારે જ મળે, અત્યારે જ જામે.'**
  String get foodSeasonBody;

  /// No description provided for @foodRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'કયા પ્રદેશમાં શું ખવાય'**
  String get foodRegionsTitle;

  /// No description provided for @foodAll.
  ///
  /// In gu, this message translates to:
  /// **'બધી વાનગીઓ'**
  String get foodAll;

  /// No description provided for @foodFilterTaste.
  ///
  /// In gu, this message translates to:
  /// **'સ્વાદ'**
  String get foodFilterTaste;

  /// No description provided for @foodFilterSeason.
  ///
  /// In gu, this message translates to:
  /// **'ઋતુ'**
  String get foodFilterSeason;

  /// No description provided for @foodFilterCook.
  ///
  /// In gu, this message translates to:
  /// **'રીત સાથે'**
  String get foodFilterCook;

  /// No description provided for @foodFilterVeg.
  ///
  /// In gu, this message translates to:
  /// **'શાકાહારી'**
  String get foodFilterVeg;

  /// No description provided for @foodNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ વાનગી નથી.'**
  String get foodNoMatch;

  /// No description provided for @foodDiscovered.
  ///
  /// In gu, this message translates to:
  /// **'પાસપોર્ટમાં નોંધાયેલી'**
  String get foodDiscovered;

  /// No description provided for @foodEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'રસોડું તૈયાર થઈ રહ્યું છે'**
  String get foodEmptyTitle;

  /// No description provided for @foodEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'અમારી ટીમ દરેક વાનગી વિશ્વસનીય સ્ત્રોત સાથે તપાસીને ઉમેરે છે.'**
  String get foodEmptyBody;

  /// No description provided for @foodEventsTitle.
  ///
  /// In gu, this message translates to:
  /// **'તહેવાર અને તેનો સ્વાદ'**
  String get foodEventsTitle;

  /// No description provided for @foodSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામની વાનગી ખૂટે છે?'**
  String get foodSuggestTitle;

  /// No description provided for @foodSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાંની છે, ક્યારે બને છે, દાદી કેવી રીતે બનાવતાં: અમને જણાવો. અમારી ટીમ તપાસીને ઉમેરશે.'**
  String get foodSuggestBody;

  /// No description provided for @foodSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'વાનગી સૂચવો'**
  String get foodSuggestButton;

  /// No description provided for @foodTypeFarsan.
  ///
  /// In gu, this message translates to:
  /// **'ફરસાણ અને નાસ્તા'**
  String get foodTypeFarsan;

  /// No description provided for @foodTypeBread.
  ///
  /// In gu, this message translates to:
  /// **'રોટલા, થેપલાં, ભાખરી'**
  String get foodTypeBread;

  /// No description provided for @foodTypeShaak.
  ///
  /// In gu, this message translates to:
  /// **'શાક'**
  String get foodTypeShaak;

  /// No description provided for @foodTypeDalRice.
  ///
  /// In gu, this message translates to:
  /// **'દાળ, કઢી, ખીચડી'**
  String get foodTypeDalRice;

  /// No description provided for @foodTypeMithai.
  ///
  /// In gu, this message translates to:
  /// **'મીઠાઈ'**
  String get foodTypeMithai;

  /// No description provided for @foodTypeSide.
  ///
  /// In gu, this message translates to:
  /// **'અથાણાં, ચટણી, પીણાં'**
  String get foodTypeSide;

  /// No description provided for @foodTasteSweet.
  ///
  /// In gu, this message translates to:
  /// **'ગળ્યું'**
  String get foodTasteSweet;

  /// No description provided for @foodTasteHot.
  ///
  /// In gu, this message translates to:
  /// **'તીખું'**
  String get foodTasteHot;

  /// No description provided for @foodTasteSour.
  ///
  /// In gu, this message translates to:
  /// **'ખાટું'**
  String get foodTasteSour;

  /// No description provided for @foodTasteSalty.
  ///
  /// In gu, this message translates to:
  /// **'ખારું'**
  String get foodTasteSalty;

  /// No description provided for @foodMethodSteamed.
  ///
  /// In gu, this message translates to:
  /// **'બાફીને'**
  String get foodMethodSteamed;

  /// No description provided for @foodMethodFried.
  ///
  /// In gu, this message translates to:
  /// **'તળીને'**
  String get foodMethodFried;

  /// No description provided for @foodMethodRoasted.
  ///
  /// In gu, this message translates to:
  /// **'શેકીને'**
  String get foodMethodRoasted;

  /// No description provided for @foodMethodBaked.
  ///
  /// In gu, this message translates to:
  /// **'ધીમા તાપે શેકીને'**
  String get foodMethodBaked;

  /// No description provided for @foodMethodSimmered.
  ///
  /// In gu, this message translates to:
  /// **'ચડવીને'**
  String get foodMethodSimmered;

  /// No description provided for @foodMethodClayPot.
  ///
  /// In gu, this message translates to:
  /// **'માટલામાં'**
  String get foodMethodClayPot;

  /// No description provided for @foodMethodSunned.
  ///
  /// In gu, this message translates to:
  /// **'તડકે મૂકીને'**
  String get foodMethodSunned;

  /// No description provided for @foodMethodRaw.
  ///
  /// In gu, this message translates to:
  /// **'રાંધ્યા વગર'**
  String get foodMethodRaw;

  /// No description provided for @foodWinter.
  ///
  /// In gu, this message translates to:
  /// **'શિયાળો'**
  String get foodWinter;

  /// No description provided for @foodSummer.
  ///
  /// In gu, this message translates to:
  /// **'ઉનાળો'**
  String get foodSummer;

  /// No description provided for @foodMonsoon.
  ///
  /// In gu, this message translates to:
  /// **'ચોમાસું'**
  String get foodMonsoon;

  /// No description provided for @foodVeg.
  ///
  /// In gu, this message translates to:
  /// **'શાકાહારી'**
  String get foodVeg;

  /// No description provided for @foodNonVeg.
  ///
  /// In gu, this message translates to:
  /// **'માંસાહારી'**
  String get foodNonVeg;

  /// No description provided for @foodFactPart.
  ///
  /// In gu, this message translates to:
  /// **'ભાણામાં સ્થાન'**
  String get foodFactPart;

  /// No description provided for @foodFactTaste.
  ///
  /// In gu, this message translates to:
  /// **'સ્વાદ'**
  String get foodFactTaste;

  /// No description provided for @foodFactMethod.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે બને'**
  String get foodFactMethod;

  /// No description provided for @foodFactRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get foodFactRegion;

  /// No description provided for @foodFactSeason.
  ///
  /// In gu, this message translates to:
  /// **'ઋતુ'**
  String get foodFactSeason;

  /// No description provided for @foodFactDiet.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર'**
  String get foodFactDiet;

  /// No description provided for @foodFactOther.
  ///
  /// In gu, this message translates to:
  /// **'બીજાં નામ'**
  String get foodFactOther;

  /// No description provided for @foodFactWhen.
  ///
  /// In gu, this message translates to:
  /// **'ક્યારે ખવાય'**
  String get foodFactWhen;

  /// No description provided for @foodWatchTitle.
  ///
  /// In gu, this message translates to:
  /// **'બનતી જુઓ'**
  String get foodWatchTitle;

  /// No description provided for @foodIngredientsTitle.
  ///
  /// In gu, this message translates to:
  /// **'સામગ્રી'**
  String get foodIngredientsTitle;

  /// No description provided for @foodIngredientsNote.
  ///
  /// In gu, this message translates to:
  /// **'માપ દરેક ઘરનું જુદું હોય છે. તમારા ઘરમાં જે છે તેના પર ટેપ કરો.'**
  String get foodIngredientsNote;

  /// No description provided for @foodShopShare.
  ///
  /// In gu, this message translates to:
  /// **'જે ખૂટે છે તેની યાદી મોકલો'**
  String get foodShopShare;

  /// No description provided for @foodStepsTitle.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે બને'**
  String get foodStepsTitle;

  /// No description provided for @foodCookAlong.
  ///
  /// In gu, this message translates to:
  /// **'સાથે રાંધો'**
  String get foodCookAlong;

  /// No description provided for @foodServedTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાથે શું ખવાય'**
  String get foodServedTitle;

  /// No description provided for @foodMoreLike.
  ///
  /// In gu, this message translates to:
  /// **'આવી બીજી વાનગીઓ'**
  String get foodMoreLike;

  /// No description provided for @foodSectionCooks.
  ///
  /// In gu, this message translates to:
  /// **'બનાવનારા'**
  String get foodSectionCooks;

  /// No description provided for @foodTasted.
  ///
  /// In gu, this message translates to:
  /// **'ચાખ્યું છે'**
  String get foodTasted;

  /// No description provided for @foodTastedMark.
  ///
  /// In gu, this message translates to:
  /// **'ચાખ્યું? નોંધો'**
  String get foodTastedMark;

  /// No description provided for @foodWant.
  ///
  /// In gu, this message translates to:
  /// **'ચાખવું છે'**
  String get foodWant;

  /// No description provided for @foodWantOn.
  ///
  /// In gu, this message translates to:
  /// **'યાદીમાં છે'**
  String get foodWantOn;

  /// No description provided for @foodWantTitle.
  ///
  /// In gu, this message translates to:
  /// **'ચાખવાની યાદી'**
  String get foodWantTitle;

  /// No description provided for @foodDabboTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારો મસાલાનો ડબ્બો'**
  String get foodDabboTitle;

  /// No description provided for @foodDabboBody.
  ///
  /// In gu, this message translates to:
  /// **'વાનગી ચાખો અને નોંધો. દરેક સ્વાદ સાથે એક વાટકી ભરાતી જશે.'**
  String get foodDabboBody;

  /// No description provided for @foodDabboFull.
  ///
  /// In gu, this message translates to:
  /// **'વાહ! તમારો ડબ્બો છલોછલ ભરાઈ ગયો.'**
  String get foodDabboFull;

  /// No description provided for @foodDabboCooked.
  ///
  /// In gu, this message translates to:
  /// **'રાંધેલું'**
  String get foodDabboCooked;

  /// No description provided for @foodSlotBread.
  ///
  /// In gu, this message translates to:
  /// **'રોટલા'**
  String get foodSlotBread;

  /// No description provided for @foodSlotFarsan.
  ///
  /// In gu, this message translates to:
  /// **'ફરસાણ'**
  String get foodSlotFarsan;

  /// No description provided for @foodSlotShaak.
  ///
  /// In gu, this message translates to:
  /// **'શાક'**
  String get foodSlotShaak;

  /// No description provided for @foodSlotDalRice.
  ///
  /// In gu, this message translates to:
  /// **'દાળ, કઢી'**
  String get foodSlotDalRice;

  /// No description provided for @foodSlotMithai.
  ///
  /// In gu, this message translates to:
  /// **'મીઠાઈ'**
  String get foodSlotMithai;

  /// No description provided for @foodSlotSide.
  ///
  /// In gu, this message translates to:
  /// **'અથાણું'**
  String get foodSlotSide;

  /// No description provided for @foodThaliTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારી થાળી'**
  String get foodThaliTitle;

  /// No description provided for @foodThaliIntro.
  ///
  /// In gu, this message translates to:
  /// **'થાળીની ખાલી જગ્યા પર ટેપ કરો અને વાનગી મૂકો.'**
  String get foodThaliIntro;

  /// No description provided for @foodThaliSurprise.
  ///
  /// In gu, this message translates to:
  /// **'મારા માટે પીરસો'**
  String get foodThaliSurprise;

  /// No description provided for @foodThaliClear.
  ///
  /// In gu, this message translates to:
  /// **'થાળી ખાલી કરો'**
  String get foodThaliClear;

  /// No description provided for @foodThaliShare.
  ///
  /// In gu, this message translates to:
  /// **'થાળી શેર કરો'**
  String get foodThaliShare;

  /// No description provided for @foodThaliAnyRegion.
  ///
  /// In gu, this message translates to:
  /// **'આખું ગુજરાત'**
  String get foodThaliAnyRegion;

  /// No description provided for @foodThaliRemove.
  ///
  /// In gu, this message translates to:
  /// **'થાળીમાંથી કાઢો'**
  String get foodThaliRemove;

  /// No description provided for @foodThaliPick.
  ///
  /// In gu, this message translates to:
  /// **'શું પીરસીએ?'**
  String get foodThaliPick;

  /// No description provided for @foodThaliNone.
  ///
  /// In gu, this message translates to:
  /// **'અહીં મૂકવા માટે હજી કોઈ વાનગી નથી.'**
  String get foodThaliNone;

  /// No description provided for @foodThaliOpen.
  ///
  /// In gu, this message translates to:
  /// **'વાનગી વિશે વાંચો'**
  String get foodThaliOpen;

  /// No description provided for @foodTipKadhi.
  ///
  /// In gu, this message translates to:
  /// **'કઢી હોય ત્યારે દૂધની મીઠાઈ શોભે: દૂધપાક કે શ્રીખંડ.'**
  String get foodTipKadhi;

  /// No description provided for @foodTipDal.
  ///
  /// In gu, this message translates to:
  /// **'દાળવાળા જમણમાં ઘઉંની મીઠાઈ જામે: લાપસી કે લાડવા.'**
  String get foodTipDal;

  /// No description provided for @foodTipSeason.
  ///
  /// In gu, this message translates to:
  /// **'થાળીમાં બીજી ઋતુની વાનગી પણ છે. તાજી તો તેની મોસમમાં જ મળે.'**
  String get foodTipSeason;

  /// No description provided for @foodTipComplete.
  ///
  /// In gu, this message translates to:
  /// **'ભાણું તૈયાર! હવે હાથ ધોઈને જમવા બેસો.'**
  String get foodTipComplete;

  /// No description provided for @foodCookStart.
  ///
  /// In gu, this message translates to:
  /// **'રાંધવાનું શરૂ કરો'**
  String get foodCookStart;

  /// No description provided for @foodCookGather.
  ///
  /// In gu, this message translates to:
  /// **'પહેલાં બધું ભેગું કરો'**
  String get foodCookGather;

  /// No description provided for @foodCookNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get foodCookNext;

  /// No description provided for @foodCookBack.
  ///
  /// In gu, this message translates to:
  /// **'પાછળ'**
  String get foodCookBack;

  /// No description provided for @foodCookDone.
  ///
  /// In gu, this message translates to:
  /// **'તૈયાર છે!'**
  String get foodCookDone;

  /// No description provided for @foodCookDoneTitle.
  ///
  /// In gu, this message translates to:
  /// **'વાહ, સુગંધ આવી ગઈ!'**
  String get foodCookDoneTitle;

  /// No description provided for @foodCookDoneBody.
  ///
  /// In gu, this message translates to:
  /// **'અતિથિ દેવો ભવ. હવે પીરસો.'**
  String get foodCookDoneBody;

  /// No description provided for @foodCookMark.
  ///
  /// In gu, this message translates to:
  /// **'મેં આ રાંધ્યું'**
  String get foodCookMark;

  /// No description provided for @foodCookMarked.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ડબ્બામાં ઉમેરાયું'**
  String get foodCookMarked;

  /// No description provided for @foodCookNone.
  ///
  /// In gu, this message translates to:
  /// **'આ વાનગીની રીત હજી ઉમેરાઈ નથી.'**
  String get foodCookNone;

  /// No description provided for @foodTimer.
  ///
  /// In gu, this message translates to:
  /// **'ટાઈમર'**
  String get foodTimer;

  /// No description provided for @foodTimerStart.
  ///
  /// In gu, this message translates to:
  /// **'ટાઈમર શરૂ કરો'**
  String get foodTimerStart;

  /// No description provided for @foodTimerStop.
  ///
  /// In gu, this message translates to:
  /// **'ટાઈમર બંધ કરો'**
  String get foodTimerStop;

  /// No description provided for @foodTimerMore.
  ///
  /// In gu, this message translates to:
  /// **'એક મિનિટ વધારો'**
  String get foodTimerMore;

  /// No description provided for @foodTimerLess.
  ///
  /// In gu, this message translates to:
  /// **'એક મિનિટ ઘટાડો'**
  String get foodTimerLess;

  /// No description provided for @foodTimerUp.
  ///
  /// In gu, this message translates to:
  /// **'સમય થઈ ગયો! આંચ જુઓ.'**
  String get foodTimerUp;

  /// No description provided for @foodStat.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} વાનગીઓ} =1{1 વાનગી} other{{n} વાનગીઓ}}'**
  String foodStat(int n);

  /// No description provided for @foodStatTasted.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} ચાખી} =1{1 ચાખી} other{{n} ચાખી}}'**
  String foodStatTasted(int n);

  /// No description provided for @foodProgress.
  ///
  /// In gu, this message translates to:
  /// **'તમે {total}માંથી {n} વાનગીઓ ચાખી'**
  String foodProgress(int total, int n);

  /// No description provided for @foodCookStep.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી પગલું {n}'**
  String foodCookStep(int total, int n);

  /// No description provided for @foodTimerMinutes.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} મિનિટ} =1{1 મિનિટ} other{{n} મિનિટ}}'**
  String foodTimerMinutes(int n);

  /// No description provided for @foodThaliCount.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {n} જગ્યા ભરાઈ'**
  String foodThaliCount(int total, int n);

  /// No description provided for @foodThaliShareText.
  ///
  /// In gu, this message translates to:
  /// **'મારી ગુજરાતી થાળી:\n{dishes}'**
  String foodThaliShareText(String dishes);

  /// No description provided for @foodThaliPlace.
  ///
  /// In gu, this message translates to:
  /// **'{place}: ખાલી'**
  String foodThaliPlace(String place);

  /// No description provided for @foodMeasureNote.
  ///
  /// In gu, this message translates to:
  /// **'માપ રેસીપી પ્રમાણે છે. સ્વાદ પ્રમાણે મીઠું-મરચું ઓછુંવત્તું કરો. આંકડા પર ટૅપ કરી જે ઘરમાં છે તે ટિક કરો.'**
  String get foodMeasureNote;

  /// No description provided for @foodToTaste.
  ///
  /// In gu, this message translates to:
  /// **'સ્વાદ મુજબ'**
  String get foodToTaste;

  /// No description provided for @foodHowMany.
  ///
  /// In gu, this message translates to:
  /// **'કેટલા જણ માટે?'**
  String get foodHowMany;

  /// No description provided for @foodHowMuch.
  ///
  /// In gu, this message translates to:
  /// **'રેસીપી કેટલા ગણી?'**
  String get foodHowMuch;

  /// No description provided for @foodFewer.
  ///
  /// In gu, this message translates to:
  /// **'ઓછું'**
  String get foodFewer;

  /// No description provided for @foodMore.
  ///
  /// In gu, this message translates to:
  /// **'વધારે'**
  String get foodMore;

  /// No description provided for @foodTipsTitle.
  ///
  /// In gu, this message translates to:
  /// **'રસોડાની ટીપ્સ'**
  String get foodTipsTitle;

  /// No description provided for @foodRecipeFrom.
  ///
  /// In gu, this message translates to:
  /// **'માપ: {name}'**
  String foodRecipeFrom(String name);

  /// No description provided for @foodPrepTime.
  ///
  /// In gu, this message translates to:
  /// **'તૈયારી {n} મિનિટ'**
  String foodPrepTime(int n);

  /// No description provided for @foodCookTime.
  ///
  /// In gu, this message translates to:
  /// **'રાંધવું {n} મિનિટ'**
  String foodCookTime(int n);

  /// No description provided for @foodMakes.
  ///
  /// In gu, this message translates to:
  /// **'બને: {what}'**
  String foodMakes(String what);

  /// No description provided for @foodPeople.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{0 જણ} =1{1 જણ} other{{n} જણ}}'**
  String foodPeople(int n);

  /// No description provided for @foodTimes.
  ///
  /// In gu, this message translates to:
  /// **'{n}×'**
  String foodTimes(int n);

  /// No description provided for @foodUnitCup.
  ///
  /// In gu, this message translates to:
  /// **'કપ'**
  String get foodUnitCup;

  /// No description provided for @foodUnitTbsp.
  ///
  /// In gu, this message translates to:
  /// **'મોટી ચમચી'**
  String get foodUnitTbsp;

  /// No description provided for @foodUnitTsp.
  ///
  /// In gu, this message translates to:
  /// **'નાની ચમચી'**
  String get foodUnitTsp;

  /// No description provided for @foodUnitG.
  ///
  /// In gu, this message translates to:
  /// **'ગ્રામ'**
  String get foodUnitG;

  /// No description provided for @foodUnitKg.
  ///
  /// In gu, this message translates to:
  /// **'કિલો'**
  String get foodUnitKg;

  /// No description provided for @foodUnitMl.
  ///
  /// In gu, this message translates to:
  /// **'મિલી'**
  String get foodUnitMl;

  /// No description provided for @foodUnitL.
  ///
  /// In gu, this message translates to:
  /// **'લિટર'**
  String get foodUnitL;

  /// No description provided for @foodUnitPiece.
  ///
  /// In gu, this message translates to:
  /// **'નંગ'**
  String get foodUnitPiece;

  /// No description provided for @foodUnitPinch.
  ///
  /// In gu, this message translates to:
  /// **'ચપટી'**
  String get foodUnitPinch;

  /// No description provided for @foodUnitClove.
  ///
  /// In gu, this message translates to:
  /// **'કળી'**
  String get foodUnitClove;

  /// No description provided for @foodUnitInch.
  ///
  /// In gu, this message translates to:
  /// **'ઇંચ'**
  String get foodUnitInch;

  /// No description provided for @foodUnitHandful.
  ///
  /// In gu, this message translates to:
  /// **'મુઠ્ઠી'**
  String get foodUnitHandful;

  /// No description provided for @foodUnitSprig.
  ///
  /// In gu, this message translates to:
  /// **'ડાળખી'**
  String get foodUnitSprig;

  /// No description provided for @foodUnitLeaf.
  ///
  /// In gu, this message translates to:
  /// **'પાન'**
  String get foodUnitLeaf;

  /// No description provided for @foodRecipesTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઘરે બનાવો'**
  String get foodRecipesTitle;

  /// No description provided for @foodRecipesBody.
  ///
  /// In gu, this message translates to:
  /// **'પૂરા માપ, પગલાં અને વીડિયો સાથેની રેસીપી.'**
  String get foodRecipesBody;

  /// No description provided for @foodRecipesButton.
  ///
  /// In gu, this message translates to:
  /// **'રેસીપી'**
  String get foodRecipesButton;

  /// No description provided for @foodFullRecipe.
  ///
  /// In gu, this message translates to:
  /// **'પૂરી રેસીપી'**
  String get foodFullRecipe;

  /// No description provided for @stallsButton.
  ///
  /// In gu, this message translates to:
  /// **'પ્રખ્યાત દુકાનો'**
  String get stallsButton;

  /// No description provided for @stallKind.
  ///
  /// In gu, this message translates to:
  /// **'ખાણીપીણીની દુકાન'**
  String get stallKind;

  /// No description provided for @stallsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પ્રખ્યાત ખાણીપીણી'**
  String get stallsTitle;

  /// No description provided for @stallsBody.
  ///
  /// In gu, this message translates to:
  /// **'દાયકાઓથી ચાલતી લારીઓ અને દુકાનો, જ્યાં ગુજરાત પોતાનું મનપસંદ ખાવા આવે છે.'**
  String get stallsBody;

  /// No description provided for @stallsHomeTitle.
  ///
  /// In gu, this message translates to:
  /// **'જ્યાં સ્વાદ જન્મ્યો'**
  String get stallsHomeTitle;

  /// No description provided for @stallsEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'દુકાનો હજી ઉમેરાઈ રહી છે'**
  String get stallsEmptyTitle;

  /// No description provided for @stallsSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'દુકાન, શહેર કે વાનગી શોધો'**
  String get stallsSearchHint;

  /// No description provided for @stallsNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ દુકાન નથી.'**
  String get stallsNoMatch;

  /// No description provided for @stallDishFilter.
  ///
  /// In gu, this message translates to:
  /// **'વાનગી'**
  String get stallDishFilter;

  /// No description provided for @stallWhereTitle.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં ખાવું'**
  String get stallWhereTitle;

  /// No description provided for @stallAllShort.
  ///
  /// In gu, this message translates to:
  /// **'બધી દુકાનો'**
  String get stallAllShort;

  /// No description provided for @stallSince.
  ///
  /// In gu, this message translates to:
  /// **'{year} થી'**
  String stallSince(String year);

  /// No description provided for @stallSinceLabel.
  ///
  /// In gu, this message translates to:
  /// **'શરૂઆત'**
  String get stallSinceLabel;

  /// No description provided for @stallYears.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{} =1{1 વર્ષ} other{{n} વર્ષ}}'**
  String stallYears(int n);

  /// No description provided for @stallAddress.
  ///
  /// In gu, this message translates to:
  /// **'સરનામું'**
  String get stallAddress;

  /// No description provided for @stallFounder.
  ///
  /// In gu, this message translates to:
  /// **'શરૂ કરનાર'**
  String get stallFounder;

  /// No description provided for @stallRunBy.
  ///
  /// In gu, this message translates to:
  /// **'આજે ચલાવે છે'**
  String get stallRunBy;

  /// No description provided for @stallBranches.
  ///
  /// In gu, this message translates to:
  /// **'શાખાઓ'**
  String get stallBranches;

  /// No description provided for @stallFamous.
  ///
  /// In gu, this message translates to:
  /// **'અહીં શું ખાવું'**
  String get stallFamous;

  /// No description provided for @stallDirections.
  ///
  /// In gu, this message translates to:
  /// **'રસ્તો બતાવો'**
  String get stallDirections;

  /// No description provided for @stallNote.
  ///
  /// In gu, this message translates to:
  /// **'સમય અને વિગતો બદલાઈ શકે છે. જતાં પહેલાં ખાતરી કરી લેજો.'**
  String get stallNote;

  /// No description provided for @stallStory.
  ///
  /// In gu, this message translates to:
  /// **'દુકાનની વાત'**
  String get stallStory;

  /// No description provided for @stallDishes.
  ///
  /// In gu, this message translates to:
  /// **'અહીંની વાનગીઓ'**
  String get stallDishes;

  /// No description provided for @stallWatch.
  ///
  /// In gu, this message translates to:
  /// **'દુકાનનો વીડિયો'**
  String get stallWatch;

  /// No description provided for @stallPhotos.
  ///
  /// In gu, this message translates to:
  /// **'ફોટા'**
  String get stallPhotos;

  /// No description provided for @stallNearby.
  ///
  /// In gu, this message translates to:
  /// **'{city}માં બીજી દુકાનો'**
  String stallNearby(String city);

  /// No description provided for @stallSuggest.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ પ્રખ્યાત દુકાન બાકી છે? જણાવો'**
  String get stallSuggest;

  /// No description provided for @litEraPragNarsinh.
  ///
  /// In gu, this message translates to:
  /// **'પ્રાગ્-નરસિંહ યુગ'**
  String get litEraPragNarsinh;

  /// No description provided for @litEraBhakti.
  ///
  /// In gu, this message translates to:
  /// **'ભક્તિ યુગ'**
  String get litEraBhakti;

  /// No description provided for @litEraSudharak.
  ///
  /// In gu, this message translates to:
  /// **'સુધારક યુગ'**
  String get litEraSudharak;

  /// No description provided for @litEraPandit.
  ///
  /// In gu, this message translates to:
  /// **'પંડિત યુગ'**
  String get litEraPandit;

  /// No description provided for @litEraGandhi.
  ///
  /// In gu, this message translates to:
  /// **'ગાંધી યુગ'**
  String get litEraGandhi;

  /// No description provided for @litEraAnuGandhi.
  ///
  /// In gu, this message translates to:
  /// **'અનુગાંધી યુગ'**
  String get litEraAnuGandhi;

  /// No description provided for @litEraAdhunik.
  ///
  /// In gu, this message translates to:
  /// **'આધુનિક યુગ'**
  String get litEraAdhunik;

  /// No description provided for @litEraAnuAdhunik.
  ///
  /// In gu, this message translates to:
  /// **'અનુઆધુનિક યુગ'**
  String get litEraAnuAdhunik;

  /// No description provided for @litEraAlsoPragNarsinh.
  ///
  /// In gu, this message translates to:
  /// **'રાસ અને ફાગુનો સમય'**
  String get litEraAlsoPragNarsinh;

  /// No description provided for @litEraAlsoBhakti.
  ///
  /// In gu, this message translates to:
  /// **'નરસિંહ યુગ'**
  String get litEraAlsoBhakti;

  /// No description provided for @litEraAlsoSudharak.
  ///
  /// In gu, this message translates to:
  /// **'નર્મદ યુગ'**
  String get litEraAlsoSudharak;

  /// No description provided for @litEraAlsoPandit.
  ///
  /// In gu, this message translates to:
  /// **'ગોવર્ધન યુગ'**
  String get litEraAlsoPandit;

  /// No description provided for @litEraAlsoGandhi.
  ///
  /// In gu, this message translates to:
  /// **'સત્ય અને સાદગી'**
  String get litEraAlsoGandhi;

  /// No description provided for @litEraAlsoAnuGandhi.
  ///
  /// In gu, this message translates to:
  /// **'કવિતાનો યુગ'**
  String get litEraAlsoAnuGandhi;

  /// No description provided for @litEraAlsoAdhunik.
  ///
  /// In gu, this message translates to:
  /// **'નવા પ્રયોગો'**
  String get litEraAlsoAdhunik;

  /// No description provided for @litEraAlsoAnuAdhunik.
  ///
  /// In gu, this message translates to:
  /// **'આજનો અવાજ'**
  String get litEraAlsoAnuAdhunik;

  /// No description provided for @litYears.
  ///
  /// In gu, this message translates to:
  /// **'{from}–{to}'**
  String litYears(int from, int to);

  /// No description provided for @litYearsSince.
  ///
  /// In gu, this message translates to:
  /// **'{from}થી આજ સુધી'**
  String litYearsSince(int from);

  /// No description provided for @litKindWriter.
  ///
  /// In gu, this message translates to:
  /// **'સર્જક'**
  String get litKindWriter;

  /// No description provided for @litKindWork.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિ'**
  String get litKindWork;

  /// No description provided for @litKindForm.
  ///
  /// In gu, this message translates to:
  /// **'સ્વરૂપ'**
  String get litKindForm;

  /// No description provided for @litKindEra.
  ///
  /// In gu, this message translates to:
  /// **'યુગ'**
  String get litKindEra;

  /// No description provided for @litKindAward.
  ///
  /// In gu, this message translates to:
  /// **'સન્માન'**
  String get litKindAward;

  /// No description provided for @litKindInstitution.
  ///
  /// In gu, this message translates to:
  /// **'સંસ્થા'**
  String get litKindInstitution;

  /// No description provided for @litFamilyVerse.
  ///
  /// In gu, this message translates to:
  /// **'પદ્ય'**
  String get litFamilyVerse;

  /// No description provided for @litFamilyFiction.
  ///
  /// In gu, this message translates to:
  /// **'કથા'**
  String get litFamilyFiction;

  /// No description provided for @litFamilyStage.
  ///
  /// In gu, this message translates to:
  /// **'રંગભૂમિ'**
  String get litFamilyStage;

  /// No description provided for @litFamilyProse.
  ///
  /// In gu, this message translates to:
  /// **'ગદ્ય'**
  String get litFamilyProse;

  /// No description provided for @litFamilyFolk.
  ///
  /// In gu, this message translates to:
  /// **'લોક અને બાળ'**
  String get litFamilyFolk;

  /// No description provided for @litFamilyScholarship.
  ///
  /// In gu, this message translates to:
  /// **'કોશ અને વિદ્યા'**
  String get litFamilyScholarship;

  /// No description provided for @litFormPad.
  ///
  /// In gu, this message translates to:
  /// **'પદ'**
  String get litFormPad;

  /// No description provided for @litFormBhajan.
  ///
  /// In gu, this message translates to:
  /// **'ભજન'**
  String get litFormBhajan;

  /// No description provided for @litFormPrabhatiyu.
  ///
  /// In gu, this message translates to:
  /// **'પ્રભાતિયું'**
  String get litFormPrabhatiyu;

  /// No description provided for @litFormGarbi.
  ///
  /// In gu, this message translates to:
  /// **'ગરબી'**
  String get litFormGarbi;

  /// No description provided for @litFormAkhyan.
  ///
  /// In gu, this message translates to:
  /// **'આખ્યાન'**
  String get litFormAkhyan;

  /// No description provided for @litFormRas.
  ///
  /// In gu, this message translates to:
  /// **'રાસ'**
  String get litFormRas;

  /// No description provided for @litFormPhagu.
  ///
  /// In gu, this message translates to:
  /// **'ફાગુ'**
  String get litFormPhagu;

  /// No description provided for @litFormChhappa.
  ///
  /// In gu, this message translates to:
  /// **'છપ્પા'**
  String get litFormChhappa;

  /// No description provided for @litFormDuho.
  ///
  /// In gu, this message translates to:
  /// **'દુહો'**
  String get litFormDuho;

  /// No description provided for @litFormKhandkavya.
  ///
  /// In gu, this message translates to:
  /// **'ખંડકાવ્ય'**
  String get litFormKhandkavya;

  /// No description provided for @litFormSonnet.
  ///
  /// In gu, this message translates to:
  /// **'સૉનેટ'**
  String get litFormSonnet;

  /// No description provided for @litFormGeet.
  ///
  /// In gu, this message translates to:
  /// **'ગીત'**
  String get litFormGeet;

  /// No description provided for @litFormGhazal.
  ///
  /// In gu, this message translates to:
  /// **'ગઝલ'**
  String get litFormGhazal;

  /// No description provided for @litFormKavita.
  ///
  /// In gu, this message translates to:
  /// **'કવિતા'**
  String get litFormKavita;

  /// No description provided for @litFormNovel.
  ///
  /// In gu, this message translates to:
  /// **'નવલકથા'**
  String get litFormNovel;

  /// No description provided for @litFormShortStory.
  ///
  /// In gu, this message translates to:
  /// **'ટૂંકી વાર્તા'**
  String get litFormShortStory;

  /// No description provided for @litFormPlay.
  ///
  /// In gu, this message translates to:
  /// **'નાટક'**
  String get litFormPlay;

  /// No description provided for @litFormBhavai.
  ///
  /// In gu, this message translates to:
  /// **'ભવાઈ'**
  String get litFormBhavai;

  /// No description provided for @litFormEssay.
  ///
  /// In gu, this message translates to:
  /// **'નિબંધ'**
  String get litFormEssay;

  /// No description provided for @litFormHumour.
  ///
  /// In gu, this message translates to:
  /// **'હાસ્ય'**
  String get litFormHumour;

  /// No description provided for @litFormAutobiography.
  ///
  /// In gu, this message translates to:
  /// **'આત્મકથા'**
  String get litFormAutobiography;

  /// No description provided for @litFormBiography.
  ///
  /// In gu, this message translates to:
  /// **'જીવનચરિત્ર'**
  String get litFormBiography;

  /// No description provided for @litFormCriticism.
  ///
  /// In gu, this message translates to:
  /// **'વિવેચન'**
  String get litFormCriticism;

  /// No description provided for @litFormChildren.
  ///
  /// In gu, this message translates to:
  /// **'બાળસાહિત્ય'**
  String get litFormChildren;

  /// No description provided for @litFormFolk.
  ///
  /// In gu, this message translates to:
  /// **'લોકસાહિત્ય'**
  String get litFormFolk;

  /// No description provided for @litFormTravel.
  ///
  /// In gu, this message translates to:
  /// **'પ્રવાસ'**
  String get litFormTravel;

  /// No description provided for @litFormDictionary.
  ///
  /// In gu, this message translates to:
  /// **'કોશ'**
  String get litFormDictionary;

  /// No description provided for @litFormGrammar.
  ///
  /// In gu, this message translates to:
  /// **'વ્યાકરણ'**
  String get litFormGrammar;

  /// No description provided for @litFormJournalism.
  ///
  /// In gu, this message translates to:
  /// **'પત્રકારત્વ'**
  String get litFormJournalism;

  /// No description provided for @litFormTranslation.
  ///
  /// In gu, this message translates to:
  /// **'અનુવાદ'**
  String get litFormTranslation;

  /// No description provided for @litHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતી સાહિત્ય'**
  String get litHeroTitle;

  /// No description provided for @litHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'હજાર વર્ષની કલમ: જૈન સાધુઓના રાસથી નરસિંહનાં પ્રભાતિયાં, સરસ્વતીચંદ્ર અને આજની ગઝલ સુધી.'**
  String get litHeroBody;

  /// No description provided for @litStatWriters.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} સર્જકો} =1{1 સર્જક} other{{n} સર્જકો}}'**
  String litStatWriters(int n);

  /// No description provided for @litStatWorks.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} કૃતિઓ} =1{1 કૃતિ} other{{n} કૃતિઓ}}'**
  String litStatWorks(int n);

  /// No description provided for @litWriters.
  ///
  /// In gu, this message translates to:
  /// **'સર્જકો'**
  String get litWriters;

  /// No description provided for @litWorks.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિઓ'**
  String get litWorks;

  /// No description provided for @litQuiz.
  ///
  /// In gu, this message translates to:
  /// **'કોણે લખ્યું?'**
  String get litQuiz;

  /// No description provided for @litEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્યનાં પાનાં હજી ખૂલી રહ્યાં છે'**
  String get litEmptyTitle;

  /// No description provided for @litEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'સર્જકો અને કૃતિઓ ચકાસાઈને અહીં આવશે.'**
  String get litEmptyBody;

  /// No description provided for @litLineTitle.
  ///
  /// In gu, this message translates to:
  /// **'આજની પંક્તિ'**
  String get litLineTitle;

  /// No description provided for @litLineMeaning.
  ///
  /// In gu, this message translates to:
  /// **'અર્થ'**
  String get litLineMeaning;

  /// No description provided for @litLineBy.
  ///
  /// In gu, this message translates to:
  /// **'— {name}'**
  String litLineBy(String name);

  /// No description provided for @litLineShare.
  ///
  /// In gu, this message translates to:
  /// **'{line}\n— {name}\n\nગુજરાત સફર'**
  String litLineShare(String line, String name);

  /// No description provided for @litJourneyTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્યની સફર'**
  String get litJourneyTitle;

  /// No description provided for @litJourneyBody.
  ///
  /// In gu, this message translates to:
  /// **'યુગ પસંદ કરો: તે સમયના સર્જકો અને કૃતિઓ જુઓ.'**
  String get litJourneyBody;

  /// No description provided for @litEraOpen.
  ///
  /// In gu, this message translates to:
  /// **'આ યુગ વિશે વાંચો'**
  String get litEraOpen;

  /// No description provided for @litEraEmpty.
  ///
  /// In gu, this message translates to:
  /// **'આ યુગના સર્જકો હજી ઉમેરાઈ રહ્યા છે.'**
  String get litEraEmpty;

  /// No description provided for @litClassicsTitle.
  ///
  /// In gu, this message translates to:
  /// **'અમર કૃતિઓ'**
  String get litClassicsTitle;

  /// No description provided for @litFirstsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પહેલું કોણ?'**
  String get litFirstsTitle;

  /// No description provided for @litFirstsBody.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતી સાહિત્યમાં જે પહેલી વાર બન્યું.'**
  String get litFirstsBody;

  /// No description provided for @litFormsTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્યનાં સ્વરૂપો'**
  String get litFormsTitle;

  /// No description provided for @litFormsBody.
  ///
  /// In gu, this message translates to:
  /// **'પદ, આખ્યાન, ગઝલ, નવલકથા: દરેક સ્વરૂપની પોતાની રીત.'**
  String get litFormsBody;

  /// No description provided for @litAwardsTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્યનાં સન્માન'**
  String get litAwardsTitle;

  /// No description provided for @litInstitutionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્ય સંસ્થાઓ'**
  String get litInstitutionsTitle;

  /// No description provided for @litQuizCardTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોણે લખ્યું?'**
  String get litQuizCardTitle;

  /// No description provided for @litQuizCardBody.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિ, પંક્તિ કે ઉપનામ પરથી સર્જક ઓળખો.'**
  String get litQuizCardBody;

  /// No description provided for @litQuizStart.
  ///
  /// In gu, this message translates to:
  /// **'રમો'**
  String get litQuizStart;

  /// No description provided for @litShelfTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારી છાજલી'**
  String get litShelfTitle;

  /// No description provided for @litShelfRead.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} વાંચી} =1{1 વાંચી} other{{n} વાંચી}}'**
  String litShelfRead(int n);

  /// No description provided for @litShelfToRead.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} વાંચવી છે} =1{1 વાંચવી છે} other{{n} વાંચવી છે}}'**
  String litShelfToRead(int n);

  /// No description provided for @litShelfLoved.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} પ્રિય સર્જકો} =1{1 પ્રિય સર્જક} other{{n} પ્રિય સર્જકો}}'**
  String litShelfLoved(int n);

  /// No description provided for @litShelfEmpty.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિ પર \"વાંચવી છે\" દબાવો: તે અહીં રહેશે.'**
  String get litShelfEmpty;

  /// No description provided for @litMarkRead.
  ///
  /// In gu, this message translates to:
  /// **'વાંચી'**
  String get litMarkRead;

  /// No description provided for @litMarkToRead.
  ///
  /// In gu, this message translates to:
  /// **'વાંચવી છે'**
  String get litMarkToRead;

  /// No description provided for @litMarkLoved.
  ///
  /// In gu, this message translates to:
  /// **'પ્રિય'**
  String get litMarkLoved;

  /// No description provided for @litSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'નામ, ઉપનામ, કૃતિ કે ગામ શોધો'**
  String get litSearchHint;

  /// No description provided for @litSearchClear.
  ///
  /// In gu, this message translates to:
  /// **'શોધ સાફ કરો'**
  String get litSearchClear;

  /// No description provided for @litNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ શોધ સાથે કંઈ મળ્યું નહીં.'**
  String get litNoMatch;

  /// No description provided for @litAllAges.
  ///
  /// In gu, this message translates to:
  /// **'બધા યુગ'**
  String get litAllAges;

  /// No description provided for @litFilterAge.
  ///
  /// In gu, this message translates to:
  /// **'યુગ'**
  String get litFilterAge;

  /// No description provided for @litFilterForm.
  ///
  /// In gu, this message translates to:
  /// **'સ્વરૂપ'**
  String get litFilterForm;

  /// No description provided for @litIndex.
  ///
  /// In gu, this message translates to:
  /// **'અક્ષર પ્રમાણે'**
  String get litIndex;

  /// No description provided for @litIndexLetter.
  ///
  /// In gu, this message translates to:
  /// **'{letter}થી શરૂ થતાં નામ'**
  String litIndexLetter(String letter);

  /// No description provided for @litUndated.
  ///
  /// In gu, this message translates to:
  /// **'યુગ નક્કી નથી'**
  String get litUndated;

  /// No description provided for @litFactsPen.
  ///
  /// In gu, this message translates to:
  /// **'ઉપનામ'**
  String get litFactsPen;

  /// No description provided for @litFactsLife.
  ///
  /// In gu, this message translates to:
  /// **'જીવન'**
  String get litFactsLife;

  /// No description provided for @litFactsBorn.
  ///
  /// In gu, this message translates to:
  /// **'જન્મ'**
  String get litFactsBorn;

  /// No description provided for @litFactsAge.
  ///
  /// In gu, this message translates to:
  /// **'યુગ'**
  String get litFactsAge;

  /// No description provided for @litFactsForms.
  ///
  /// In gu, this message translates to:
  /// **'સ્વરૂપો'**
  String get litFactsForms;

  /// No description provided for @litFactsBy.
  ///
  /// In gu, this message translates to:
  /// **'સર્જક'**
  String get litFactsBy;

  /// No description provided for @litFactsYear.
  ///
  /// In gu, this message translates to:
  /// **'વર્ષ'**
  String get litFactsYear;

  /// No description provided for @litFactsForm.
  ///
  /// In gu, this message translates to:
  /// **'સ્વરૂપ'**
  String get litFactsForm;

  /// No description provided for @litFactsSince.
  ///
  /// In gu, this message translates to:
  /// **'શરૂઆત'**
  String get litFactsSince;

  /// No description provided for @litFactsFounded.
  ///
  /// In gu, this message translates to:
  /// **'સ્થાપના'**
  String get litFactsFounded;

  /// No description provided for @litFactsPlace.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ'**
  String get litFactsPlace;

  /// No description provided for @litLifeSpan.
  ///
  /// In gu, this message translates to:
  /// **'{born}–{died}'**
  String litLifeSpan(int born, int died);

  /// No description provided for @litLifeBorn.
  ///
  /// In gu, this message translates to:
  /// **'જન્મ {born}'**
  String litLifeBorn(int born);

  /// No description provided for @litLifeDied.
  ///
  /// In gu, this message translates to:
  /// **'અવસાન {died}'**
  String litLifeDied(int died);

  /// No description provided for @litFirstBadge.
  ///
  /// In gu, this message translates to:
  /// **'પહેલી વાર'**
  String get litFirstBadge;

  /// No description provided for @litLinesTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાદગાર પંક્તિઓ'**
  String get litLinesTitle;

  /// No description provided for @litWorksTitle.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિઓ'**
  String get litWorksTitle;

  /// No description provided for @litKnownWorks.
  ///
  /// In gu, this message translates to:
  /// **'જાણીતી કૃતિઓ'**
  String get litKnownWorks;

  /// No description provided for @litLifeLineTitle.
  ///
  /// In gu, this message translates to:
  /// **'જીવનરેખા'**
  String get litLifeLineTitle;

  /// No description provided for @litLifeLineBorn.
  ///
  /// In gu, this message translates to:
  /// **'જન્મ'**
  String get litLifeLineBorn;

  /// No description provided for @litLifeLineDied.
  ///
  /// In gu, this message translates to:
  /// **'અવસાન'**
  String get litLifeLineDied;

  /// No description provided for @litAwardsOf.
  ///
  /// In gu, this message translates to:
  /// **'સન્માન'**
  String get litAwardsOf;

  /// No description provided for @litReadOnline.
  ///
  /// In gu, this message translates to:
  /// **'મફત ઓનલાઇન વાંચો'**
  String get litReadOnline;

  /// No description provided for @litReadOnlineNote.
  ///
  /// In gu, this message translates to:
  /// **'પુસ્તક બહારની વેબસાઇટ પર ખૂલશે.'**
  String get litReadOnlineNote;

  /// No description provided for @litSameAge.
  ///
  /// In gu, this message translates to:
  /// **'આ યુગના બીજા સર્જકો'**
  String get litSameAge;

  /// No description provided for @litEraWriters.
  ///
  /// In gu, this message translates to:
  /// **'આ યુગના સર્જકો'**
  String get litEraWriters;

  /// No description provided for @litEraWorks.
  ///
  /// In gu, this message translates to:
  /// **'આ યુગની કૃતિઓ'**
  String get litEraWorks;

  /// No description provided for @litFormExamples.
  ///
  /// In gu, this message translates to:
  /// **'આ સ્વરૂપમાં'**
  String get litFormExamples;

  /// No description provided for @litPeople.
  ///
  /// In gu, this message translates to:
  /// **'જોડાયેલા સર્જકો'**
  String get litPeople;

  /// No description provided for @litOpenWriter.
  ///
  /// In gu, this message translates to:
  /// **'સર્જક વિશે'**
  String get litOpenWriter;

  /// No description provided for @litQuizTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોણે લખ્યું?'**
  String get litQuizTitle;

  /// No description provided for @litQuizAskWork.
  ///
  /// In gu, this message translates to:
  /// **'આ કૃતિ કોણે લખી?'**
  String get litQuizAskWork;

  /// No description provided for @litQuizAskLine.
  ///
  /// In gu, this message translates to:
  /// **'આ પંક્તિ કોની?'**
  String get litQuizAskLine;

  /// No description provided for @litQuizAskPen.
  ///
  /// In gu, this message translates to:
  /// **'આ ઉપનામ કોનું?'**
  String get litQuizAskPen;

  /// No description provided for @litQuizProgress.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {n}'**
  String litQuizProgress(int n, int total);

  /// No description provided for @litQuizRight.
  ///
  /// In gu, this message translates to:
  /// **'સાચું!'**
  String get litQuizRight;

  /// No description provided for @litQuizWrong.
  ///
  /// In gu, this message translates to:
  /// **'જવાબ: {name}'**
  String litQuizWrong(String name);

  /// No description provided for @litQuizNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get litQuizNext;

  /// No description provided for @litQuizDone.
  ///
  /// In gu, this message translates to:
  /// **'પૂરું!'**
  String get litQuizDone;

  /// No description provided for @litQuizScore.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {n} સાચા'**
  String litQuizScore(int n, int total);

  /// No description provided for @litQuizAgain.
  ///
  /// In gu, this message translates to:
  /// **'ફરી રમો'**
  String get litQuizAgain;

  /// No description provided for @litQuizTooFew.
  ///
  /// In gu, this message translates to:
  /// **'રમત માટે હજી પૂરતા સર્જકો નથી.'**
  String get litQuizTooFew;

  /// No description provided for @litQuizOpen.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિ વિશે વાંચો'**
  String get litQuizOpen;

  /// No description provided for @litQuizPraiseHigh.
  ///
  /// In gu, this message translates to:
  /// **'વાહ! તમે સાચા સાહિત્યરસિક છો.'**
  String get litQuizPraiseHigh;

  /// No description provided for @litQuizPraiseMid.
  ///
  /// In gu, this message translates to:
  /// **'સરસ! થોડું વધુ વાંચીએ.'**
  String get litQuizPraiseMid;

  /// No description provided for @litQuizPraiseLow.
  ///
  /// In gu, this message translates to:
  /// **'શરૂઆત થઈ ગઈ: સર્જકોને મળો અને ફરી રમો.'**
  String get litQuizPraiseLow;

  /// No description provided for @litSuggest.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ સર્જક કે કૃતિ બાકી છે? જણાવો'**
  String get litSuggest;

  /// No description provided for @litShare.
  ///
  /// In gu, this message translates to:
  /// **'શેર કરો'**
  String get litShare;

  /// No description provided for @litReadFailed.
  ///
  /// In gu, this message translates to:
  /// **'લિંક ખોલી ન શકાઈ'**
  String get litReadFailed;

  /// No description provided for @litSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું જુઓ'**
  String get litSeeAll;

  /// No description provided for @litAllWriters.
  ///
  /// In gu, this message translates to:
  /// **'બધા સર્જકો'**
  String get litAllWriters;

  /// No description provided for @litAllWorks.
  ///
  /// In gu, this message translates to:
  /// **'બધી કૃતિઓ'**
  String get litAllWorks;

  /// No description provided for @litSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ સર્જક કે કૃતિ બાકી છે?'**
  String get litSuggestTitle;

  /// No description provided for @litSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામના કવિ, લોકગીત કે પુસ્તક વિશે જણાવો: ચકાસીને ઉમેરીશું.'**
  String get litSuggestBody;

  /// No description provided for @litSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'સૂચવો'**
  String get litSuggestButton;

  /// No description provided for @festHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના તહેવારો'**
  String get festHeroTitle;

  /// No description provided for @festHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'તિથિએ તિથિએ ઉત્સવ: પતંગથી ગરબા, રથથી લોકમેળા સુધી — ગુજરાતનું આખું વર્ષ એક જ પાને.'**
  String get festHeroBody;

  /// No description provided for @festStatCount.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} તહેવાર} =1{1 તહેવાર} other{{n} તહેવાર}}'**
  String festStatCount(int n);

  /// No description provided for @festStatFairs.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} મેળા} =1{1 મેળો} other{{n} મેળા}}'**
  String festStatFairs(int n);

  /// No description provided for @festNextTitle.
  ///
  /// In gu, this message translates to:
  /// **'આગળ આવી રહ્યું છે'**
  String get festNextTitle;

  /// No description provided for @festNowTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ દિવસોના તહેવારો'**
  String get festNowTitle;

  /// No description provided for @festNowBody.
  ///
  /// In gu, this message translates to:
  /// **'{month}માં સામાન્ય રીતે આવતા તહેવારો'**
  String festNowBody(String month);

  /// No description provided for @festYearTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતી વર્ષનું ચક્ર'**
  String get festYearTitle;

  /// No description provided for @festYearBody.
  ///
  /// In gu, this message translates to:
  /// **'વર્ષ કારતક સુદ એકમે, દિવાળીના બીજા દિવસે, શરૂ થાય છે. બાર મહિના, છ ઋતુ: મહિનો પસંદ કરો.'**
  String get festYearBody;

  /// No description provided for @festMonthEmpty.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિનાના તહેવારો હજી ઉમેરાયા નથી.'**
  String get festMonthEmpty;

  /// No description provided for @festBigTitle.
  ///
  /// In gu, this message translates to:
  /// **'મોટા તહેવારો'**
  String get festBigTitle;

  /// No description provided for @festFairsTitle.
  ///
  /// In gu, this message translates to:
  /// **'લોકમેળા'**
  String get festFairsTitle;

  /// No description provided for @festFairsBody.
  ///
  /// In gu, this message translates to:
  /// **'મંદિરે, નદીકાંઠે અને ગામને પાદરે ભરાતા મેળા, પ્રદેશ પ્રમાણે.'**
  String get festFairsBody;

  /// No description provided for @festVratsTitle.
  ///
  /// In gu, this message translates to:
  /// **'વ્રત અને ઉપવાસ'**
  String get festVratsTitle;

  /// No description provided for @festUtsavsTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવ અને મહોત્સવ'**
  String get festUtsavsTitle;

  /// No description provided for @festFaithsTitle.
  ///
  /// In gu, this message translates to:
  /// **'બધા ધર્મોના તહેવારો'**
  String get festFaithsTitle;

  /// No description provided for @festFaithsBody.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત અનેક ધર્મો અને સમાજોનું ઘર છે.'**
  String get festFaithsBody;

  /// No description provided for @festCalendarTitle.
  ///
  /// In gu, this message translates to:
  /// **'તારીખો સાથેનું કેલેન્ડર'**
  String get festCalendarTitle;

  /// No description provided for @festCalendarBody.
  ///
  /// In gu, this message translates to:
  /// **'તિથિ દર વર્ષે અંગ્રેજી તારીખ બદલે છે. સત્તાવાર તારીખો જાહેર થાય એટલે કેલેન્ડરમાં મુકાય છે.'**
  String get festCalendarBody;

  /// No description provided for @festCalendarButton.
  ///
  /// In gu, this message translates to:
  /// **'કેલેન્ડર ખોલો'**
  String get festCalendarButton;

  /// No description provided for @festAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા તહેવારો'**
  String get festAll;

  /// No description provided for @festSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું જુઓ'**
  String get festSeeAll;

  /// No description provided for @festEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'તહેવારોનાં પાનાં તૈયાર થઈ રહ્યાં છે'**
  String get festEmptyTitle;

  /// No description provided for @festEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક તહેવાર સ્રોત સાથે ચકાસીને ઉમેરાય છે. થોડા સમય પછી ફરી જુઓ.'**
  String get festEmptyBody;

  /// No description provided for @festSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'તહેવાર, મેળો કે સ્થળ શોધો'**
  String get festSearchHint;

  /// No description provided for @festNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ તહેવાર નથી.'**
  String get festNoMatch;

  /// No description provided for @festFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા'**
  String get festFilterAll;

  /// No description provided for @festMonthAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા મહિના'**
  String get festMonthAll;

  /// No description provided for @festOtherDates.
  ///
  /// In gu, this message translates to:
  /// **'અંગ્રેજી, હિજરી કે પારસી તારીખે'**
  String get festOtherDates;

  /// No description provided for @festKindParv.
  ///
  /// In gu, this message translates to:
  /// **'પર્વ'**
  String get festKindParv;

  /// No description provided for @festKindVrat.
  ///
  /// In gu, this message translates to:
  /// **'વ્રત'**
  String get festKindVrat;

  /// No description provided for @festKindMela.
  ///
  /// In gu, this message translates to:
  /// **'મેળો'**
  String get festKindMela;

  /// No description provided for @festKindUtsav.
  ///
  /// In gu, this message translates to:
  /// **'ઉત્સવ'**
  String get festKindUtsav;

  /// No description provided for @festMonthKartak.
  ///
  /// In gu, this message translates to:
  /// **'કારતક'**
  String get festMonthKartak;

  /// No description provided for @festMonthMagshar.
  ///
  /// In gu, this message translates to:
  /// **'માગશર'**
  String get festMonthMagshar;

  /// No description provided for @festMonthPosh.
  ///
  /// In gu, this message translates to:
  /// **'પોષ'**
  String get festMonthPosh;

  /// No description provided for @festMonthMaha.
  ///
  /// In gu, this message translates to:
  /// **'મહા'**
  String get festMonthMaha;

  /// No description provided for @festMonthFagan.
  ///
  /// In gu, this message translates to:
  /// **'ફાગણ'**
  String get festMonthFagan;

  /// No description provided for @festMonthChaitra.
  ///
  /// In gu, this message translates to:
  /// **'ચૈત્ર'**
  String get festMonthChaitra;

  /// No description provided for @festMonthVaishakh.
  ///
  /// In gu, this message translates to:
  /// **'વૈશાખ'**
  String get festMonthVaishakh;

  /// No description provided for @festMonthJeth.
  ///
  /// In gu, this message translates to:
  /// **'જેઠ'**
  String get festMonthJeth;

  /// No description provided for @festMonthAshadh.
  ///
  /// In gu, this message translates to:
  /// **'અષાઢ'**
  String get festMonthAshadh;

  /// No description provided for @festMonthShravan.
  ///
  /// In gu, this message translates to:
  /// **'શ્રાવણ'**
  String get festMonthShravan;

  /// No description provided for @festMonthBhadarvo.
  ///
  /// In gu, this message translates to:
  /// **'ભાદરવો'**
  String get festMonthBhadarvo;

  /// No description provided for @festMonthAso.
  ///
  /// In gu, this message translates to:
  /// **'આસો'**
  String get festMonthAso;

  /// No description provided for @festSud.
  ///
  /// In gu, this message translates to:
  /// **'સુદ'**
  String get festSud;

  /// No description provided for @festVad.
  ///
  /// In gu, this message translates to:
  /// **'વદ'**
  String get festVad;

  /// No description provided for @festPunam.
  ///
  /// In gu, this message translates to:
  /// **'પૂનમ'**
  String get festPunam;

  /// No description provided for @festAmas.
  ///
  /// In gu, this message translates to:
  /// **'અમાસ'**
  String get festAmas;

  /// No description provided for @festRituVasant.
  ///
  /// In gu, this message translates to:
  /// **'વસંત'**
  String get festRituVasant;

  /// No description provided for @festRituGrishma.
  ///
  /// In gu, this message translates to:
  /// **'ગ્રીષ્મ'**
  String get festRituGrishma;

  /// No description provided for @festRituVarsha.
  ///
  /// In gu, this message translates to:
  /// **'વર્ષા'**
  String get festRituVarsha;

  /// No description provided for @festRituSharad.
  ///
  /// In gu, this message translates to:
  /// **'શરદ'**
  String get festRituSharad;

  /// No description provided for @festRituHemant.
  ///
  /// In gu, this message translates to:
  /// **'હેમંત'**
  String get festRituHemant;

  /// No description provided for @festRituShishir.
  ///
  /// In gu, this message translates to:
  /// **'શિશિર'**
  String get festRituShishir;

  /// No description provided for @festFaithHindu.
  ///
  /// In gu, this message translates to:
  /// **'હિંદુ'**
  String get festFaithHindu;

  /// No description provided for @festFaithJain.
  ///
  /// In gu, this message translates to:
  /// **'જૈન'**
  String get festFaithJain;

  /// No description provided for @festFaithMuslim.
  ///
  /// In gu, this message translates to:
  /// **'મુસ્લિમ'**
  String get festFaithMuslim;

  /// No description provided for @festFaithParsi.
  ///
  /// In gu, this message translates to:
  /// **'પારસી'**
  String get festFaithParsi;

  /// No description provided for @festFaithChristian.
  ///
  /// In gu, this message translates to:
  /// **'ખ્રિસ્તી'**
  String get festFaithChristian;

  /// No description provided for @festFaithSikh.
  ///
  /// In gu, this message translates to:
  /// **'શીખ'**
  String get festFaithSikh;

  /// No description provided for @festCalLunar.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતી પંચાંગ (તિથિ)'**
  String get festCalLunar;

  /// No description provided for @festCalSolar.
  ///
  /// In gu, this message translates to:
  /// **'સૂર્યની ગતિ (મકર સંક્રાંતિ)'**
  String get festCalSolar;

  /// No description provided for @festCalGregorian.
  ///
  /// In gu, this message translates to:
  /// **'અંગ્રેજી તારીખ'**
  String get festCalGregorian;

  /// No description provided for @festCalHijri.
  ///
  /// In gu, this message translates to:
  /// **'હિજરી કેલેન્ડર'**
  String get festCalHijri;

  /// No description provided for @festCalParsi.
  ///
  /// In gu, this message translates to:
  /// **'પારસી કેલેન્ડર'**
  String get festCalParsi;

  /// No description provided for @festFactsTitle.
  ///
  /// In gu, this message translates to:
  /// **'એક નજરે'**
  String get festFactsTitle;

  /// No description provided for @festFactWhen.
  ///
  /// In gu, this message translates to:
  /// **'તિથિ'**
  String get festFactWhen;

  /// No description provided for @festFactWhenWords.
  ///
  /// In gu, this message translates to:
  /// **'ક્યારે'**
  String get festFactWhenWords;

  /// No description provided for @festFactDays.
  ///
  /// In gu, this message translates to:
  /// **'કેટલા દિવસ'**
  String get festFactDays;

  /// No description provided for @festFactSeason.
  ///
  /// In gu, this message translates to:
  /// **'ઋતુ'**
  String get festFactSeason;

  /// No description provided for @festFactRoughly.
  ///
  /// In gu, this message translates to:
  /// **'સામાન્ય રીતે'**
  String get festFactRoughly;

  /// No description provided for @festFactCalendar.
  ///
  /// In gu, this message translates to:
  /// **'કેલેન્ડર'**
  String get festFactCalendar;

  /// No description provided for @festFactFaith.
  ///
  /// In gu, this message translates to:
  /// **'ધર્મ'**
  String get festFactFaith;

  /// No description provided for @festFactWhere.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં'**
  String get festFactWhere;

  /// No description provided for @festFactWho.
  ///
  /// In gu, this message translates to:
  /// **'કોણ ઊજવે'**
  String get festFactWho;

  /// No description provided for @festAllGujarat.
  ///
  /// In gu, this message translates to:
  /// **'આખું ગુજરાત'**
  String get festAllGujarat;

  /// No description provided for @festDateMoves.
  ///
  /// In gu, this message translates to:
  /// **'તિથિ પ્રમાણે ઊજવાય, એટલે અંગ્રેજી તારીખ દર વર્ષે બદલાય છે.'**
  String get festDateMoves;

  /// No description provided for @festThisYear.
  ///
  /// In gu, this message translates to:
  /// **'આ વખતની તારીખ'**
  String get festThisYear;

  /// No description provided for @festNoDateYet.
  ///
  /// In gu, this message translates to:
  /// **'આ વખતની સત્તાવાર તારીખ હજી ઉમેરાઈ નથી. તિથિ માટે પંચાંગ જુઓ.'**
  String get festNoDateYet;

  /// No description provided for @festRituals.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે ઊજવાય'**
  String get festRituals;

  /// No description provided for @festFoods.
  ///
  /// In gu, this message translates to:
  /// **'તહેવારનું ભોજન'**
  String get festFoods;

  /// No description provided for @festPlaces.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં જોવું'**
  String get festPlaces;

  /// No description provided for @festGreeting.
  ///
  /// In gu, this message translates to:
  /// **'શુભેચ્છા'**
  String get festGreeting;

  /// No description provided for @festGreetingShare.
  ///
  /// In gu, this message translates to:
  /// **'શુભેચ્છા મોકલો'**
  String get festGreetingShare;

  /// No description provided for @festWords.
  ///
  /// In gu, this message translates to:
  /// **'તહેવારના શબ્દો'**
  String get festWords;

  /// No description provided for @festTips.
  ///
  /// In gu, this message translates to:
  /// **'જતાં પહેલાં'**
  String get festTips;

  /// No description provided for @festLinks.
  ///
  /// In gu, this message translates to:
  /// **'સાથે જોડાયેલું'**
  String get festLinks;

  /// No description provided for @festSameMonth.
  ///
  /// In gu, this message translates to:
  /// **'એ જ મહિનાના બીજા તહેવારો'**
  String get festSameMonth;

  /// No description provided for @festSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ તહેવાર કે મેળો બાકી છે?'**
  String get festSuggestTitle;

  /// No description provided for @festSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામનો મેળો, વ્રત કે ઉત્સવ જણાવો: ચકાસીને ઉમેરીશું.'**
  String get festSuggestBody;

  /// No description provided for @festSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'સૂચવો'**
  String get festSuggestButton;

  /// No description provided for @festQuizTitle.
  ///
  /// In gu, this message translates to:
  /// **'કયા મહિને?'**
  String get festQuizTitle;

  /// No description provided for @festQuizBody.
  ///
  /// In gu, this message translates to:
  /// **'તહેવાર જુઓ, ગુજરાતી મહિનો ઓળખો.'**
  String get festQuizBody;

  /// No description provided for @festQuizStart.
  ///
  /// In gu, this message translates to:
  /// **'રમો'**
  String get festQuizStart;

  /// No description provided for @festQuizQuestion.
  ///
  /// In gu, this message translates to:
  /// **'{name} કયા ગુજરાતી મહિનામાં આવે?'**
  String festQuizQuestion(String name);

  /// No description provided for @festQuizRight.
  ///
  /// In gu, this message translates to:
  /// **'સાચું!'**
  String get festQuizRight;

  /// No description provided for @festQuizWrong.
  ///
  /// In gu, this message translates to:
  /// **'એ તો {month}માં આવે.'**
  String festQuizWrong(String month);

  /// No description provided for @festQuizNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get festQuizNext;

  /// No description provided for @festQuizScore.
  ///
  /// In gu, this message translates to:
  /// **'{right} / {total} સાચા'**
  String festQuizScore(int right, int total);

  /// No description provided for @festQuizAgain.
  ///
  /// In gu, this message translates to:
  /// **'ફરી રમો'**
  String get festQuizAgain;

  /// No description provided for @festQuizDone.
  ///
  /// In gu, this message translates to:
  /// **'શાબાશ! હવે તમે ગુજરાતી પંચાંગ જાણો છો.'**
  String get festQuizDone;

  /// No description provided for @festNowMark.
  ///
  /// In gu, this message translates to:
  /// **'હાલ'**
  String get festNowMark;

  /// No description provided for @herHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતનો વારસો'**
  String get herHeroTitle;

  /// No description provided for @herHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'હડપ્પાનાં નગરોથી સોલંકી મંદિરો, સલ્તનતની મસ્જિદો, રજવાડાંના મહેલો અને ગાંધીજીના આશ્રમ સુધી: પાંચ હજાર વર્ષ, પથ્થરે પથ્થરે.'**
  String get herHeroBody;

  /// No description provided for @herStatSites.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} સ્થળ} =1{1 સ્થળ} other{{n} સ્થળ}}'**
  String herStatSites(int n);

  /// No description provided for @herStatUnesco.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} વિશ્વ વારસો} =1{1 વિશ્વ વારસો} other{{n} વિશ્વ વારસા}}'**
  String herStatUnesco(int n);

  /// No description provided for @herSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'વાવ, કિલ્લો, મંદિર કે શહેર શોધો'**
  String get herSearchHint;

  /// No description provided for @herUnescoTitle.
  ///
  /// In gu, this message translates to:
  /// **'યુનેસ્કો વિશ્વ વારસો'**
  String get herUnescoTitle;

  /// No description provided for @herUnescoBody.
  ///
  /// In gu, this message translates to:
  /// **'આખી દુનિયા માટે સાચવવા જેવાં ગુજરાતનાં સ્થળ.'**
  String get herUnescoBody;

  /// No description provided for @herUnescoSince.
  ///
  /// In gu, this message translates to:
  /// **'યાદીમાં {year}થી'**
  String herUnescoSince(String year);

  /// No description provided for @herTimeTitle.
  ///
  /// In gu, this message translates to:
  /// **'સમયની સફર'**
  String get herTimeTitle;

  /// No description provided for @herTimeBody.
  ///
  /// In gu, this message translates to:
  /// **'યુગ પસંદ કરો: એ સમયે બંધાયેલાં સ્થળ ખૂલશે.'**
  String get herTimeBody;

  /// No description provided for @herKindsTitle.
  ///
  /// In gu, this message translates to:
  /// **'શું જોવું છે?'**
  String get herKindsTitle;

  /// No description provided for @herRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get herRegionsTitle;

  /// No description provided for @herFactTitle.
  ///
  /// In gu, this message translates to:
  /// **'આજની જાણવા જેવી વાત'**
  String get herFactTitle;

  /// No description provided for @herFactMore.
  ///
  /// In gu, this message translates to:
  /// **'વધુ વાંચો'**
  String get herFactMore;

  /// No description provided for @herFactNext.
  ///
  /// In gu, this message translates to:
  /// **'બીજી વાત'**
  String get herFactNext;

  /// No description provided for @herOldestTitle.
  ///
  /// In gu, this message translates to:
  /// **'સૌથી જૂનાં'**
  String get herOldestTitle;

  /// No description provided for @herYearsOld.
  ///
  /// In gu, this message translates to:
  /// **'{n} વર્ષ જૂનું'**
  String herYearsOld(String n);

  /// No description provided for @herAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં સ્થળ'**
  String get herAll;

  /// No description provided for @herSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું જુઓ'**
  String get herSeeAll;

  /// No description provided for @herEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'વારસાનાં પાનાં તૈયાર થઈ રહ્યાં છે'**
  String get herEmptyTitle;

  /// No description provided for @herEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક સ્થળ સ્રોત સાથે ચકાસીને ઉમેરાય છે. થોડા સમય પછી ફરી જુઓ.'**
  String get herEmptyBody;

  /// No description provided for @herNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ સ્થળ નથી.'**
  String get herNoMatch;

  /// No description provided for @herFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં'**
  String get herFilterAll;

  /// No description provided for @herGroupEra.
  ///
  /// In gu, this message translates to:
  /// **'યુગ પ્રમાણે'**
  String get herGroupEra;

  /// No description provided for @herGroupRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get herGroupRegion;

  /// No description provided for @herGroupKind.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર પ્રમાણે'**
  String get herGroupKind;

  /// No description provided for @herOnlyUnesco.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત વિશ્વ વારસો'**
  String get herOnlyUnesco;

  /// No description provided for @herSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ વારસો બાકી છે?'**
  String get herSuggestTitle;

  /// No description provided for @herSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામની વાવ, દેરું, કિલ્લો કે હવેલી વિશે જણાવો: ચકાસીને ઉમેરીશું.'**
  String get herSuggestBody;

  /// No description provided for @herSuggestButton.
  ///
  /// In gu, this message translates to:
  /// **'સૂચવો'**
  String get herSuggestButton;

  /// No description provided for @herQuizTitle.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં છે?'**
  String get herQuizTitle;

  /// No description provided for @herQuizBody.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ જુઓ, એનું શહેર ઓળખો.'**
  String get herQuizBody;

  /// No description provided for @herQuizStart.
  ///
  /// In gu, this message translates to:
  /// **'રમો'**
  String get herQuizStart;

  /// No description provided for @herQuizQuestion.
  ///
  /// In gu, this message translates to:
  /// **'{name} ક્યાં છે?'**
  String herQuizQuestion(String name);

  /// No description provided for @herQuizRight.
  ///
  /// In gu, this message translates to:
  /// **'સાચું!'**
  String get herQuizRight;

  /// No description provided for @herQuizWrong.
  ///
  /// In gu, this message translates to:
  /// **'એ તો {city}માં છે.'**
  String herQuizWrong(String city);

  /// No description provided for @herQuizNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get herQuizNext;

  /// No description provided for @herQuizScore.
  ///
  /// In gu, this message translates to:
  /// **'{right} / {total} સાચા'**
  String herQuizScore(int right, int total);

  /// No description provided for @herQuizAgain.
  ///
  /// In gu, this message translates to:
  /// **'ફરી રમો'**
  String get herQuizAgain;

  /// No description provided for @herQuizDone.
  ///
  /// In gu, this message translates to:
  /// **'શાબાશ! તમે ગુજરાતનો વારસો ઓળખો છો.'**
  String get herQuizDone;

  /// No description provided for @herKindArchaeological.
  ///
  /// In gu, this message translates to:
  /// **'પુરાતત્ત્વ સ્થળ'**
  String get herKindArchaeological;

  /// No description provided for @herKindStepwell.
  ///
  /// In gu, this message translates to:
  /// **'વાવ'**
  String get herKindStepwell;

  /// No description provided for @herKindFort.
  ///
  /// In gu, this message translates to:
  /// **'કિલ્લા'**
  String get herKindFort;

  /// No description provided for @herKindPalace.
  ///
  /// In gu, this message translates to:
  /// **'મહેલ'**
  String get herKindPalace;

  /// No description provided for @herKindTemple.
  ///
  /// In gu, this message translates to:
  /// **'મંદિર'**
  String get herKindTemple;

  /// No description provided for @herKindJainTemple.
  ///
  /// In gu, this message translates to:
  /// **'જૈન તીર્થ'**
  String get herKindJainTemple;

  /// No description provided for @herKindMosque.
  ///
  /// In gu, this message translates to:
  /// **'મસ્જિદ'**
  String get herKindMosque;

  /// No description provided for @herKindTomb.
  ///
  /// In gu, this message translates to:
  /// **'રોજા અને મકબરા'**
  String get herKindTomb;

  /// No description provided for @herKindCaves.
  ///
  /// In gu, this message translates to:
  /// **'ગુફાઓ'**
  String get herKindCaves;

  /// No description provided for @herKindLake.
  ///
  /// In gu, this message translates to:
  /// **'તળાવ'**
  String get herKindLake;

  /// No description provided for @herKindMuseum.
  ///
  /// In gu, this message translates to:
  /// **'સંગ્રહાલય'**
  String get herKindMuseum;

  /// No description provided for @herKindMemorial.
  ///
  /// In gu, this message translates to:
  /// **'સ્મારક અને આશ્રમ'**
  String get herKindMemorial;

  /// No description provided for @herKindOldCity.
  ///
  /// In gu, this message translates to:
  /// **'જૂનાં નગર'**
  String get herKindOldCity;

  /// No description provided for @herKindInscription.
  ///
  /// In gu, this message translates to:
  /// **'શિલાલેખ'**
  String get herKindInscription;

  /// No description provided for @herKindOther.
  ///
  /// In gu, this message translates to:
  /// **'અન્ય'**
  String get herKindOther;

  /// No description provided for @herEraHarappan.
  ///
  /// In gu, this message translates to:
  /// **'હડપ્પા યુગ'**
  String get herEraHarappan;

  /// No description provided for @herEraAncient.
  ///
  /// In gu, this message translates to:
  /// **'પ્રાચીન'**
  String get herEraAncient;

  /// No description provided for @herEraSolanki.
  ///
  /// In gu, this message translates to:
  /// **'સોલંકી યુગ'**
  String get herEraSolanki;

  /// No description provided for @herEraSultanate.
  ///
  /// In gu, this message translates to:
  /// **'સલ્તનત'**
  String get herEraSultanate;

  /// No description provided for @herEraMughal.
  ///
  /// In gu, this message translates to:
  /// **'મુઘલ'**
  String get herEraMughal;

  /// No description provided for @herEraMaratha.
  ///
  /// In gu, this message translates to:
  /// **'મરાઠા-ગાયકવાડ'**
  String get herEraMaratha;

  /// No description provided for @herEraPrincely.
  ///
  /// In gu, this message translates to:
  /// **'રજવાડાં અને અંગ્રેજ'**
  String get herEraPrincely;

  /// No description provided for @herEraModern.
  ///
  /// In gu, this message translates to:
  /// **'આઝાદી પછી'**
  String get herEraModern;

  /// No description provided for @herEraYearsHarappan.
  ///
  /// In gu, this message translates to:
  /// **'ઈ.સ. પૂર્વે ૩૦૦૦–૧૫૦૦ આસપાસ'**
  String get herEraYearsHarappan;

  /// No description provided for @herEraYearsAncient.
  ///
  /// In gu, this message translates to:
  /// **'ઈ.સ. પૂર્વે ૩૦૦થી ઈ.સ. ૯૦૦'**
  String get herEraYearsAncient;

  /// No description provided for @herEraYearsSolanki.
  ///
  /// In gu, this message translates to:
  /// **'ઈ.સ. ૯૪૦–૧૩૦૪'**
  String get herEraYearsSolanki;

  /// No description provided for @herEraYearsSultanate.
  ///
  /// In gu, this message translates to:
  /// **'ઈ.સ. ૧૩૦૪–૧૫૭૩'**
  String get herEraYearsSultanate;

  /// No description provided for @herEraYearsMughal.
  ///
  /// In gu, this message translates to:
  /// **'ઈ.સ. ૧૫૭૩–૧૭૫૦ આસપાસ'**
  String get herEraYearsMughal;

  /// No description provided for @herEraYearsMaratha.
  ///
  /// In gu, this message translates to:
  /// **'૧૮મી–૧૯મી સદી'**
  String get herEraYearsMaratha;

  /// No description provided for @herEraYearsPrincely.
  ///
  /// In gu, this message translates to:
  /// **'૧૯મી સદીથી ૧૯૪૭'**
  String get herEraYearsPrincely;

  /// No description provided for @herEraYearsModern.
  ///
  /// In gu, this message translates to:
  /// **'૧૯૪૭ પછી'**
  String get herEraYearsModern;

  /// No description provided for @herStatusUnesco.
  ///
  /// In gu, this message translates to:
  /// **'યુનેસ્કો વિશ્વ વારસો'**
  String get herStatusUnesco;

  /// No description provided for @herStatusUnescoTentative.
  ///
  /// In gu, this message translates to:
  /// **'યુનેસ્કોની સંભવિત યાદીમાં'**
  String get herStatusUnescoTentative;

  /// No description provided for @herStatusNational.
  ///
  /// In gu, this message translates to:
  /// **'રાષ્ટ્રીય સ્મારક (ભારતીય પુરાતત્ત્વ સર્વેક્ષણ)'**
  String get herStatusNational;

  /// No description provided for @herStatusState.
  ///
  /// In gu, this message translates to:
  /// **'રાજ્ય રક્ષિત સ્મારક'**
  String get herStatusState;

  /// No description provided for @herFactsTitle.
  ///
  /// In gu, this message translates to:
  /// **'એક નજરે'**
  String get herFactsTitle;

  /// No description provided for @herFactKind.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર'**
  String get herFactKind;

  /// No description provided for @herFactEra.
  ///
  /// In gu, this message translates to:
  /// **'યુગ'**
  String get herFactEra;

  /// No description provided for @herFactBuilt.
  ///
  /// In gu, this message translates to:
  /// **'ક્યારે બંધાયું'**
  String get herFactBuilt;

  /// No description provided for @herFactBuiltBy.
  ///
  /// In gu, this message translates to:
  /// **'કોણે બંધાવ્યું'**
  String get herFactBuiltBy;

  /// No description provided for @herFactStyle.
  ///
  /// In gu, this message translates to:
  /// **'શૈલી'**
  String get herFactStyle;

  /// No description provided for @herFactMaterial.
  ///
  /// In gu, this message translates to:
  /// **'શેનું બનેલું'**
  String get herFactMaterial;

  /// No description provided for @herFactCity.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં'**
  String get herFactCity;

  /// No description provided for @herFactRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get herFactRegion;

  /// No description provided for @herFactStatus.
  ///
  /// In gu, this message translates to:
  /// **'રક્ષણ'**
  String get herFactStatus;

  /// No description provided for @herFactAge.
  ///
  /// In gu, this message translates to:
  /// **'કેટલું જૂનું'**
  String get herFactAge;

  /// No description provided for @herFeatures.
  ///
  /// In gu, this message translates to:
  /// **'શું જોવું'**
  String get herFeatures;

  /// No description provided for @herStories.
  ///
  /// In gu, this message translates to:
  /// **'દંતકથા અને વાતો'**
  String get herStories;

  /// No description provided for @herDidYouKnow.
  ///
  /// In gu, this message translates to:
  /// **'જાણવા જેવું'**
  String get herDidYouKnow;

  /// No description provided for @herTips.
  ///
  /// In gu, this message translates to:
  /// **'જતાં પહેલાં'**
  String get herTips;

  /// No description provided for @herLinks.
  ///
  /// In gu, this message translates to:
  /// **'સાથે જોડાયેલું'**
  String get herLinks;

  /// No description provided for @herSameEra.
  ///
  /// In gu, this message translates to:
  /// **'એ જ યુગનો બીજો વારસો'**
  String get herSameEra;

  /// No description provided for @herNearby.
  ///
  /// In gu, this message translates to:
  /// **'નજીકનો વારસો'**
  String get herNearby;

  /// No description provided for @herKm.
  ///
  /// In gu, this message translates to:
  /// **'{n} કિ.મી.'**
  String herKm(String n);

  /// No description provided for @herMapTitle.
  ///
  /// In gu, this message translates to:
  /// **'નકશા પર વારસો'**
  String get herMapTitle;

  /// No description provided for @herMapBody.
  ///
  /// In gu, this message translates to:
  /// **'ટપકું દબાવો: સ્થળ ખૂલશે.'**
  String get herMapBody;

  /// No description provided for @herDirections.
  ///
  /// In gu, this message translates to:
  /// **'રસ્તો જુઓ'**
  String get herDirections;

  /// No description provided for @plHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત, સ્થળે સ્થળે'**
  String get plHeroTitle;

  /// No description provided for @plHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'કચ્છના સફેદ રણથી ડાંગનાં જંગલો, ગીરના સાવજથી સાગરકાંઠાનાં બંદરો અને ડુંગરે બેઠેલી માતાજી સુધી: ક્યાં જવું, ક્યારે જવું, કેવી રીતે પહોંચવું.'**
  String get plHeroBody;

  /// No description provided for @plStatPlaces.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} સ્થળ} =1{1 સ્થળ} other{{n} સ્થળ}}'**
  String plStatPlaces(int n);

  /// No description provided for @plStatDistricts.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} જિલ્લા} =1{1 જિલ્લો} other{{n} જિલ્લા}}'**
  String plStatDistricts(int n);

  /// No description provided for @plSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'દરિયો, ડુંગર, મંદિર, શહેર કે જિલ્લો શોધો'**
  String get plSearchHint;

  /// No description provided for @plAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં સ્થળ'**
  String get plAll;

  /// No description provided for @plKindsTitle.
  ///
  /// In gu, this message translates to:
  /// **'મન શું કહે છે?'**
  String get plKindsTitle;

  /// No description provided for @plKindsBody.
  ///
  /// In gu, this message translates to:
  /// **'દરિયો, ડુંગર, જંગલ કે મંદિર: પસંદ કરો.'**
  String get plKindsBody;

  /// No description provided for @plMonthTitle.
  ///
  /// In gu, this message translates to:
  /// **'ક્યારે જવું?'**
  String get plMonthTitle;

  /// No description provided for @plMonthBody.
  ///
  /// In gu, this message translates to:
  /// **'મહિનો પસંદ કરો: એ સમયે જે સ્થળ સૌથી સુંદર હોય એ દેખાશે.'**
  String get plMonthBody;

  /// No description provided for @plMonthNone.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિના માટે હજી કોઈ સ્થળની નોંધ નથી.'**
  String get plMonthNone;

  /// No description provided for @plNow.
  ///
  /// In gu, this message translates to:
  /// **'હમણાં'**
  String get plNow;

  /// No description provided for @plGoodInTitle.
  ///
  /// In gu, this message translates to:
  /// **'{month}માં જવા જેવાં'**
  String plGoodInTitle(String month);

  /// No description provided for @plWondersTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતનાં અજાયબ સ્થળ'**
  String get plWondersTitle;

  /// No description provided for @plWondersBody.
  ///
  /// In gu, this message translates to:
  /// **'જીવનમાં એક વાર તો જોવાં જ જોઈએ.'**
  String get plWondersBody;

  /// No description provided for @plBadgesTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઓળખ અને સન્માન'**
  String get plBadgesTitle;

  /// No description provided for @plBadgesBody.
  ///
  /// In gu, this message translates to:
  /// **'નેશનલ પાર્ક, રામસર સરોવર, જ્યોતિર્લિંગ: દરેકનો અર્થ અને ગુજરાતમાં ક્યાં ક્યાં.'**
  String get plBadgesBody;

  /// No description provided for @plMapTitle.
  ///
  /// In gu, this message translates to:
  /// **'નકશા પર ગુજરાત'**
  String get plMapTitle;

  /// No description provided for @plMapBody.
  ///
  /// In gu, this message translates to:
  /// **'ટપકું દબાવો: સ્થળ ખૂલશે. રંગ સ્થળનો પ્રકાર બતાવે છે.'**
  String get plMapBody;

  /// No description provided for @plFromTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારા શહેરથી કેટલું દૂર?'**
  String get plFromTitle;

  /// No description provided for @plFromBody.
  ///
  /// In gu, this message translates to:
  /// **'શહેર પસંદ કરો: એક દિવસની સહેલ, શનિ-રવિ કે લાંબી યાત્રા.'**
  String get plFromBody;

  /// No description provided for @plFromNone.
  ///
  /// In gu, this message translates to:
  /// **'આ અંતરમાં હજી કોઈ સ્થળ નથી.'**
  String get plFromNone;

  /// No description provided for @plReachDay.
  ///
  /// In gu, this message translates to:
  /// **'એક દિવસ (૬૦ કિ.મી. સુધી)'**
  String get plReachDay;

  /// No description provided for @plReachWeekend.
  ///
  /// In gu, this message translates to:
  /// **'શનિ-રવિ (૧૫૦ કિ.મી. સુધી)'**
  String get plReachWeekend;

  /// No description provided for @plReachLonger.
  ///
  /// In gu, this message translates to:
  /// **'લાંબી યાત્રા'**
  String get plReachLonger;

  /// No description provided for @plCrowFlies.
  ///
  /// In gu, this message translates to:
  /// **'અંતર સીધી લીટીમાં છે; રસ્તે થોડું વધારે થશે.'**
  String get plCrowFlies;

  /// No description provided for @plRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get plRegionsTitle;

  /// No description provided for @plEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળોનાં પાનાં તૈયાર થઈ રહ્યાં છે'**
  String get plEmptyTitle;

  /// No description provided for @plEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક સ્થળ સ્રોત સાથે ચકાસીને ઉમેરાય છે. થોડા સમય પછી ફરી જુઓ.'**
  String get plEmptyBody;

  /// No description provided for @plNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ સ્થળ નથી.'**
  String get plNoMatch;

  /// No description provided for @plFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધાં'**
  String get plFilterAll;

  /// No description provided for @plFilterAnyMonth.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ પણ મહિનો'**
  String get plFilterAnyMonth;

  /// No description provided for @plGroupKind.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર પ્રમાણે'**
  String get plGroupKind;

  /// No description provided for @plGroupRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get plGroupRegion;

  /// No description provided for @plGroupName.
  ///
  /// In gu, this message translates to:
  /// **'ક થી જ્ઞ'**
  String get plGroupName;

  /// No description provided for @plSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામનું સ્થળ બાકી છે?'**
  String get plSuggestTitle;

  /// No description provided for @plSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'ધોધ, તળાવ, ડુંગર, દરિયાકાંઠો કે માતાજીનું સ્થાનક: અમને જણાવો. ચકાસીને ઉમેરીશું.'**
  String get plSuggestBody;

  /// No description provided for @plQuizTitle.
  ///
  /// In gu, this message translates to:
  /// **'કયો જિલ્લો?'**
  String get plQuizTitle;

  /// No description provided for @plQuizBody.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ જુઓ, એનો જિલ્લો ઓળખો.'**
  String get plQuizBody;

  /// No description provided for @plQuizQuestion.
  ///
  /// In gu, this message translates to:
  /// **'{name} કયા જિલ્લામાં છે?'**
  String plQuizQuestion(String name);

  /// No description provided for @plQuizWrong.
  ///
  /// In gu, this message translates to:
  /// **'એ તો {city} જિલ્લામાં છે.'**
  String plQuizWrong(String city);

  /// No description provided for @plQuizDone.
  ///
  /// In gu, this message translates to:
  /// **'શાબાશ! તમે ગુજરાતને ઓળખો છો.'**
  String get plQuizDone;

  /// No description provided for @plKindBeach.
  ///
  /// In gu, this message translates to:
  /// **'દરિયાકાંઠા'**
  String get plKindBeach;

  /// No description provided for @plKindIsland.
  ///
  /// In gu, this message translates to:
  /// **'બેટ'**
  String get plKindIsland;

  /// No description provided for @plKindHill.
  ///
  /// In gu, this message translates to:
  /// **'ડુંગર અને ગિરિમથક'**
  String get plKindHill;

  /// No description provided for @plKindWaterfall.
  ///
  /// In gu, this message translates to:
  /// **'ધોધ'**
  String get plKindWaterfall;

  /// No description provided for @plKindLake.
  ///
  /// In gu, this message translates to:
  /// **'સરોવર અને તળાવ'**
  String get plKindLake;

  /// No description provided for @plKindDam.
  ///
  /// In gu, this message translates to:
  /// **'બંધ'**
  String get plKindDam;

  /// No description provided for @plKindWildlife.
  ///
  /// In gu, this message translates to:
  /// **'વન અને વન્યજીવ'**
  String get plKindWildlife;

  /// No description provided for @plKindBirds.
  ///
  /// In gu, this message translates to:
  /// **'પક્ષી અભયારણ્ય'**
  String get plKindBirds;

  /// No description provided for @plKindDesert.
  ///
  /// In gu, this message translates to:
  /// **'રણ'**
  String get plKindDesert;

  /// No description provided for @plKindPilgrim.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાધામ'**
  String get plKindPilgrim;

  /// No description provided for @plKindCity.
  ///
  /// In gu, this message translates to:
  /// **'શહેર'**
  String get plKindCity;

  /// No description provided for @plKindVillage.
  ///
  /// In gu, this message translates to:
  /// **'ગામડાં'**
  String get plKindVillage;

  /// No description provided for @plKindMuseum.
  ///
  /// In gu, this message translates to:
  /// **'સંગ્રહાલય'**
  String get plKindMuseum;

  /// No description provided for @plKindGarden.
  ///
  /// In gu, this message translates to:
  /// **'બાગ અને પ્રાણીસંગ્રહાલય'**
  String get plKindGarden;

  /// No description provided for @plKindLandmark.
  ///
  /// In gu, this message translates to:
  /// **'નવાં સીમાચિહ્ન'**
  String get plKindLandmark;

  /// No description provided for @plKindOther.
  ///
  /// In gu, this message translates to:
  /// **'બીજાં'**
  String get plKindOther;

  /// No description provided for @plBadgeNationalPark.
  ///
  /// In gu, this message translates to:
  /// **'નેશનલ પાર્ક'**
  String get plBadgeNationalPark;

  /// No description provided for @plBadgeNationalParkAbout.
  ///
  /// In gu, this message translates to:
  /// **'જંગલ અને વન્યજીવને ભારતમાં મળતું સૌથી ઊંચું રક્ષણ.'**
  String get plBadgeNationalParkAbout;

  /// No description provided for @plBadgeSanctuary.
  ///
  /// In gu, this message translates to:
  /// **'અભયારણ્ય'**
  String get plBadgeSanctuary;

  /// No description provided for @plBadgeSanctuaryAbout.
  ///
  /// In gu, this message translates to:
  /// **'વન્યજીવ કે પક્ષીઓ માટે રક્ષિત વિસ્તાર.'**
  String get plBadgeSanctuaryAbout;

  /// No description provided for @plBadgeRamsar.
  ///
  /// In gu, this message translates to:
  /// **'રામસર સ્થળ'**
  String get plBadgeRamsar;

  /// No description provided for @plBadgeRamsarAbout.
  ///
  /// In gu, this message translates to:
  /// **'૧૯૭૧ના રામસર કરાર હેઠળ આંતરરાષ્ટ્રીય મહત્ત્વની ભીની ભૂમિ.'**
  String get plBadgeRamsarAbout;

  /// No description provided for @plBadgeBlueFlag.
  ///
  /// In gu, this message translates to:
  /// **'બ્લૂ ફ્લેગ'**
  String get plBadgeBlueFlag;

  /// No description provided for @plBadgeBlueFlagAbout.
  ///
  /// In gu, this message translates to:
  /// **'ચોખ્ખા અને સલામત દરિયાકાંઠાને મળતું આંતરરાષ્ટ્રીય પ્રમાણપત્ર.'**
  String get plBadgeBlueFlagAbout;

  /// No description provided for @plBadgeJyotirlinga.
  ///
  /// In gu, this message translates to:
  /// **'જ્યોતિર્લિંગ'**
  String get plBadgeJyotirlinga;

  /// No description provided for @plBadgeJyotirlingaAbout.
  ///
  /// In gu, this message translates to:
  /// **'શિવનાં બાર જ્યોતિર્લિંગમાંનું એક.'**
  String get plBadgeJyotirlingaAbout;

  /// No description provided for @plBadgeShaktiPeeth.
  ///
  /// In gu, this message translates to:
  /// **'શક્તિપીઠ'**
  String get plBadgeShaktiPeeth;

  /// No description provided for @plBadgeShaktiPeethAbout.
  ///
  /// In gu, this message translates to:
  /// **'માતાજીનું પીઠ; પરંપરા કહે છે કે અહીં સતીના દેહનો અંશ પડ્યો.'**
  String get plBadgeShaktiPeethAbout;

  /// No description provided for @plBadgeCharDham.
  ///
  /// In gu, this message translates to:
  /// **'ચાર ધામ'**
  String get plBadgeCharDham;

  /// No description provided for @plBadgeCharDhamAbout.
  ///
  /// In gu, this message translates to:
  /// **'બદ્રીનાથ, દ્વારકા, પુરી અને રામેશ્વરમ: ચાર પવિત્ર ધામમાંનું એક.'**
  String get plBadgeCharDhamAbout;

  /// No description provided for @plBadgeConservationReserve.
  ///
  /// In gu, this message translates to:
  /// **'સંરક્ષિત અનામત'**
  String get plBadgeConservationReserve;

  /// No description provided for @plBadgeConservationReserveAbout.
  ///
  /// In gu, this message translates to:
  /// **'સરકારે વન્યજીવ માટે સાચવેલી જમીન.'**
  String get plBadgeConservationReserveAbout;

  /// No description provided for @plMonth1.
  ///
  /// In gu, this message translates to:
  /// **'જાન્યુ'**
  String get plMonth1;

  /// No description provided for @plMonth2.
  ///
  /// In gu, this message translates to:
  /// **'ફેબ્રુ'**
  String get plMonth2;

  /// No description provided for @plMonth3.
  ///
  /// In gu, this message translates to:
  /// **'માર્ચ'**
  String get plMonth3;

  /// No description provided for @plMonth4.
  ///
  /// In gu, this message translates to:
  /// **'એપ્રિલ'**
  String get plMonth4;

  /// No description provided for @plMonth5.
  ///
  /// In gu, this message translates to:
  /// **'મે'**
  String get plMonth5;

  /// No description provided for @plMonth6.
  ///
  /// In gu, this message translates to:
  /// **'જૂન'**
  String get plMonth6;

  /// No description provided for @plMonth7.
  ///
  /// In gu, this message translates to:
  /// **'જુલાઈ'**
  String get plMonth7;

  /// No description provided for @plMonth8.
  ///
  /// In gu, this message translates to:
  /// **'ઑગ'**
  String get plMonth8;

  /// No description provided for @plMonth9.
  ///
  /// In gu, this message translates to:
  /// **'સપ્ટે'**
  String get plMonth9;

  /// No description provided for @plMonth10.
  ///
  /// In gu, this message translates to:
  /// **'ઑક્ટો'**
  String get plMonth10;

  /// No description provided for @plMonth11.
  ///
  /// In gu, this message translates to:
  /// **'નવે'**
  String get plMonth11;

  /// No description provided for @plMonth12.
  ///
  /// In gu, this message translates to:
  /// **'ડિસે'**
  String get plMonth12;

  /// No description provided for @plFactsTitle.
  ///
  /// In gu, this message translates to:
  /// **'એક નજરે'**
  String get plFactsTitle;

  /// No description provided for @plFactKind.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર'**
  String get plFactKind;

  /// No description provided for @plFactCity.
  ///
  /// In gu, this message translates to:
  /// **'ગામ / શહેર'**
  String get plFactCity;

  /// No description provided for @plFactDistrict.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લો'**
  String get plFactDistrict;

  /// No description provided for @plFactRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get plFactRegion;

  /// No description provided for @plFactHeight.
  ///
  /// In gu, this message translates to:
  /// **'ઊંચાઈ'**
  String get plFactHeight;

  /// No description provided for @plFactArea.
  ///
  /// In gu, this message translates to:
  /// **'વિસ્તાર'**
  String get plFactArea;

  /// No description provided for @plMetres.
  ///
  /// In gu, this message translates to:
  /// **'દરિયાની સપાટીથી {n} મીટર'**
  String plMetres(String n);

  /// No description provided for @plSqKm.
  ///
  /// In gu, this message translates to:
  /// **'{n} ચો. કિ.મી.'**
  String plSqKm(String n);

  /// No description provided for @plBestMonths.
  ///
  /// In gu, this message translates to:
  /// **'જવાનો સારો સમય'**
  String get plBestMonths;

  /// No description provided for @plBestNowYes.
  ///
  /// In gu, this message translates to:
  /// **'અત્યારે જવાનો સારો સમય છે'**
  String get plBestNowYes;

  /// No description provided for @plBestMonthsSaid.
  ///
  /// In gu, this message translates to:
  /// **'જવાનો સારો સમય: {months}'**
  String plBestMonthsSaid(String months);

  /// No description provided for @plThingsTitle.
  ///
  /// In gu, this message translates to:
  /// **'શું કરવું, શું જોવું'**
  String get plThingsTitle;

  /// No description provided for @plReachTitle.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે પહોંચવું'**
  String get plReachTitle;

  /// No description provided for @plNearby.
  ///
  /// In gu, this message translates to:
  /// **'નજીકનાં સ્થળ'**
  String get plNearby;

  /// No description provided for @plNearbyHeritage.
  ///
  /// In gu, this message translates to:
  /// **'નજીકનો વારસો'**
  String get plNearbyHeritage;

  /// No description provided for @plSameKind.
  ///
  /// In gu, this message translates to:
  /// **'આવાં બીજાં સ્થળ'**
  String get plSameKind;

  /// No description provided for @psHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'લોકવાર્તા અને લોકો'**
  String get psHeroTitle;

  /// No description provided for @psHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'ઝવેરચંદ મેઘાણીએ ગામડે ગામડે ફરીને ભેગી કરેલી વાતો, આખી ને આખી અને એમના જ શબ્દોમાં; અને ગુજરાતને ઘડનારા લોકો.'**
  String get psHeroBody;

  /// No description provided for @psStatTales.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} વાતો} =1{1 વાત} other{{n} વાતો}}'**
  String psStatTales(int n);

  /// No description provided for @psStatPeople.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{{n} વ્યક્તિ} =1{1 વ્યક્તિ} other{{n} વ્યક્તિ}}'**
  String psStatPeople(int n);

  /// No description provided for @psSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'વાર્તા કે વ્યક્તિનું નામ શોધો'**
  String get psSearchHint;

  /// No description provided for @psAllTales.
  ///
  /// In gu, this message translates to:
  /// **'બધી વાતો'**
  String get psAllTales;

  /// No description provided for @psAllPeople.
  ///
  /// In gu, this message translates to:
  /// **'બધા લોકો'**
  String get psAllPeople;

  /// No description provided for @psEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'વાતો અને લોકોનાં પાનાં તૈયાર થઈ રહ્યાં છે'**
  String get psEmptyTitle;

  /// No description provided for @psEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક વાત મૂળ પુસ્તક સાથે અને દરેક વ્યક્તિ સ્રોત સાથે ચકાસીને ઉમેરાય છે. થોડા સમય પછી ફરી જુઓ.'**
  String get psEmptyBody;

  /// No description provided for @psContinueTitle.
  ///
  /// In gu, this message translates to:
  /// **'વાંચવાનું ચાલુ રાખો'**
  String get psContinueTitle;

  /// No description provided for @psPercentRead.
  ///
  /// In gu, this message translates to:
  /// **'{p}% વાંચ્યું'**
  String psPercentRead(int p);

  /// No description provided for @psTaleOfDayTitle.
  ///
  /// In gu, this message translates to:
  /// **'આજની વાત'**
  String get psTaleOfDayTitle;

  /// No description provided for @psTaleOfDayBody.
  ///
  /// In gu, this message translates to:
  /// **'રોજ એક નવી વાત, મેઘાણીની પોથીમાંથી.'**
  String get psTaleOfDayBody;

  /// No description provided for @psRead.
  ///
  /// In gu, this message translates to:
  /// **'વાંચો'**
  String get psRead;

  /// No description provided for @psReadAgain.
  ///
  /// In gu, this message translates to:
  /// **'ફરી વાંચો'**
  String get psReadAgain;

  /// No description provided for @psMinutes.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 મિનિટ} other{{n} મિનિટ}}'**
  String psMinutes(int n);

  /// No description provided for @psBooksTitle.
  ///
  /// In gu, this message translates to:
  /// **'વાતોના ભંડાર'**
  String get psBooksTitle;

  /// No description provided for @psBooksBody.
  ///
  /// In gu, this message translates to:
  /// **'પોથી ખોલો: અંદરની દરેક વાત, પુસ્તકના પોતાના ક્રમમાં.'**
  String get psBooksBody;

  /// No description provided for @psBookTales.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 વાત} other{{n} વાતો}}'**
  String psBookTales(int n);

  /// No description provided for @psShortTitle.
  ///
  /// In gu, this message translates to:
  /// **'ટૂંકી વાતો'**
  String get psShortTitle;

  /// No description provided for @psShortBody.
  ///
  /// In gu, this message translates to:
  /// **'પાંચ મિનિટ કે એથી ઓછામાં પૂરી થાય એવી.'**
  String get psShortBody;

  /// No description provided for @psFinishedTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમે વાંચેલી'**
  String get psFinishedTitle;

  /// No description provided for @psFinishedCount.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 વાત પૂરી વાંચી} other{{n} વાતો પૂરી વાંચી}}'**
  String psFinishedCount(int n);

  /// No description provided for @psPeopleTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતના લોકો'**
  String get psPeopleTitle;

  /// No description provided for @psPeopleBody.
  ///
  /// In gu, this message translates to:
  /// **'રાજા અને સંત, વીર અને વૈજ્ઞાનિક: જેમનાં નામ ગુજરાત હજી યાદ કરે છે.'**
  String get psPeopleBody;

  /// No description provided for @psPersonOfDayTitle.
  ///
  /// In gu, this message translates to:
  /// **'આજનું વ્યક્તિત્વ'**
  String get psPersonOfDayTitle;

  /// No description provided for @psRolesTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોના માટે યાદ કરીએ?'**
  String get psRolesTitle;

  /// No description provided for @psRoleFreedom.
  ///
  /// In gu, this message translates to:
  /// **'આઝાદીની લડત'**
  String get psRoleFreedom;

  /// No description provided for @psRoleLeader.
  ///
  /// In gu, this message translates to:
  /// **'જાહેર જીવન'**
  String get psRoleLeader;

  /// No description provided for @psRoleSaint.
  ///
  /// In gu, this message translates to:
  /// **'સંત અને ભક્ત'**
  String get psRoleSaint;

  /// No description provided for @psRoleRuler.
  ///
  /// In gu, this message translates to:
  /// **'રાજા અને રાણી'**
  String get psRoleRuler;

  /// No description provided for @psRoleHero.
  ///
  /// In gu, this message translates to:
  /// **'લોકવીર'**
  String get psRoleHero;

  /// No description provided for @psRoleReformer.
  ///
  /// In gu, this message translates to:
  /// **'સમાજસેવા'**
  String get psRoleReformer;

  /// No description provided for @psRoleScience.
  ///
  /// In gu, this message translates to:
  /// **'વિજ્ઞાન'**
  String get psRoleScience;

  /// No description provided for @psRoleBusiness.
  ///
  /// In gu, this message translates to:
  /// **'વેપાર અને ઉદ્યોગ'**
  String get psRoleBusiness;

  /// No description provided for @psRoleArts.
  ///
  /// In gu, this message translates to:
  /// **'ચિત્ર અને નૃત્ય'**
  String get psRoleArts;

  /// No description provided for @psRoleMusic.
  ///
  /// In gu, this message translates to:
  /// **'સંગીત'**
  String get psRoleMusic;

  /// No description provided for @psRoleFilm.
  ///
  /// In gu, this message translates to:
  /// **'ફિલ્મ અને રંગભૂમિ'**
  String get psRoleFilm;

  /// No description provided for @psRoleSports.
  ///
  /// In gu, this message translates to:
  /// **'રમત'**
  String get psRoleSports;

  /// No description provided for @psRoleWriter.
  ///
  /// In gu, this message translates to:
  /// **'સાહિત્ય'**
  String get psRoleWriter;

  /// No description provided for @psAgesTitle.
  ///
  /// In gu, this message translates to:
  /// **'સદીએ સદીએ'**
  String get psAgesTitle;

  /// No description provided for @psAgesBody.
  ///
  /// In gu, this message translates to:
  /// **'મણકો દબાવો: એ સદીમાં જન્મેલા લોકો દેખાશે.'**
  String get psAgesBody;

  /// No description provided for @psCentury.
  ///
  /// In gu, this message translates to:
  /// **'{n}મી સદી'**
  String psCentury(String n);

  /// No description provided for @psRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get psRegionsTitle;

  /// No description provided for @psLegendBadge.
  ///
  /// In gu, this message translates to:
  /// **'લોકકથાનું પાત્ર'**
  String get psLegendBadge;

  /// No description provided for @psSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ વાત કે વ્યક્તિ બાકી છે?'**
  String get psSuggestTitle;

  /// No description provided for @psSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામની જૂની વાત કે ભુલાયેલા વીર વિશે જણાવો. મૂળ સ્રોત સાથે ચકાસીને ઉમેરીશું.'**
  String get psSuggestBody;

  /// No description provided for @psQuizTitle.
  ///
  /// In gu, this message translates to:
  /// **'હું કોણ?'**
  String get psQuizTitle;

  /// No description provided for @psQuizBody.
  ///
  /// In gu, this message translates to:
  /// **'સંકેતો વાંચો ને નામ ઓળખો.'**
  String get psQuizBody;

  /// No description provided for @psClueBorn.
  ///
  /// In gu, this message translates to:
  /// **'જન્મ: {year}'**
  String psClueBorn(String year);

  /// No description provided for @psClueBornIn.
  ///
  /// In gu, this message translates to:
  /// **'જન્મસ્થળ: {place}'**
  String psClueBornIn(String place);

  /// No description provided for @psClueRoles.
  ///
  /// In gu, this message translates to:
  /// **'યાદ કરીએ: {roles}'**
  String psClueRoles(String roles);

  /// No description provided for @psQuizRight.
  ///
  /// In gu, this message translates to:
  /// **'સાચું!'**
  String get psQuizRight;

  /// No description provided for @psQuizWrong.
  ///
  /// In gu, this message translates to:
  /// **'આ તો {name} હતા.'**
  String psQuizWrong(String name);

  /// No description provided for @psQuizScore.
  ///
  /// In gu, this message translates to:
  /// **'{score} / {total} સાચા'**
  String psQuizScore(int score, int total);

  /// No description provided for @psQuizNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get psQuizNext;

  /// No description provided for @psQuizAgain.
  ///
  /// In gu, this message translates to:
  /// **'ફરી રમો'**
  String get psQuizAgain;

  /// No description provided for @psQuizOpen.
  ///
  /// In gu, this message translates to:
  /// **'એમના વિશે વાંચો'**
  String get psQuizOpen;

  /// No description provided for @psTalesSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'વાતનું નામ શોધો'**
  String get psTalesSearchHint;

  /// No description provided for @psPeopleSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'નામ કે ગામ શોધો'**
  String get psPeopleSearchHint;

  /// No description provided for @psFilterAllBooks.
  ///
  /// In gu, this message translates to:
  /// **'બધી પોથી'**
  String get psFilterAllBooks;

  /// No description provided for @psFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધા'**
  String get psFilterAll;

  /// No description provided for @psSortBook.
  ///
  /// In gu, this message translates to:
  /// **'પોથીના ક્રમે'**
  String get psSortBook;

  /// No description provided for @psSortShort.
  ///
  /// In gu, this message translates to:
  /// **'ટૂંકી પહેલી'**
  String get psSortShort;

  /// No description provided for @psUnreadOnly.
  ///
  /// In gu, this message translates to:
  /// **'ન વાંચેલી'**
  String get psUnreadOnly;

  /// No description provided for @psNoTaleMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ વાત નથી.'**
  String get psNoTaleMatch;

  /// No description provided for @psNoPersonMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ વ્યક્તિ નથી.'**
  String get psNoPersonMatch;

  /// No description provided for @psFinishedMark.
  ///
  /// In gu, this message translates to:
  /// **'વાંચી'**
  String get psFinishedMark;

  /// No description provided for @psReaderOriginal.
  ///
  /// In gu, this message translates to:
  /// **'આ વાત મૂળ ગુજરાતીમાં છે, ઝવેરચંદ મેઘાણીના પોતાના શબ્દોમાં: એક પણ શબ્દ બદલ્યો કે ટૂંકાવ્યો નથી.'**
  String get psReaderOriginal;

  /// No description provided for @psReaderOriginalEn.
  ///
  /// In gu, this message translates to:
  /// **'અંગ્રેજી અનુવાદ નથી, કારણ કે અનુવાદમાં મૂળ શબ્દો બદલાઈ જાય.'**
  String get psReaderOriginalEn;

  /// No description provided for @psReaderSource.
  ///
  /// In gu, this message translates to:
  /// **'લખાણ: ગુજરાતી વિકિસ્રોત. મેઘાણીનું અવસાન ૧૯૪૭માં થયું, એટલે આ પુસ્તકો હવે સૌનાં છે (કૉપીરાઈટ-મુક્ત).'**
  String get psReaderSource;

  /// No description provided for @psReaderOpenSource.
  ///
  /// In gu, this message translates to:
  /// **'મૂળ પાનું જુઓ'**
  String get psReaderOpenSource;

  /// No description provided for @psReaderChapters.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકરણો'**
  String get psReaderChapters;

  /// No description provided for @psReaderChapterN.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકરણ {n}'**
  String psReaderChapterN(int n);

  /// No description provided for @psReaderBigger.
  ///
  /// In gu, this message translates to:
  /// **'અક્ષર મોટા'**
  String get psReaderBigger;

  /// No description provided for @psReaderSmaller.
  ///
  /// In gu, this message translates to:
  /// **'અક્ષર નાના'**
  String get psReaderSmaller;

  /// No description provided for @psReaderNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળની વાત'**
  String get psReaderNext;

  /// No description provided for @psReaderPrevious.
  ///
  /// In gu, this message translates to:
  /// **'પાછલી વાત'**
  String get psReaderPrevious;

  /// No description provided for @psReaderEnd.
  ///
  /// In gu, this message translates to:
  /// **'વાત પૂરી'**
  String get psReaderEnd;

  /// No description provided for @psReaderPeople.
  ///
  /// In gu, this message translates to:
  /// **'આ વાતના લોકો'**
  String get psReaderPeople;

  /// No description provided for @psReaderBook.
  ///
  /// In gu, this message translates to:
  /// **'આ પોથીમાંથી'**
  String get psReaderBook;

  /// No description provided for @psReaderMarkUnread.
  ///
  /// In gu, this message translates to:
  /// **'ફરી શરૂથી'**
  String get psReaderMarkUnread;

  /// No description provided for @psFactBorn.
  ///
  /// In gu, this message translates to:
  /// **'જન્મ'**
  String get psFactBorn;

  /// No description provided for @psFactDied.
  ///
  /// In gu, this message translates to:
  /// **'અવસાન'**
  String get psFactDied;

  /// No description provided for @psFactBirthplace.
  ///
  /// In gu, this message translates to:
  /// **'જન્મસ્થળ'**
  String get psFactBirthplace;

  /// No description provided for @psFactRoles.
  ///
  /// In gu, this message translates to:
  /// **'યાદ કરીએ'**
  String get psFactRoles;

  /// No description provided for @psFactRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get psFactRegion;

  /// No description provided for @psFactLived.
  ///
  /// In gu, this message translates to:
  /// **'{n} વર્ષ'**
  String psFactLived(int n);

  /// No description provided for @psFactLife.
  ///
  /// In gu, this message translates to:
  /// **'આયુષ્ય'**
  String get psFactLife;

  /// No description provided for @psFactBookBy.
  ///
  /// In gu, this message translates to:
  /// **'ભેગી કરનાર'**
  String get psFactBookBy;

  /// No description provided for @psFactBookYear.
  ///
  /// In gu, this message translates to:
  /// **'પ્રથમ આવૃત્તિ'**
  String get psFactBookYear;

  /// No description provided for @psFactBookParts.
  ///
  /// In gu, this message translates to:
  /// **'ભાગ'**
  String get psFactBookParts;

  /// No description provided for @psFactBookTales.
  ///
  /// In gu, this message translates to:
  /// **'વાતો'**
  String get psFactBookTales;

  /// No description provided for @psFactBookTime.
  ///
  /// In gu, this message translates to:
  /// **'વાંચવાનો સમય'**
  String get psFactBookTime;

  /// No description provided for @psHours.
  ///
  /// In gu, this message translates to:
  /// **'આશરે {n} કલાક'**
  String psHours(String n);

  /// No description provided for @psWorksTitle.
  ///
  /// In gu, this message translates to:
  /// **'શું કર્યું'**
  String get psWorksTitle;

  /// No description provided for @psFactsTitle.
  ///
  /// In gu, this message translates to:
  /// **'જાણવા જેવું'**
  String get psFactsTitle;

  /// No description provided for @psLegendsTitle.
  ///
  /// In gu, this message translates to:
  /// **'લોકમુખે ચાલતી વાતો'**
  String get psLegendsTitle;

  /// No description provided for @psLegendsNote.
  ///
  /// In gu, this message translates to:
  /// **'આ લોકકથા છે, ઇતિહાસ નહીં.'**
  String get psLegendsNote;

  /// No description provided for @psLegendNote.
  ///
  /// In gu, this message translates to:
  /// **'આ પાત્રના જીવન વિશે જે જાણીએ છીએ એ લોકપરંપરામાંથી આવે છે.'**
  String get psLegendNote;

  /// No description provided for @psTalesAbout.
  ///
  /// In gu, this message translates to:
  /// **'એમની વાતો'**
  String get psTalesAbout;

  /// No description provided for @psBookTalesTitle.
  ///
  /// In gu, this message translates to:
  /// **'અંદરની વાતો'**
  String get psBookTalesTitle;

  /// No description provided for @psSeeAlso.
  ///
  /// In gu, this message translates to:
  /// **'વધુ જુઓ'**
  String get psSeeAlso;

  /// No description provided for @psSameRole.
  ///
  /// In gu, this message translates to:
  /// **'આ જ ક્ષેત્રના બીજા લોકો'**
  String get psSameRole;

  /// No description provided for @lpKindWeave.
  ///
  /// In gu, this message translates to:
  /// **'વણાટ'**
  String get lpKindWeave;

  /// No description provided for @lpKindEmbroidery.
  ///
  /// In gu, this message translates to:
  /// **'ભરતકામ'**
  String get lpKindEmbroidery;

  /// No description provided for @lpKindPrint.
  ///
  /// In gu, this message translates to:
  /// **'રંગાટ અને છાપકામ'**
  String get lpKindPrint;

  /// No description provided for @lpKindPainting.
  ///
  /// In gu, this message translates to:
  /// **'ચિત્રકળા'**
  String get lpKindPainting;

  /// No description provided for @lpKindWood.
  ///
  /// In gu, this message translates to:
  /// **'લાકડાનું કામ'**
  String get lpKindWood;

  /// No description provided for @lpKindStone.
  ///
  /// In gu, this message translates to:
  /// **'પથ્થર અને રત્ન'**
  String get lpKindStone;

  /// No description provided for @lpKindMetal.
  ///
  /// In gu, this message translates to:
  /// **'ધાતુકામ'**
  String get lpKindMetal;

  /// No description provided for @lpKindClay.
  ///
  /// In gu, this message translates to:
  /// **'માટીકામ'**
  String get lpKindClay;

  /// No description provided for @lpKindBeads.
  ///
  /// In gu, this message translates to:
  /// **'મોતીકામ'**
  String get lpKindBeads;

  /// No description provided for @lpKindLeather.
  ///
  /// In gu, this message translates to:
  /// **'ચર્મકામ'**
  String get lpKindLeather;

  /// No description provided for @lpKindPaper.
  ///
  /// In gu, this message translates to:
  /// **'કાગળ અને પતંગ'**
  String get lpKindPaper;

  /// No description provided for @lpKindFarm.
  ///
  /// In gu, this message translates to:
  /// **'ખેતીની પેદાશ'**
  String get lpKindFarm;

  /// No description provided for @lpKindSpice.
  ///
  /// In gu, this message translates to:
  /// **'મસાલા અને બીજ'**
  String get lpKindSpice;

  /// No description provided for @lpKindNatural.
  ///
  /// In gu, this message translates to:
  /// **'કુદરતી પેદાશ'**
  String get lpKindNatural;

  /// No description provided for @lpKindIndustry.
  ///
  /// In gu, this message translates to:
  /// **'ઉદ્યોગ'**
  String get lpKindIndustry;

  /// No description provided for @lpAll.
  ///
  /// In gu, this message translates to:
  /// **'બધી વસ્તુઓ'**
  String get lpAll;

  /// No description provided for @lpHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની હાટ'**
  String get lpHeroTitle;

  /// No description provided for @lpHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'પટોળાં, બાંધણી, અજરખ, કેસર કેરી અને ઘણું બધું: ગુજરાતના ગામે ગામ અને શહેરે શહેરની ઓળખ બનેલી વસ્તુઓ, કોણ બનાવે, કેવી રીતે બને અને સાચી કેવી રીતે ઓળખાય.'**
  String get lpHeroBody;

  /// No description provided for @lpSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તુ, ગામ કે કારીગર શોધો'**
  String get lpSearchHint;

  /// No description provided for @lpEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'સ્થાનિક વસ્તુઓનાં પાનાં તૈયાર થઈ રહ્યાં છે'**
  String get lpEmptyTitle;

  /// No description provided for @lpEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'ચકાસણી પછી અહીં ગુજરાતની ઓળખ સમી વસ્તુઓ દેખાશે.'**
  String get lpEmptyBody;

  /// No description provided for @lpGiTitle.
  ///
  /// In gu, this message translates to:
  /// **'GI ગૌરવ'**
  String get lpGiTitle;

  /// No description provided for @lpGiBody.
  ///
  /// In gu, this message translates to:
  /// **'ભૌગોલિક સંકેત (GI) મળેલી વસ્તુઓ: આ નામ ફક્ત તેના પોતાના પ્રદેશમાં બનેલી કે ઊગેલી વસ્તુ જ વાપરી શકે.'**
  String get lpGiBody;

  /// No description provided for @lpGiSince.
  ///
  /// In gu, this message translates to:
  /// **'GI {year}થી'**
  String lpGiSince(String year);

  /// No description provided for @lpDayTitle.
  ///
  /// In gu, this message translates to:
  /// **'આજની હાટમાંથી'**
  String get lpDayTitle;

  /// No description provided for @lpReadMore.
  ///
  /// In gu, this message translates to:
  /// **'વધુ વાંચો'**
  String get lpReadMore;

  /// No description provided for @lpAnother.
  ///
  /// In gu, this message translates to:
  /// **'બીજું'**
  String get lpAnother;

  /// No description provided for @lpKindsTitle.
  ///
  /// In gu, this message translates to:
  /// **'શું બને છે'**
  String get lpKindsTitle;

  /// No description provided for @lpKindsBody.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર પ્રમાણે જુઓ.'**
  String get lpKindsBody;

  /// No description provided for @lpRegionsTitle.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ પ્રમાણે'**
  String get lpRegionsTitle;

  /// No description provided for @lpRegionsBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક પ્રદેશની પોતાની ઓળખ.'**
  String get lpRegionsBody;

  /// No description provided for @lpSeasonBody.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિને મળતી ખેતીની પેદાશ.'**
  String get lpSeasonBody;

  /// No description provided for @lpSpotTitle.
  ///
  /// In gu, this message translates to:
  /// **'સાચું કેવી રીતે ઓળખવું'**
  String get lpSpotTitle;

  /// No description provided for @lpSpotBody.
  ///
  /// In gu, this message translates to:
  /// **'ખરીદતાં પહેલાં આટલું જુઓ.'**
  String get lpSpotBody;

  /// No description provided for @lpTastesTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઘરે લઈ જવાના સ્વાદ'**
  String get lpTastesTitle;

  /// No description provided for @lpTastesBody.
  ///
  /// In gu, this message translates to:
  /// **'ટકી રહે તેવી વાનગીઓ, ભેટ આપવા માટે.'**
  String get lpTastesBody;

  /// No description provided for @lpQuizTitle.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાંની વસ્તુ?'**
  String get lpQuizTitle;

  /// No description provided for @lpQuizBody.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તુ જુઓ અને તે ક્યાં બને છે તે ઓળખો.'**
  String get lpQuizBody;

  /// No description provided for @lpQuizDone.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની હાટ હવે તમારી જાણીતી છે!'**
  String get lpQuizDone;

  /// No description provided for @lpSuggestTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ વસ્તુ રહી ગઈ છે?'**
  String get lpSuggestTitle;

  /// No description provided for @lpSuggestBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ગામ કે શહેરની ખાસ વસ્તુ વિશે અમને જણાવો. ચકાસણી પછી ઉમેરીશું.'**
  String get lpSuggestBody;

  /// No description provided for @lpOnlyGi.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત GI'**
  String get lpOnlyGi;

  /// No description provided for @lpNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ વસ્તુ નથી'**
  String get lpNoMatch;

  /// No description provided for @lpFactKind.
  ///
  /// In gu, this message translates to:
  /// **'પ્રકાર'**
  String get lpFactKind;

  /// No description provided for @lpFactGi.
  ///
  /// In gu, this message translates to:
  /// **'ભૌગોલિક સંકેત'**
  String get lpFactGi;

  /// No description provided for @lpFactHolder.
  ///
  /// In gu, this message translates to:
  /// **'GI કોની પાસે'**
  String get lpFactHolder;

  /// No description provided for @lpFactTown.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાં બને છે'**
  String get lpFactTown;

  /// No description provided for @lpFactDistrict.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લો'**
  String get lpFactDistrict;

  /// No description provided for @lpFactMakers.
  ///
  /// In gu, this message translates to:
  /// **'કોણ બનાવે છે'**
  String get lpFactMakers;

  /// No description provided for @lpFactSince.
  ///
  /// In gu, this message translates to:
  /// **'કેટલું જૂનું'**
  String get lpFactSince;

  /// No description provided for @lpFactSeason.
  ///
  /// In gu, this message translates to:
  /// **'ઋતુ'**
  String get lpFactSeason;

  /// No description provided for @lpMaterials.
  ///
  /// In gu, this message translates to:
  /// **'શેમાંથી બને છે'**
  String get lpMaterials;

  /// No description provided for @lpSteps.
  ///
  /// In gu, this message translates to:
  /// **'કેવી રીતે બને છે'**
  String get lpSteps;

  /// No description provided for @lpUses.
  ///
  /// In gu, this message translates to:
  /// **'ઉપયોગ'**
  String get lpUses;

  /// No description provided for @lpBuy.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાંથી લેવું કે જોવું'**
  String get lpBuy;

  /// No description provided for @lpLinks.
  ///
  /// In gu, this message translates to:
  /// **'આની સાથે જોડાયેલું'**
  String get lpLinks;

  /// No description provided for @lpSameRegion.
  ///
  /// In gu, this message translates to:
  /// **'આ જ પ્રદેશની બીજી વસ્તુઓ'**
  String get lpSameRegion;

  /// No description provided for @lpSameKind.
  ///
  /// In gu, this message translates to:
  /// **'આ જ પ્રકારની બીજી વસ્તુઓ'**
  String get lpSameKind;

  /// No description provided for @lpGiNumber.
  ///
  /// In gu, this message translates to:
  /// **'GI નં. {number}'**
  String lpGiNumber(String number);

  /// No description provided for @lpSeasonTitle.
  ///
  /// In gu, this message translates to:
  /// **'{month}માં મળે'**
  String lpSeasonTitle(String month);

  /// No description provided for @lpQuizQuestion.
  ///
  /// In gu, this message translates to:
  /// **'{name} ક્યાં બને છે?'**
  String lpQuizQuestion(String name);

  /// No description provided for @lpStatProducts.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, other{{count} વસ્તુઓ}}'**
  String lpStatProducts(int count);

  /// No description provided for @lpStatGi.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, other{{count} GI}}'**
  String lpStatGi(int count);

  /// No description provided for @shopTitle.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજાર'**
  String get shopTitle;

  /// No description provided for @shopHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરો પાસેથી સીધું'**
  String get shopHeroTitle;

  /// No description provided for @shopHeroBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક વસ્તુ ગુજરાતના કોઈ કારીગરે હાથે બનાવી છે. કિંમત તેમણે નક્કી કરી છે અને પૈસા સીધા તેમને જાય છે.'**
  String get shopHeroBody;

  /// No description provided for @shopEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'હજી કોઈ કારીગર વેચાણ માટે જોડાયા નથી'**
  String get shopEmptyTitle;

  /// No description provided for @shopEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરો એક પછી એક જોડાઈ રહ્યા છે. ત્યાં સુધી તેમની કળા વિશે વાંચો.'**
  String get shopEmptyBody;

  /// No description provided for @shopSeeCrafts.
  ///
  /// In gu, this message translates to:
  /// **'સ્થાનિક વસ્તુઓ જુઓ'**
  String get shopSeeCrafts;

  /// No description provided for @shopSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તુ, કારીગર કે ગામ શોધો'**
  String get shopSearchHint;

  /// No description provided for @shopNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ શોધમાં કંઈ મળ્યું નહીં'**
  String get shopNoMatch;

  /// No description provided for @shopAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું'**
  String get shopAll;

  /// No description provided for @shopFreeShipping.
  ///
  /// In gu, this message translates to:
  /// **'મફત ડિલિવરી'**
  String get shopFreeShipping;

  /// No description provided for @shopShipping.
  ///
  /// In gu, this message translates to:
  /// **'ડિલિવરી'**
  String get shopShipping;

  /// No description provided for @shopItemsTotal.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તુઓ'**
  String get shopItemsTotal;

  /// No description provided for @shopTotal.
  ///
  /// In gu, this message translates to:
  /// **'કુલ'**
  String get shopTotal;

  /// No description provided for @shopAddToCart.
  ///
  /// In gu, this message translates to:
  /// **'કાર્ટમાં ઉમેરો'**
  String get shopAddToCart;

  /// No description provided for @shopGoToCart.
  ///
  /// In gu, this message translates to:
  /// **'કાર્ટ જુઓ'**
  String get shopGoToCart;

  /// No description provided for @shopBuyNow.
  ///
  /// In gu, this message translates to:
  /// **'હમણાં ખરીદો'**
  String get shopBuyNow;

  /// No description provided for @shopAdded.
  ///
  /// In gu, this message translates to:
  /// **'કાર્ટમાં ઉમેર્યું'**
  String get shopAdded;

  /// No description provided for @shopSoldOut.
  ///
  /// In gu, this message translates to:
  /// **'વેચાઈ ગયું'**
  String get shopSoldOut;

  /// No description provided for @shopNotForSale.
  ///
  /// In gu, this message translates to:
  /// **'હમણાં વેચાણમાં નથી'**
  String get shopNotForSale;

  /// No description provided for @shopOnlyLeft.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત {count} બાકી'**
  String shopOnlyLeft(String count);

  /// No description provided for @shopInStock.
  ///
  /// In gu, this message translates to:
  /// **'સ્ટોકમાં છે'**
  String get shopInStock;

  /// No description provided for @shopMadeToOrder.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર પર બને છે'**
  String get shopMadeToOrder;

  /// No description provided for @shopQty.
  ///
  /// In gu, this message translates to:
  /// **'સંખ્યા'**
  String get shopQty;

  /// No description provided for @shopLess.
  ///
  /// In gu, this message translates to:
  /// **'એક ઓછું'**
  String get shopLess;

  /// No description provided for @shopMore.
  ///
  /// In gu, this message translates to:
  /// **'એક વધુ'**
  String get shopMore;

  /// No description provided for @shopBy.
  ///
  /// In gu, this message translates to:
  /// **'{name} દ્વારા'**
  String shopBy(String name);

  /// No description provided for @shopCartTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારું કાર્ટ'**
  String get shopCartTitle;

  /// No description provided for @shopCartTooltip.
  ///
  /// In gu, this message translates to:
  /// **'કાર્ટ'**
  String get shopCartTooltip;

  /// No description provided for @shopCartEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'કાર્ટ ખાલી છે'**
  String get shopCartEmptyTitle;

  /// No description provided for @shopCartEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજારમાં કારીગરોની વસ્તુઓ જુઓ.'**
  String get shopCartEmptyBody;

  /// No description provided for @shopBrowse.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજાર જુઓ'**
  String get shopBrowse;

  /// No description provided for @shopFromMaker.
  ///
  /// In gu, this message translates to:
  /// **'{name} પાસેથી'**
  String shopFromMaker(String name);

  /// No description provided for @shopOneOrderEach.
  ///
  /// In gu, this message translates to:
  /// **'દરેક કારીગરનો ઓર્ડર અલગ બને છે, અને પૈસા સીધા તેમને જાય છે.'**
  String get shopOneOrderEach;

  /// No description provided for @shopCheckoutMaker.
  ///
  /// In gu, this message translates to:
  /// **'આ ઓર્ડર આગળ વધારો'**
  String get shopCheckoutMaker;

  /// No description provided for @shopRemove.
  ///
  /// In gu, this message translates to:
  /// **'કાઢી નાખો'**
  String get shopRemove;

  /// No description provided for @shopProblemTooMany.
  ///
  /// In gu, this message translates to:
  /// **'એક ઓર્ડરમાં વધુમાં વધુ {count} જુદી વસ્તુઓ હોઈ શકે.'**
  String shopProblemTooMany(String count);

  /// No description provided for @shopProblemUnavailable.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ વસ્તુ હવે મળતી નથી. તેને કાઢી નાખો.'**
  String get shopProblemUnavailable;

  /// No description provided for @shopProblemStock.
  ///
  /// In gu, this message translates to:
  /// **'એટલો સ્ટોક નથી. સંખ્યા ઓછી કરો.'**
  String get shopProblemStock;

  /// No description provided for @shopProblemClosed.
  ///
  /// In gu, this message translates to:
  /// **'આ કારીગર હમણાં ઓર્ડર લેતા નથી.'**
  String get shopProblemClosed;

  /// No description provided for @shopMissingItems.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, other{{count} વસ્તુ હવે મળતી નથી}}'**
  String shopMissingItems(int count);

  /// No description provided for @shopCheckoutTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર કરો'**
  String get shopCheckoutTitle;

  /// No description provided for @shopStepAddress.
  ///
  /// In gu, this message translates to:
  /// **'સરનામું'**
  String get shopStepAddress;

  /// No description provided for @shopStepPayment.
  ///
  /// In gu, this message translates to:
  /// **'ચુકવણી'**
  String get shopStepPayment;

  /// No description provided for @shopStepReview.
  ///
  /// In gu, this message translates to:
  /// **'ખાતરી'**
  String get shopStepReview;

  /// No description provided for @shopSignInTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર માટે સાઇન ઇન કરો'**
  String get shopSignInTitle;

  /// No description provided for @shopSignInBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારા ઓર્ડર અને તેની સ્થિતિ તમારા ખાતામાં સચવાય છે.'**
  String get shopSignInBody;

  /// No description provided for @shopSignIn.
  ///
  /// In gu, this message translates to:
  /// **'સાઇન ઇન કરો'**
  String get shopSignIn;

  /// No description provided for @shopAddAddress.
  ///
  /// In gu, this message translates to:
  /// **'નવું સરનામું ઉમેરો'**
  String get shopAddAddress;

  /// No description provided for @shopAddressName.
  ///
  /// In gu, this message translates to:
  /// **'પૂરું નામ'**
  String get shopAddressName;

  /// No description provided for @shopAddressPhone.
  ///
  /// In gu, this message translates to:
  /// **'મોબાઇલ નંબર'**
  String get shopAddressPhone;

  /// No description provided for @shopAddressLine1.
  ///
  /// In gu, this message translates to:
  /// **'ઘર નંબર, શેરી, વિસ્તાર'**
  String get shopAddressLine1;

  /// No description provided for @shopAddressLine2.
  ///
  /// In gu, this message translates to:
  /// **'સીમાચિહ્ન (ન હોય તો ખાલી)'**
  String get shopAddressLine2;

  /// No description provided for @shopAddressCity.
  ///
  /// In gu, this message translates to:
  /// **'ગામ કે શહેર'**
  String get shopAddressCity;

  /// No description provided for @shopAddressDistrict.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લો (ન હોય તો ખાલી)'**
  String get shopAddressDistrict;

  /// No description provided for @shopAddressState.
  ///
  /// In gu, this message translates to:
  /// **'રાજ્ય'**
  String get shopAddressState;

  /// No description provided for @shopAddressPin.
  ///
  /// In gu, this message translates to:
  /// **'પિન કોડ'**
  String get shopAddressPin;

  /// No description provided for @shopAddressSave.
  ///
  /// In gu, this message translates to:
  /// **'સરનામું સાચવો'**
  String get shopAddressSave;

  /// No description provided for @shopAddressBad.
  ///
  /// In gu, this message translates to:
  /// **'નામ, ૧૦ અંકનો મોબાઇલ નંબર, સરનામું, ગામ કે શહેર અને ૬ અંકનો પિન કોડ ભરો.'**
  String get shopAddressBad;

  /// No description provided for @shopAddressHint.
  ///
  /// In gu, this message translates to:
  /// **'સરનામાં ફક્ત આ ફોનમાં રહે છે. ઓર્ડર સાથે ફક્ત પસંદ કરેલું સરનામું કારીગરને જાય છે.'**
  String get shopAddressHint;

  /// No description provided for @shopEdit.
  ///
  /// In gu, this message translates to:
  /// **'બદલો'**
  String get shopEdit;

  /// No description provided for @shopPayUpi.
  ///
  /// In gu, this message translates to:
  /// **'UPIથી કારીગરને સીધું'**
  String get shopPayUpi;

  /// No description provided for @shopPayUpiBody.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર પછી તમારી UPI એપ (GPay, PhonePe, Paytm, BHIM) ખુલશે.'**
  String get shopPayUpiBody;

  /// No description provided for @shopPayCod.
  ///
  /// In gu, this message translates to:
  /// **'ડિલિવરી વખતે રોકડ'**
  String get shopPayCod;

  /// No description provided for @shopPayCodBody.
  ///
  /// In gu, this message translates to:
  /// **'પાર્સલ મળે ત્યારે ચૂકવો.'**
  String get shopPayCodBody;

  /// No description provided for @shopPayCard.
  ///
  /// In gu, this message translates to:
  /// **'કાર્ડ અને નેટબેન્કિંગ'**
  String get shopPayCard;

  /// No description provided for @shopPayCardSoon.
  ///
  /// In gu, this message translates to:
  /// **'ટૂંક સમયમાં'**
  String get shopPayCardSoon;

  /// No description provided for @shopPayNone.
  ///
  /// In gu, this message translates to:
  /// **'આ કારીગર માટે હજી ચુકવણીની કોઈ રીત નથી.'**
  String get shopPayNone;

  /// No description provided for @shopNote.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર માટે નોંધ'**
  String get shopNote;

  /// No description provided for @shopNoteHint.
  ///
  /// In gu, this message translates to:
  /// **'માપ, રંગ, ભેટનો સંદેશ…'**
  String get shopNoteHint;

  /// No description provided for @shopPlaceOrder.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર કરો · {total}'**
  String shopPlaceOrder(String total);

  /// No description provided for @shopPlacing.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર થઈ રહ્યો છે…'**
  String get shopPlacing;

  /// No description provided for @shopPlaceFailed.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર થઈ શક્યો નહીં. કિંમત કે સ્ટોક બદલાયો હોય; કાર્ટ ફરી જુઓ.'**
  String get shopPlaceFailed;

  /// No description provided for @shopNext.
  ///
  /// In gu, this message translates to:
  /// **'આગળ'**
  String get shopNext;

  /// No description provided for @shopTerms.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર કરીને તમે કારીગર પાસેથી સીધું ખરીદો છો. ગુજરાત સફર ફક્ત તમને જોડે છે.'**
  String get shopTerms;

  /// No description provided for @shopOrdersTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારા ઓર્ડર'**
  String get shopOrdersTitle;

  /// No description provided for @shopOrdersEmptyTitle.
  ///
  /// In gu, this message translates to:
  /// **'હજી કોઈ ઓર્ડર નથી'**
  String get shopOrdersEmptyTitle;

  /// No description provided for @shopOrdersEmptyBody.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર પાસેથી કંઈ ખરીદશો ત્યારે તે અહીં દેખાશે.'**
  String get shopOrdersEmptyBody;

  /// No description provided for @shopOrderTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર {id}'**
  String shopOrderTitle(String id);

  /// No description provided for @shopOrderPlacedTitle.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર થઈ ગયો!'**
  String get shopOrderPlacedTitle;

  /// No description provided for @shopOrderPlacedBody.
  ///
  /// In gu, this message translates to:
  /// **'{name}ને તમારો ઓર્ડર મળ્યો છે. દરેક પગલું અહીં દેખાશે.'**
  String shopOrderPlacedBody(String name);

  /// No description provided for @shopStatusPlaced.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર થયો'**
  String get shopStatusPlaced;

  /// No description provided for @shopStatusConfirmed.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરે સ્વીકાર્યો'**
  String get shopStatusConfirmed;

  /// No description provided for @shopStatusPacked.
  ///
  /// In gu, this message translates to:
  /// **'પેક થયો'**
  String get shopStatusPacked;

  /// No description provided for @shopStatusShipped.
  ///
  /// In gu, this message translates to:
  /// **'રવાના થયો'**
  String get shopStatusShipped;

  /// No description provided for @shopStatusDelivered.
  ///
  /// In gu, this message translates to:
  /// **'મળી ગયો'**
  String get shopStatusDelivered;

  /// No description provided for @shopStatusCancelled.
  ///
  /// In gu, this message translates to:
  /// **'રદ થયો'**
  String get shopStatusCancelled;

  /// No description provided for @shopPaymentPending.
  ///
  /// In gu, this message translates to:
  /// **'ચુકવણી બાકી'**
  String get shopPaymentPending;

  /// No description provided for @shopPaymentClaimed.
  ///
  /// In gu, this message translates to:
  /// **'ચુકવણી ચકાસાય છે'**
  String get shopPaymentClaimed;

  /// No description provided for @shopPaymentPaid.
  ///
  /// In gu, this message translates to:
  /// **'ચૂકવાઈ ગયું'**
  String get shopPaymentPaid;

  /// No description provided for @shopPaymentRefunded.
  ///
  /// In gu, this message translates to:
  /// **'પૈસા પાછા આપ્યા'**
  String get shopPaymentRefunded;

  /// No description provided for @shopPaymentCodDue.
  ///
  /// In gu, this message translates to:
  /// **'પાર્સલ મળે ત્યારે ચૂકવવાનું'**
  String get shopPaymentCodDue;

  /// No description provided for @shopPayNowTitle.
  ///
  /// In gu, this message translates to:
  /// **'{amount} ચૂકવો'**
  String shopPayNowTitle(String amount);

  /// No description provided for @shopPayNowBody.
  ///
  /// In gu, this message translates to:
  /// **'પૈસા સીધા {name}ના UPI ખાતામાં જશે. ચૂકવ્યા પછી UPI રેફરન્સ નંબર (UTR) અહીં લખો.'**
  String shopPayNowBody(String name);

  /// No description provided for @shopOpenUpi.
  ///
  /// In gu, this message translates to:
  /// **'UPI એપ ખોલો'**
  String get shopOpenUpi;

  /// No description provided for @shopCopyUpi.
  ///
  /// In gu, this message translates to:
  /// **'UPI ID કૉપિ કરો'**
  String get shopCopyUpi;

  /// No description provided for @shopCopied.
  ///
  /// In gu, this message translates to:
  /// **'કૉપિ થયું'**
  String get shopCopied;

  /// No description provided for @shopNoUpiApp.
  ///
  /// In gu, this message translates to:
  /// **'આ ફોનમાં UPI એપ ન મળી. UPI ID કૉપિ કરીને કોઈ પણ UPI એપથી ચૂકવો.'**
  String get shopNoUpiApp;

  /// No description provided for @shopUpiMissing.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરનું UPI ID મળ્યું નહીં. તેમનો સંપર્ક કરો.'**
  String get shopUpiMissing;

  /// No description provided for @shopUtr.
  ///
  /// In gu, this message translates to:
  /// **'UPI રેફરન્સ નંબર (UTR)'**
  String get shopUtr;

  /// No description provided for @shopUtrHint.
  ///
  /// In gu, this message translates to:
  /// **'ચુકવણીની વિગતમાં ૧૨ અંકનો નંબર'**
  String get shopUtrHint;

  /// No description provided for @shopUtrBad.
  ///
  /// In gu, this message translates to:
  /// **'૬ થી ૩૦ અક્ષર કે અંક લખો.'**
  String get shopUtrBad;

  /// No description provided for @shopIPaid.
  ///
  /// In gu, this message translates to:
  /// **'મેં ચૂકવી દીધું'**
  String get shopIPaid;

  /// No description provided for @shopClaimedBody.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર કે ટીમ ચુકવણી ચકાસશે, પછી ઓર્ડર આગળ વધશે.'**
  String get shopClaimedBody;

  /// No description provided for @shopCancel.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર રદ કરો'**
  String get shopCancel;

  /// No description provided for @shopCancelAsk.
  ///
  /// In gu, this message translates to:
  /// **'આ ઓર્ડર રદ કરવો છે?'**
  String get shopCancelAsk;

  /// No description provided for @shopCancelYes.
  ///
  /// In gu, this message translates to:
  /// **'હા, રદ કરો'**
  String get shopCancelYes;

  /// No description provided for @shopCancelNo.
  ///
  /// In gu, this message translates to:
  /// **'ના'**
  String get shopCancelNo;

  /// No description provided for @shopCancelPaidNote.
  ///
  /// In gu, this message translates to:
  /// **'UPIથી ચૂકવી દીધું હોય તો પૈસા પાછા મેળવવા કારીગરનો સંપર્ક કરો.'**
  String get shopCancelPaidNote;

  /// No description provided for @shopActionFailed.
  ///
  /// In gu, this message translates to:
  /// **'થઈ શક્યું નહીં. ફરી પ્રયાસ કરો.'**
  String get shopActionFailed;

  /// No description provided for @shopDeliverTo.
  ///
  /// In gu, this message translates to:
  /// **'મોકલવાનું સરનામું'**
  String get shopDeliverTo;

  /// No description provided for @shopTrackingTitle.
  ///
  /// In gu, this message translates to:
  /// **'પાર્સલ ક્યાં છે'**
  String get shopTrackingTitle;

  /// No description provided for @shopMakerNote.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરની નોંધ'**
  String get shopMakerNote;

  /// No description provided for @shopYourNote.
  ///
  /// In gu, this message translates to:
  /// **'તમારી નોંધ'**
  String get shopYourNote;

  /// No description provided for @shopPlacedOn.
  ///
  /// In gu, this message translates to:
  /// **'{date}એ ઓર્ડર કર્યો'**
  String shopPlacedOn(String date);

  /// No description provided for @shopPieces.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, other{{count} વસ્તુ}}'**
  String shopPieces(int count);

  /// No description provided for @shopMethodUpi.
  ///
  /// In gu, this message translates to:
  /// **'UPI'**
  String get shopMethodUpi;

  /// No description provided for @shopMethodCod.
  ///
  /// In gu, this message translates to:
  /// **'ડિલિવરી વખતે રોકડ'**
  String get shopMethodCod;

  /// No description provided for @shopSafeTitle.
  ///
  /// In gu, this message translates to:
  /// **'ભરોસાની ખરીદી'**
  String get shopSafeTitle;

  /// No description provided for @shopSafe1.
  ///
  /// In gu, this message translates to:
  /// **'કિંમત કારીગરે નક્કી કરી છે; વચ્ચે કોઈ નથી.'**
  String get shopSafe1;

  /// No description provided for @shopSafe2.
  ///
  /// In gu, this message translates to:
  /// **'દરેક કારીગરની ઓળખ ટીમે ચકાસી છે.'**
  String get shopSafe2;

  /// No description provided for @shopSafe3.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડરનું દરેક પગલું અહીં જુઓ.'**
  String get shopSafe3;

  /// No description provided for @shopMeetTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરને મળો'**
  String get shopMeetTitle;

  /// No description provided for @shopMeetMakersTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરોને મળો'**
  String get shopMeetMakersTitle;

  /// No description provided for @shopBuyFromTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરો પાસેથી ખરીદો'**
  String get shopBuyFromTitle;

  /// No description provided for @shopBuyFromBody.
  ///
  /// In gu, this message translates to:
  /// **'આ કળાના કારીગરોની વસ્તુઓ, તેમણે નક્કી કરેલી કિંમતે.'**
  String get shopBuyFromBody;

  /// No description provided for @shopNoSellersFor.
  ///
  /// In gu, this message translates to:
  /// **'આ કળાના કોઈ કારીગર હજી વેચાણ માટે જોડાયા નથી. કોઈને ઓળખો છો? અમને જણાવો.'**
  String get shopNoSellersFor;

  /// No description provided for @shopSuggestMaker.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર સૂચવો'**
  String get shopSuggestMaker;

  /// No description provided for @shopVisits.
  ///
  /// In gu, this message translates to:
  /// **'વર્કશોપ પર મળવા જઈ શકાય'**
  String get shopVisits;

  /// No description provided for @shopTakesOrders.
  ///
  /// In gu, this message translates to:
  /// **'ઓર્ડર લે છે'**
  String get shopTakesOrders;

  /// No description provided for @shopShipsIndia.
  ///
  /// In gu, this message translates to:
  /// **'આખા ભારતમાં મોકલે છે'**
  String get shopShipsIndia;

  /// No description provided for @shopCod.
  ///
  /// In gu, this message translates to:
  /// **'ડિલિવરી વખતે રોકડ ચાલે'**
  String get shopCod;

  /// No description provided for @shopWorkshop.
  ///
  /// In gu, this message translates to:
  /// **'વર્કશોપનું સરનામું'**
  String get shopWorkshop;

  /// No description provided for @shopDirections.
  ///
  /// In gu, this message translates to:
  /// **'રસ્તો બતાવો'**
  String get shopDirections;

  /// No description provided for @shopSeeMaker.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરનું પાનું'**
  String get shopSeeMaker;

  /// No description provided for @shopGenerations.
  ///
  /// In gu, this message translates to:
  /// **'{count} પેઢીથી'**
  String shopGenerations(String count);

  /// No description provided for @shopYearsActive.
  ///
  /// In gu, this message translates to:
  /// **'{count} વર્ષથી'**
  String shopYearsActive(String count);

  /// No description provided for @shopLanguages.
  ///
  /// In gu, this message translates to:
  /// **'બોલે છે: {langs}'**
  String shopLanguages(String langs);

  /// No description provided for @shopMoreFromMaker.
  ///
  /// In gu, this message translates to:
  /// **'આ કારીગરની બીજી વસ્તુઓ'**
  String get shopMoreFromMaker;

  /// No description provided for @shopContactHint.
  ///
  /// In gu, this message translates to:
  /// **'મળવા જતાં પહેલાં ફોન કે સંદેશાથી સમય નક્કી કરો.'**
  String get shopContactHint;

  /// No description provided for @savedChestTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારો પટારો'**
  String get savedChestTitle;

  /// No description provided for @savedChestBody.
  ///
  /// In gu, this message translates to:
  /// **'ગમેલી પરંપરા, જગ્યા, વાનગી, કારીગર અને વાર્તા, બધું એક જ પટારામાં.'**
  String get savedChestBody;

  /// No description provided for @savedSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'સાચવેલામાં શોધો'**
  String get savedSearchHint;

  /// No description provided for @savedFilterAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું'**
  String get savedFilterAll;

  /// No description provided for @savedSortNewest.
  ///
  /// In gu, this message translates to:
  /// **'નવું પહેલાં'**
  String get savedSortNewest;

  /// No description provided for @savedSortName.
  ///
  /// In gu, this message translates to:
  /// **'નામ પ્રમાણે'**
  String get savedSortName;

  /// No description provided for @savedShare.
  ///
  /// In gu, this message translates to:
  /// **'યાદી મોકલો'**
  String get savedShare;

  /// No description provided for @savedShareSubject.
  ///
  /// In gu, this message translates to:
  /// **'મારી ગુજરાત યાદી'**
  String get savedShareSubject;

  /// No description provided for @savedShareIntro.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફરમાં મેં સાચવેલું:'**
  String get savedShareIntro;

  /// No description provided for @savedMine.
  ///
  /// In gu, this message translates to:
  /// **'મારું બીજું બધું'**
  String get savedMine;

  /// No description provided for @savedNoMatch.
  ///
  /// In gu, this message translates to:
  /// **'આ શોધમાં કંઈ મળ્યું નહીં'**
  String get savedNoMatch;

  /// No description provided for @savedOn.
  ///
  /// In gu, this message translates to:
  /// **'{date}એ સાચવ્યું'**
  String savedOn(String date);

  /// No description provided for @savedExplore.
  ///
  /// In gu, this message translates to:
  /// **'શોધ શરૂ કરો'**
  String get savedExplore;

  /// No description provided for @savedSwipeHint.
  ///
  /// In gu, this message translates to:
  /// **'કાઢવા માટે ડાબે સરકાવો'**
  String get savedSwipeHint;

  /// No description provided for @savedKindsCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, other{{count} પ્રકાર}}'**
  String savedKindsCount(int count);

  /// No description provided for @shopBarFrom.
  ///
  /// In gu, this message translates to:
  /// **'₹{price}થી'**
  String shopBarFrom(String price);

  /// No description provided for @shopBarMakers.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =1{૧ કારીગર વેચે છે} other{{count} કારીગરો વેચે છે}}'**
  String shopBarMakers(int count);

  /// No description provided for @shopBarNotYet.
  ///
  /// In gu, this message translates to:
  /// **'હજી વેચાણમાં નથી'**
  String get shopBarNotYet;

  /// No description provided for @shopBarNotYetBody.
  ///
  /// In gu, this message translates to:
  /// **'કહો કે તમારે જોઈએ છે, અમે કારીગર શોધીશું.'**
  String get shopBarNotYetBody;

  /// No description provided for @shopWantIt.
  ///
  /// In gu, this message translates to:
  /// **'મારે ખરીદવું છે'**
  String get shopWantIt;

  /// No description provided for @shopIMakeIt.
  ///
  /// In gu, this message translates to:
  /// **'હું આ બનાવું છું'**
  String get shopIMakeIt;

  /// No description provided for @shopWantText.
  ///
  /// In gu, this message translates to:
  /// **'મારે {name} ખરીદવું છે. કોઈ કારીગર એપમાં વેચે તો મને ગમશે.'**
  String shopWantText(String name);

  /// No description provided for @shopMakeText.
  ///
  /// In gu, this message translates to:
  /// **'હું {name} બનાવું છું અને ગુજરાત સફરમાં વેચવા માંગું છું. મારું નામ અને ગામ:'**
  String shopMakeText(String name);

  /// No description provided for @shopChooseTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર પસંદ કરો'**
  String get shopChooseTitle;

  /// No description provided for @shopChooseBody.
  ///
  /// In gu, this message translates to:
  /// **'દરેક કારીગરે પોતાની કિંમત નક્કી કરી છે.'**
  String get shopChooseBody;

  /// No description provided for @shopSellHereTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમે કારીગર છો?'**
  String get shopSellHereTitle;

  /// No description provided for @shopSellHereBody.
  ///
  /// In gu, this message translates to:
  /// **'તમારી વસ્તુ અહીં વેચો. કિંમત તમે નક્કી કરો, પૈસા સીધા તમને મળે, કોઈ કમિશન નહીં.'**
  String get shopSellHereBody;

  /// No description provided for @shopSellHere.
  ///
  /// In gu, this message translates to:
  /// **'અહીં વેચવા જોડાઓ'**
  String get shopSellHere;

  /// No description provided for @shopSellText.
  ///
  /// In gu, this message translates to:
  /// **'હું કારીગર છું અને ગુજરાત સફરમાં મારી વસ્તુ વેચવા માંગું છું. મારું નામ, ગામ અને હું શું બનાવું છું:'**
  String get shopSellText;

  /// No description provided for @bzTitle.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજાર'**
  String get bzTitle;

  /// No description provided for @bzByCraft.
  ///
  /// In gu, this message translates to:
  /// **'કળા પ્રમાણે ખરીદો'**
  String get bzByCraft;

  /// No description provided for @bzItems.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{કોઈ વસ્તુ નથી} =1{૧ વસ્તુ} other{{count} વસ્તુઓ}}'**
  String bzItems(int count);

  /// No description provided for @bzSort.
  ///
  /// In gu, this message translates to:
  /// **'ક્રમ'**
  String get bzSort;

  /// No description provided for @bzFilter.
  ///
  /// In gu, this message translates to:
  /// **'ગાળો'**
  String get bzFilter;

  /// No description provided for @bzSortRelevance.
  ///
  /// In gu, this message translates to:
  /// **'ભલામણ'**
  String get bzSortRelevance;

  /// No description provided for @bzSortLow.
  ///
  /// In gu, this message translates to:
  /// **'કિંમત: ઓછીથી વધુ'**
  String get bzSortLow;

  /// No description provided for @bzSortHigh.
  ///
  /// In gu, this message translates to:
  /// **'કિંમત: વધુથી ઓછી'**
  String get bzSortHigh;

  /// No description provided for @bzSortName.
  ///
  /// In gu, this message translates to:
  /// **'નામ પ્રમાણે'**
  String get bzSortName;

  /// No description provided for @bzPrice.
  ///
  /// In gu, this message translates to:
  /// **'કિંમત'**
  String get bzPrice;

  /// No description provided for @bzRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get bzRegion;

  /// No description provided for @bzInStock.
  ///
  /// In gu, this message translates to:
  /// **'સ્ટોકમાં હોય તે જ'**
  String get bzInStock;

  /// No description provided for @bzGiOnly.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત GI વસ્તુઓ'**
  String get bzGiOnly;

  /// No description provided for @bzApply.
  ///
  /// In gu, this message translates to:
  /// **'પરિણામ જુઓ'**
  String get bzApply;

  /// No description provided for @bzClear.
  ///
  /// In gu, this message translates to:
  /// **'બધું સાફ કરો'**
  String get bzClear;

  /// No description provided for @bzStallsTitle.
  ///
  /// In gu, this message translates to:
  /// **'હાટની દુકાનો ગોઠવાઈ રહી છે'**
  String get bzStallsTitle;

  /// No description provided for @bzStallsBody.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરો એક પછી એક જોડાઈ રહ્યા છે. દરેક વસ્તુની કિંમત તેના કારીગરે જ નક્કી કરી હશે. ત્યાં સુધી, આ વસ્તુઓ પાછળની કળા જાણો.'**
  String get bzStallsBody;

  /// No description provided for @bzKindEmpty.
  ///
  /// In gu, this message translates to:
  /// **'આ કળાની કોઈ વસ્તુ હજી વેચાણમાં નથી.'**
  String get bzKindEmpty;

  /// No description provided for @bzCraftsBehind.
  ///
  /// In gu, this message translates to:
  /// **'આ વસ્તુઓ પાછળની કળા'**
  String get bzCraftsBehind;

  /// No description provided for @bzPromise1.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરની પોતાની કિંમત'**
  String get bzPromise1;

  /// No description provided for @bzPromise2.
  ///
  /// In gu, this message translates to:
  /// **'સીધું કારીગરને UPI'**
  String get bzPromise2;

  /// No description provided for @bzPromise3.
  ///
  /// In gu, this message translates to:
  /// **'ઘરે પૈસા આપવાની સગવડ'**
  String get bzPromise3;

  /// No description provided for @bzPromise4.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ કમિશન નહીં'**
  String get bzPromise4;

  /// No description provided for @bzSeeAll.
  ///
  /// In gu, this message translates to:
  /// **'બધું જુઓ'**
  String get bzSeeAll;

  /// No description provided for @bzOnCraftTitle.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજારમાં'**
  String get bzOnCraftTitle;

  /// No description provided for @bzOnCraftSome.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =1{આ કળાની ૧ વસ્તુ વેચાણમાં છે} other{આ કળાની {count} વસ્તુઓ વેચાણમાં છે}}'**
  String bzOnCraftSome(int count);

  /// No description provided for @bzOnCraftNone.
  ///
  /// In gu, this message translates to:
  /// **'આ કળાના કારીગરોની વસ્તુઓ જોડાશે ત્યારે હાટ બજારમાં મળશે.'**
  String get bzOnCraftNone;

  /// No description provided for @bzOpen.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજાર ખોલો'**
  String get bzOpen;

  /// No description provided for @bzElsewhere.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરની દુકાને'**
  String get bzElsewhere;

  /// No description provided for @bzElsewhereNote.
  ///
  /// In gu, this message translates to:
  /// **'એપમાં હજી વેચાણ નથી. કારીગરની પોતાની દુકાનેથી ખરીદો.'**
  String get bzElsewhereNote;

  /// No description provided for @bzOpenShop.
  ///
  /// In gu, this message translates to:
  /// **'દુકાનેથી ખરીદો'**
  String get bzOpenShop;

  /// No description provided for @bzOpenFailed.
  ///
  /// In gu, this message translates to:
  /// **'દુકાનનું પાનું ખૂલ્યું નહીં.'**
  String get bzOpenFailed;

  /// No description provided for @regionFigDistricts.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લા'**
  String get regionFigDistricts;

  /// No description provided for @regionFigArea.
  ///
  /// In gu, this message translates to:
  /// **'ચો. કિ.મી. જમીન'**
  String get regionFigArea;

  /// No description provided for @regionFigPeople.
  ///
  /// In gu, this message translates to:
  /// **'લોકો (૨૦૧૧)'**
  String get regionFigPeople;

  /// No description provided for @regionGroupingTitle.
  ///
  /// In gu, this message translates to:
  /// **'કયા જિલ્લા'**
  String get regionGroupingTitle;

  /// No description provided for @regionMapTitle.
  ///
  /// In gu, this message translates to:
  /// **'નકશા પર જિલ્લાનાં મુખ્ય મથક'**
  String get regionMapTitle;

  /// No description provided for @regionMapHint.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લો જોવા ટપકું દબાવો.'**
  String get regionMapHint;

  /// No description provided for @regionLandTitle.
  ///
  /// In gu, this message translates to:
  /// **'ધરતી'**
  String get regionLandTitle;

  /// No description provided for @regionRiversTitle.
  ///
  /// In gu, this message translates to:
  /// **'નદીઓ'**
  String get regionRiversTitle;

  /// No description provided for @regionNatureTitle.
  ///
  /// In gu, this message translates to:
  /// **'વન્યજીવન અને સંરક્ષિત વિસ્તાર'**
  String get regionNatureTitle;

  /// No description provided for @regionHistoryTitle.
  ///
  /// In gu, this message translates to:
  /// **'યુગોની સફર'**
  String get regionHistoryTitle;

  /// No description provided for @regionSpeechTitle.
  ///
  /// In gu, this message translates to:
  /// **'ભાષા અને બોલી'**
  String get regionSpeechTitle;

  /// No description provided for @regionDistrictsTitle.
  ///
  /// In gu, this message translates to:
  /// **'જિલ્લા'**
  String get regionDistrictsTitle;

  /// No description provided for @regionDistrictHq.
  ///
  /// In gu, this message translates to:
  /// **'મુખ્ય મથક: {hq}'**
  String regionDistrictHq(String hq);

  /// No description provided for @regionDistrictFormed.
  ///
  /// In gu, this message translates to:
  /// **'રચના: {date}'**
  String regionDistrictFormed(String date);

  /// No description provided for @regionDistrictArea.
  ///
  /// In gu, this message translates to:
  /// **'વિસ્તાર: {area} ચો. કિ.મી.'**
  String regionDistrictArea(String area);

  /// No description provided for @regionDistrictPeople.
  ///
  /// In gu, this message translates to:
  /// **'વસ્તી: {people} (૨૦૧૧ની વસ્તી ગણતરી)'**
  String regionDistrictPeople(String people);

  /// No description provided for @regionCensusNote.
  ///
  /// In gu, this message translates to:
  /// **'વિસ્તાર અને વસ્તી ૨૦૧૧ની વસ્તી ગણતરીના છે, જે છેલ્લી સંપૂર્ણ ગણતરી છે. જેમાંથી પછી નવો જિલ્લો બન્યો તેવા જિલ્લાના આંકડા બતાવ્યા નથી, કારણ કે સ્ત્રોતો તેમનું જૂનું, મોટું કદ જ આપે છે.'**
  String get regionCensusNote;

  /// No description provided for @regionInAppTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફરમાં {region}'**
  String regionInAppTitle(String region);

  /// No description provided for @regionShelfPeople.
  ///
  /// In gu, this message translates to:
  /// **'વ્યક્તિઓ'**
  String get regionShelfPeople;

  /// No description provided for @regionShelfCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =1{1} other{{count}}}'**
  String regionShelfCount(int count);

  /// No description provided for @regionFactsTitle.
  ///
  /// In gu, this message translates to:
  /// **'શું તમે જાણો છો?'**
  String get regionFactsTitle;

  /// No description provided for @yatraTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા'**
  String get yatraTitle;

  /// No description provided for @yatraSubtitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતમાં ક્યાં જવું તે નક્કી કરો, અને તમારી મુસાફરી સાચવો.'**
  String get yatraSubtitle;

  /// No description provided for @yatraPrivacy.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાઓ, જવાની યાદી, મુલાકાતો અને ડાયરી આ ફોનમાં રહે છે. સાઇન ઇન કરશો તો તેનો બેકઅપ પણ લેવાશે (ફોટા ફોનમાં જ રહે છે).'**
  String get yatraPrivacy;

  /// No description provided for @yatraPrivacyBackedUp.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાઓ, જવાની યાદી, મુલાકાતો અને ડાયરીની નોંધોનો તમારા ખાતામાં બેકઅપ લેવાય છે. ડાયરીના ફોટા ફક્ત આ ફોનમાં રહે છે.'**
  String get yatraPrivacyBackedUp;

  /// No description provided for @yatraStartTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારી પહેલી યાત્રા ગોઠવો'**
  String get yatraStartTitle;

  /// No description provided for @yatraNoDate.
  ///
  /// In gu, this message translates to:
  /// **'તમારી આગલી યાત્રાની તારીખ નક્કી નથી'**
  String get yatraNoDate;

  /// No description provided for @yatraStartBody.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ પ્રમાણે સ્થળો ગોઠવો, નીચેની તૈયાર યાત્રામાંથી એક પસંદ કરો, અથવા જ્યાં જવું છે તે સ્થળો યાદીમાં રાખો.'**
  String get yatraStartBody;

  /// No description provided for @yatraBrowsePlaces.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળો જુઓ'**
  String get yatraBrowsePlaces;

  /// No description provided for @yatraNextTrip.
  ///
  /// In gu, this message translates to:
  /// **'આગલી યાત્રા'**
  String get yatraNextTrip;

  /// No description provided for @yatraMyTrips.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =1{મારી યાત્રા} other{મારી યાત્રાઓ ({count})}}'**
  String yatraMyTrips(int count);

  /// No description provided for @yatraAllTrips.
  ///
  /// In gu, this message translates to:
  /// **'બધી યાત્રાઓ'**
  String get yatraAllTrips;

  /// No description provided for @yatraThisMonth.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિને ગુજરાતમાં'**
  String get yatraThisMonth;

  /// No description provided for @yatraAllFestivals.
  ///
  /// In gu, this message translates to:
  /// **'બધા તહેવાર'**
  String get yatraAllFestivals;

  /// No description provided for @yatraThisMonthNote.
  ///
  /// In gu, this message translates to:
  /// **'આ મહિને અને આવતા મહિને આવતા મેળા અને તહેવાર. તિથિ પ્રમાણેના તહેવારોની તારીખ દર વર્ષે બદલાય છે.'**
  String get yatraThisMonthNote;

  /// No description provided for @yatraWishTripName.
  ///
  /// In gu, this message translates to:
  /// **'મારી જવાની યાદી'**
  String get yatraWishTripName;

  /// No description provided for @yatraWantTitle.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{જ્યાં જવું છે} other{જ્યાં જવું છે ({count})}}'**
  String yatraWantTitle(int count);

  /// No description provided for @yatraWantEmpty.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ પણ સ્થળ કે વારસાના પાના પર “જવું છે” દબાવો, તે અહીં આવશે.'**
  String get yatraWantEmpty;

  /// No description provided for @yatraWantNote.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત પછી સ્થળ પર “મારા પાસપોર્ટમાં સિક્કો” દબાવો, એટલે તે ડાયરીમાં જશે.'**
  String get yatraWantNote;

  /// No description provided for @yatraWantRemove.
  ///
  /// In gu, this message translates to:
  /// **'યાદીમાંથી કાઢો'**
  String get yatraWantRemove;

  /// No description provided for @yatraWantMakeTrip.
  ///
  /// In gu, this message translates to:
  /// **'આ યાદીમાંથી યાત્રા બનાવો'**
  String get yatraWantMakeTrip;

  /// No description provided for @yatraBeenTitle.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{જ્યાં ગયા છો} other{જ્યાં ગયા છો ({count})}}'**
  String yatraBeenTitle(int count);

  /// No description provided for @yatraBeenRegions.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {done} પ્રદેશમાં મુલાકાત'**
  String yatraBeenRegions(int done, int total);

  /// No description provided for @yatraMapNote.
  ///
  /// In gu, this message translates to:
  /// **'હાથે બનાવેલો કલાત્મક નકશો: આકાર અને સરહદો અંદાજે છે, માપસર નથી. જ્યાં તમે ગયા છો તે પ્રદેશો દોરાથી જોડાય છે. પ્રદેશ જોવા તેને દબાવો.'**
  String get yatraMapNote;

  /// No description provided for @yatraBeenEmpty.
  ///
  /// In gu, this message translates to:
  /// **'પ્રવાસમાં કોઈ સ્થળ જુઓ ત્યારે તેના પાના પર “મારા પાસપોર્ટમાં સિક્કો” દબાવો. અહીં તમારી ડાયરી બનશે: પોતાનો ફોટો અને નોંધ ઉમેરી શકશો.'**
  String get yatraBeenEmpty;

  /// No description provided for @yatraDiaryOpen.
  ///
  /// In gu, this message translates to:
  /// **'ડાયરી ખોલો'**
  String get yatraDiaryOpen;

  /// No description provided for @yatraHomeStats.
  ///
  /// In gu, this message translates to:
  /// **'{trips, plural, =0{હજી કોઈ યાત્રા નથી} =1{1 યાત્રા} other{{trips} યાત્રાઓ}} · {visits, plural, =0{હજી કોઈ મુલાકાત નથી} other{{visits} સ્થળોની મુલાકાત}}'**
  String yatraHomeStats(int trips, int visits);

  /// No description provided for @profileStatTrips.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા'**
  String get profileStatTrips;

  /// No description provided for @yatraDiaryNoPhoto.
  ///
  /// In gu, this message translates to:
  /// **'ફોટો ઉમેરાયો નહીં'**
  String get yatraDiaryNoPhoto;

  /// No description provided for @yatraDiarySaved.
  ///
  /// In gu, this message translates to:
  /// **'ડાયરીમાં સાચવ્યું'**
  String get yatraDiarySaved;

  /// No description provided for @yatraRemoveVisitTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ મુલાકાત કાઢી નાખવી?'**
  String get yatraRemoveVisitTitle;

  /// No description provided for @yatraRemoveVisitBody.
  ///
  /// In gu, this message translates to:
  /// **'આ સ્થળ “જ્યાં ગયા છો”માંથી નીકળી જશે, અને તેની નોંધ, ફોટો અને પાસપોર્ટનો સિક્કો પણ.'**
  String get yatraRemoveVisitBody;

  /// No description provided for @yatraRemoveVisit.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત કાઢો'**
  String get yatraRemoveVisit;

  /// No description provided for @yatraDiaryTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા ડાયરી'**
  String get yatraDiaryTitle;

  /// No description provided for @yatraDiaryPhotoHint.
  ///
  /// In gu, this message translates to:
  /// **'અહીં તમારો પોતાનો ફોટો ઉમેરો'**
  String get yatraDiaryPhotoHint;

  /// No description provided for @yatraDiaryGallery.
  ///
  /// In gu, this message translates to:
  /// **'ગેલેરીમાંથી'**
  String get yatraDiaryGallery;

  /// No description provided for @yatraDiaryCamera.
  ///
  /// In gu, this message translates to:
  /// **'ફોટો પાડો'**
  String get yatraDiaryCamera;

  /// No description provided for @yatraDiaryRemovePhoto.
  ///
  /// In gu, this message translates to:
  /// **'ફોટો કાઢો'**
  String get yatraDiaryRemovePhoto;

  /// No description provided for @yatraDiaryNote.
  ///
  /// In gu, this message translates to:
  /// **'મારી નોંધ'**
  String get yatraDiaryNote;

  /// No description provided for @yatraDiaryNoteHint.
  ///
  /// In gu, this message translates to:
  /// **'કોની સાથે ગયા, શું ગમ્યું, શું ખાધું…'**
  String get yatraDiaryNoteHint;

  /// No description provided for @yatraDiarySave.
  ///
  /// In gu, this message translates to:
  /// **'સાચવો'**
  String get yatraDiarySave;

  /// No description provided for @yatraDiaryOpenPlace.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળનું પાનું'**
  String get yatraDiaryOpenPlace;

  /// No description provided for @yatraDiaryPrivacy.
  ///
  /// In gu, this message translates to:
  /// **'ફોટો ફક્ત આ ફોનમાં રહે છે અને ક્યાંય મોકલાતો નથી.'**
  String get yatraDiaryPrivacy;

  /// No description provided for @yatraWantFull.
  ///
  /// In gu, this message translates to:
  /// **'યાદી ભરાઈ ગઈ છે ({count} સ્થળ). કોઈ સ્થળ કાઢીને ફરી પ્રયત્ન કરો.'**
  String yatraWantFull(int count);

  /// No description provided for @yatraWantRemoved.
  ///
  /// In gu, this message translates to:
  /// **'“જવું છે” યાદીમાંથી કાઢ્યું'**
  String get yatraWantRemoved;

  /// No description provided for @yatraWantAdded.
  ///
  /// In gu, this message translates to:
  /// **'“જવું છે” યાદીમાં ઉમેર્યું. યાત્રા ટૅબમાં જુઓ.'**
  String get yatraWantAdded;

  /// No description provided for @yatraWantOn.
  ///
  /// In gu, this message translates to:
  /// **'જવું છે ✓'**
  String get yatraWantOn;

  /// No description provided for @yatraWantMark.
  ///
  /// In gu, this message translates to:
  /// **'જવું છે'**
  String get yatraWantMark;

  /// No description provided for @passportEntryVisits.
  ///
  /// In gu, this message translates to:
  /// **'જ્યાં ગયા છો તે દરેક સ્થળનો સિક્કો'**
  String get passportEntryVisits;

  /// No description provided for @passportShareVisits.
  ///
  /// In gu, this message translates to:
  /// **'મારો ગુજરાત સફર પાસપોર્ટ: {visits} સ્થળોની મુલાકાત, 6માંથી {regions} પ્રદેશમાં. {names}'**
  String passportShareVisits(int visits, int regions, String names);

  /// No description provided for @passportEmptyVisits.
  ///
  /// In gu, this message translates to:
  /// **'પાસપોર્ટ હજી ખાલી છે. ગુજરાતમાં કોઈ સ્થળે તેના પાના પર “મારા પાસપોર્ટમાં સિક્કો” દબાવો: પહેલો સિક્કો લાગશે.'**
  String get passportEmptyVisits;

  /// No description provided for @passportPlanYatra.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા ગોઠવો'**
  String get passportPlanYatra;

  /// No description provided for @passportNoteVisits.
  ///
  /// In gu, this message translates to:
  /// **'દરેક સિક્કો એક સાચી મુલાકાત છે: ફક્ત “મેં અહીં મુલાકાત લીધી છે” દબાવેલાં સ્થળો. એપમાં પાનાં ખોલવાથી સિક્કો મળતો નથી. પ્રદેશનો વિઝા ત્યાંની પહેલી મુલાકાતના દિવસે લાગે છે.'**
  String get passportNoteVisits;

  /// No description provided for @msTenVisits.
  ///
  /// In gu, this message translates to:
  /// **'10 સ્થળોની મુલાકાત'**
  String get msTenVisits;

  /// No description provided for @msTwentyFiveVisits.
  ///
  /// In gu, this message translates to:
  /// **'25 સ્થળોની મુલાકાત'**
  String get msTwentyFiveVisits;

  /// No description provided for @msThreeVisitRegions.
  ///
  /// In gu, this message translates to:
  /// **'3 પ્રદેશમાં મુલાકાત'**
  String get msThreeVisitRegions;

  /// No description provided for @msAllVisitRegions.
  ///
  /// In gu, this message translates to:
  /// **'આખું ગુજરાત: 6 પ્રદેશમાં મુલાકાત'**
  String get msAllVisitRegions;

  /// No description provided for @checksTitle.
  ///
  /// In gu, this message translates to:
  /// **'જતાં પહેલાં'**
  String get checksTitle;

  /// No description provided for @checksWarnings.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 ચેતવણી} other{{n} ચેતવણી}}'**
  String checksWarnings(int n);

  /// No description provided for @checksAllFine.
  ///
  /// In gu, this message translates to:
  /// **'આ તારીખો માટે ચેતવવા જેવું કંઈ દેખાયું નથી.'**
  String get checksAllFine;

  /// No description provided for @checksNote.
  ///
  /// In gu, this message translates to:
  /// **'આ ચકાસણી સ્થળોનાં પાનાં, નકશા પરનાં બિંદુઓ અને તારીખો પરથી થાય છે. સમય, ફી અને નિયમો જતાં પહેલાં સત્તાવાર જગ્યાએ તપાસી લો.'**
  String get checksNote;

  /// No description provided for @checkNoDates.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાની તારીખો નક્કી કરો, તો ઋતુ, બંધ રહેવાના દિવસો અને રસ્તામાં આવતા તહેવારો પણ ચકાસી શકાશે.'**
  String get checkNoDates;

  /// No description provided for @checkClosed.
  ///
  /// In gu, this message translates to:
  /// **'{stop} દિવસ {day}એ બંધ રહેશે: દર વર્ષે {from}થી {to} સુધી બંધ રહે છે.'**
  String checkClosed(String stop, int day, String from, String to);

  /// No description provided for @checkOffSeason.
  ///
  /// In gu, this message translates to:
  /// **'{stop} જોવા માટે સારા મહિના {months} છે; દિવસ {day} તેની બહાર આવે છે.'**
  String checkOffSeason(String stop, String months, int day);

  /// No description provided for @checkLongDay.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {day}માં સીધી લીટીમાં આશરે {km} કિ.મી. થાય છે. રસ્તે અંતર વધારે હોય છે, એટલે વહેલા નીકળો અથવા દિવસ વહેંચી દો.'**
  String checkLongDay(int day, int km);

  /// No description provided for @checkLongHop.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {day}થી દિવસ {next} સુધી સીધી લીટીમાં આશરે {km} કિ.મી. છે. મુસાફરી માટે પૂરતો સમય રાખો.'**
  String checkLongHop(int day, int next, int km);

  /// No description provided for @checkPermitGir.
  ///
  /// In gu, this message translates to:
  /// **'ગીર સફારી: પરમિટ ફક્ત સત્તાવાર વેબસાઇટ પરથી લો; બુકિંગ ત્રણ મહિના અગાઉથી ખૂલે છે અને જલદી ભરાઈ જાય છે.'**
  String get checkPermitGir;

  /// No description provided for @checkPermitVelavadar.
  ///
  /// In gu, this message translates to:
  /// **'વેળાવદર: મુલાકાતની પરમિટ વન વિભાગની સત્તાવાર વેબસાઇટ પરથી લો.'**
  String get checkPermitVelavadar;

  /// No description provided for @checkPermitRann.
  ///
  /// In gu, this message translates to:
  /// **'સફેદ રણ: પ્રવેશ પરમિટ જોઈએ છે. ભારતીય નાગરિકો સત્તાવાર વેબસાઇટ પરથી ઓનલાઇન લઈ શકે છે.'**
  String get checkPermitRann;

  /// No description provided for @checkOfficialSite.
  ///
  /// In gu, this message translates to:
  /// **'સત્તાવાર વેબસાઇટ'**
  String get checkOfficialSite;

  /// No description provided for @checkLinkFailed.
  ///
  /// In gu, this message translates to:
  /// **'વેબસાઇટ ખોલી ન શકાઈ'**
  String get checkLinkFailed;

  /// No description provided for @checkHeat.
  ///
  /// In gu, this message translates to:
  /// **'એપ્રિલથી જૂન બહુ ગરમી હોય છે, ખાસ કરીને કચ્છ અને સૌરાષ્ટ્રમાં. બહારની મુલાકાતો વહેલી સવારે અને સાંજે રાખો, અને પાણી સાથે રાખો.'**
  String get checkHeat;

  /// No description provided for @checkMonsoon.
  ///
  /// In gu, this message translates to:
  /// **'જુલાઈથી સપ્ટેમ્બર ચોમાસું છે: રસ્તા લપસણા થાય છે અને દરિયો તોફાની હોય છે. જતાં પહેલાં રસ્તાની સ્થિતિ તપાસો.'**
  String get checkMonsoon;

  /// No description provided for @checkFestival.
  ///
  /// In gu, this message translates to:
  /// **'{name} તમારી તારીખોમાં આવે છે: આસપાસ ભીડ અને ભારે ટ્રાફિકની તૈયારી રાખો.'**
  String checkFestival(String name);

  /// No description provided for @checkTemples.
  ///
  /// In gu, this message translates to:
  /// **'રસ્તામાં મંદિરો છે: મર્યાદિત પહેરવેશ રાખો, અને દર્શનનો સમય જતાં પહેલાં તપાસી લો.'**
  String get checkTemples;

  /// No description provided for @tripDayKm.
  ///
  /// In gu, this message translates to:
  /// **'આશરે {km} કિ.મી.'**
  String tripDayKm(int km);

  /// No description provided for @kitTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાનો સામાન'**
  String get kitTitle;

  /// No description provided for @kitPacking.
  ///
  /// In gu, this message translates to:
  /// **'સામાન'**
  String get kitPacking;

  /// No description provided for @kitBudget.
  ///
  /// In gu, this message translates to:
  /// **'ખર્ચ'**
  String get kitBudget;

  /// No description provided for @kitBookings.
  ///
  /// In gu, this message translates to:
  /// **'બુકિંગ'**
  String get kitBookings;

  /// No description provided for @kitPackingStart.
  ///
  /// In gu, this message translates to:
  /// **'યાદી બનાવો'**
  String get kitPackingStart;

  /// No description provided for @kitBudgetStart.
  ///
  /// In gu, this message translates to:
  /// **'ખર્ચ લખો'**
  String get kitBudgetStart;

  /// No description provided for @kitBookingsStart.
  ///
  /// In gu, this message translates to:
  /// **'PNR સાચવો'**
  String get kitBookingsStart;

  /// No description provided for @kitBookingsCount.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 બુકિંગ} other{{n} બુકિંગ}}'**
  String kitBookingsCount(int n);

  /// No description provided for @kitPackedOf.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {done} સાથે લીધું'**
  String kitPackedOf(int done, int total);

  /// No description provided for @kitPackingIntro.
  ///
  /// In gu, this message translates to:
  /// **'શું સાથે લેવું તેની યાદી. તૈયાર યાદી યાત્રાના મહિના અને સ્થળો પરથી બને છે; તમે તેમાં ઉમેરી કે કાઢી શકો છો.'**
  String get kitPackingIntro;

  /// No description provided for @kitPackingReadyMade.
  ///
  /// In gu, this message translates to:
  /// **'તૈયાર યાદી ઉમેરો'**
  String get kitPackingReadyMade;

  /// No description provided for @kitPackingAddMore.
  ///
  /// In gu, this message translates to:
  /// **'યાદી ફરી તપાસો'**
  String get kitPackingAddMore;

  /// No description provided for @kitPackingWhy.
  ///
  /// In gu, this message translates to:
  /// **'તારીખો ન હોય તો દરેક ઋતુની વસ્તુઓ આવે છે. મંદિરો, જંગલ, રણ, દરિયો કે ડુંગર હોય તો તેની વસ્તુઓ પણ આવે છે.'**
  String get kitPackingWhy;

  /// No description provided for @kitPackingAddHint.
  ///
  /// In gu, this message translates to:
  /// **'બીજી વસ્તુ ઉમેરો'**
  String get kitPackingAddHint;

  /// No description provided for @kitAdd.
  ///
  /// In gu, this message translates to:
  /// **'ઉમેરો'**
  String get kitAdd;

  /// No description provided for @kitRemove.
  ///
  /// In gu, this message translates to:
  /// **'કાઢી નાખો'**
  String get kitRemove;

  /// No description provided for @kitSave.
  ///
  /// In gu, this message translates to:
  /// **'સાચવો'**
  String get kitSave;

  /// No description provided for @packIdCard.
  ///
  /// In gu, this message translates to:
  /// **'ઓળખપત્ર (અસલ)'**
  String get packIdCard;

  /// No description provided for @packCharger.
  ///
  /// In gu, this message translates to:
  /// **'ફોનનું ચાર્જર'**
  String get packCharger;

  /// No description provided for @packPowerBank.
  ///
  /// In gu, this message translates to:
  /// **'પાવર બેંક'**
  String get packPowerBank;

  /// No description provided for @packMedicines.
  ///
  /// In gu, this message translates to:
  /// **'રોજની દવાઓ અને પ્રાથમિક સારવારની કિટ'**
  String get packMedicines;

  /// No description provided for @packWater.
  ///
  /// In gu, this message translates to:
  /// **'પાણીની બોટલ'**
  String get packWater;

  /// No description provided for @packCash.
  ///
  /// In gu, this message translates to:
  /// **'થોડા રોકડા પૈસા (ગામડાંમાં કામ લાગે)'**
  String get packCash;

  /// No description provided for @packWoollens.
  ///
  /// In gu, this message translates to:
  /// **'ગરમ કપડાં: રાત્રે ઠંડી પડે છે'**
  String get packWoollens;

  /// No description provided for @packSunHat.
  ///
  /// In gu, this message translates to:
  /// **'ટોપી કે છત્રી'**
  String get packSunHat;

  /// No description provided for @packSunscreen.
  ///
  /// In gu, this message translates to:
  /// **'સનસ્ક્રીન'**
  String get packSunscreen;

  /// No description provided for @packCotton.
  ///
  /// In gu, this message translates to:
  /// **'સુતરાઉ, ઢીલાં કપડાં'**
  String get packCotton;

  /// No description provided for @packUmbrella.
  ///
  /// In gu, this message translates to:
  /// **'છત્રી કે રેઇનકોટ'**
  String get packUmbrella;

  /// No description provided for @packRainShoes.
  ///
  /// In gu, this message translates to:
  /// **'પાણીમાં ચાલે તેવાં ચંપલ'**
  String get packRainShoes;

  /// No description provided for @packTempleClothes.
  ///
  /// In gu, this message translates to:
  /// **'મંદિર માટે મર્યાદિત કપડાં'**
  String get packTempleClothes;

  /// No description provided for @packSlipOns.
  ///
  /// In gu, this message translates to:
  /// **'સહેલાઈથી કાઢી શકાય તેવાં ચંપલ'**
  String get packSlipOns;

  /// No description provided for @packBinoculars.
  ///
  /// In gu, this message translates to:
  /// **'દૂરબીન'**
  String get packBinoculars;

  /// No description provided for @packSafariPermit.
  ///
  /// In gu, this message translates to:
  /// **'સફારી પરમિટ (છાપેલી કે ફોનમાં)'**
  String get packSafariPermit;

  /// No description provided for @packEarthColours.
  ///
  /// In gu, this message translates to:
  /// **'જંગલ માટે ઝાંખા, માટી જેવા રંગનાં કપડાં'**
  String get packEarthColours;

  /// No description provided for @packSunglasses.
  ///
  /// In gu, this message translates to:
  /// **'ગોગલ્સ: સફેદ રણ આંખ આંજી દે છે'**
  String get packSunglasses;

  /// No description provided for @packLipBalm.
  ///
  /// In gu, this message translates to:
  /// **'લિપ બામ અને મોઇશ્ચરાઇઝર'**
  String get packLipBalm;

  /// No description provided for @packRannPermit.
  ///
  /// In gu, this message translates to:
  /// **'રણની પ્રવેશ પરમિટ'**
  String get packRannPermit;

  /// No description provided for @packSwimwear.
  ///
  /// In gu, this message translates to:
  /// **'દરિયા માટે બદલવાનાં કપડાં'**
  String get packSwimwear;

  /// No description provided for @packWalkingShoes.
  ///
  /// In gu, this message translates to:
  /// **'ચાલવા માટેના મજબૂત બૂટ'**
  String get packWalkingShoes;

  /// No description provided for @kitTotal.
  ///
  /// In gu, this message translates to:
  /// **'કુલ ખર્ચ'**
  String get kitTotal;

  /// No description provided for @kitPerPerson.
  ///
  /// In gu, this message translates to:
  /// **'માથાદીઠ {amount}'**
  String kitPerPerson(String amount);

  /// No description provided for @kitPerDay.
  ///
  /// In gu, this message translates to:
  /// **'રોજના {amount}'**
  String kitPerDay(String amount);

  /// No description provided for @kitPeople.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 વ્યક્તિ} other{{n} વ્યક્તિ}}'**
  String kitPeople(int n);

  /// No description provided for @kitEditPeople.
  ///
  /// In gu, this message translates to:
  /// **'સાથીઓ'**
  String get kitEditPeople;

  /// No description provided for @kitPeopleNote.
  ///
  /// In gu, this message translates to:
  /// **'દરેક ખર્ચ બધા વચ્ચે સરખે ભાગે વહેંચાય છે.'**
  String get kitPeopleNote;

  /// No description provided for @kitPeopleWarn.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત નામ જ લખો. કોઈને કાઢો તો તેમણે ચૂકવેલો ખર્ચ પહેલી વ્યક્તિના નામે જાય છે.'**
  String get kitPeopleWarn;

  /// No description provided for @kitMe.
  ///
  /// In gu, this message translates to:
  /// **'હું'**
  String get kitMe;

  /// No description provided for @kitPersonN.
  ///
  /// In gu, this message translates to:
  /// **'વ્યક્તિ {n}'**
  String kitPersonN(int n);

  /// No description provided for @kitAddPerson.
  ///
  /// In gu, this message translates to:
  /// **'વ્યક્તિ ઉમેરો'**
  String get kitAddPerson;

  /// No description provided for @kitPaid.
  ///
  /// In gu, this message translates to:
  /// **'{amount} ચૂકવ્યા'**
  String kitPaid(String amount);

  /// No description provided for @kitPaidBy.
  ///
  /// In gu, this message translates to:
  /// **'{name}એ ચૂકવ્યા'**
  String kitPaidBy(String name);

  /// No description provided for @kitSettleTitle.
  ///
  /// In gu, this message translates to:
  /// **'હિસાબ સરખો કરવા'**
  String get kitSettleTitle;

  /// No description provided for @kitSettledUp.
  ///
  /// In gu, this message translates to:
  /// **'બધાનો હિસાબ સરખો છે.'**
  String get kitSettledUp;

  /// No description provided for @kitOwes.
  ///
  /// In gu, this message translates to:
  /// **'{from} → {to}: {amount}'**
  String kitOwes(String from, String to, String amount);

  /// No description provided for @kitByKind.
  ///
  /// In gu, this message translates to:
  /// **'શેમાં ખર્ચ થયો'**
  String get kitByKind;

  /// No description provided for @kitNoSpend.
  ///
  /// In gu, this message translates to:
  /// **'હજી કોઈ ખર્ચ લખ્યો નથી. બસ, રહેવા, જમવા, ટિકિટ અને ખરીદીનો ખર્ચ અહીં લખો.'**
  String get kitNoSpend;

  /// No description provided for @kitAddSpend.
  ///
  /// In gu, this message translates to:
  /// **'ખર્ચ ઉમેરો'**
  String get kitAddSpend;

  /// No description provided for @kitEditSpend.
  ///
  /// In gu, this message translates to:
  /// **'ખર્ચ બદલો'**
  String get kitEditSpend;

  /// No description provided for @kitSpendWhat.
  ///
  /// In gu, this message translates to:
  /// **'શાનો ખર્ચ'**
  String get kitSpendWhat;

  /// No description provided for @kitSpendAmount.
  ///
  /// In gu, this message translates to:
  /// **'રકમ (રૂપિયા)'**
  String get kitSpendAmount;

  /// No description provided for @kitWhoPaid.
  ///
  /// In gu, this message translates to:
  /// **'કોણે ચૂકવ્યા'**
  String get kitWhoPaid;

  /// No description provided for @spendTravel.
  ///
  /// In gu, this message translates to:
  /// **'મુસાફરી'**
  String get spendTravel;

  /// No description provided for @spendStay.
  ///
  /// In gu, this message translates to:
  /// **'રહેવું'**
  String get spendStay;

  /// No description provided for @spendFood.
  ///
  /// In gu, this message translates to:
  /// **'જમવું'**
  String get spendFood;

  /// No description provided for @spendTickets.
  ///
  /// In gu, this message translates to:
  /// **'ટિકિટ'**
  String get spendTickets;

  /// No description provided for @spendShopping.
  ///
  /// In gu, this message translates to:
  /// **'ખરીદી'**
  String get spendShopping;

  /// No description provided for @spendOther.
  ///
  /// In gu, this message translates to:
  /// **'બીજું'**
  String get spendOther;

  /// No description provided for @kitBookingsPrivate.
  ///
  /// In gu, this message translates to:
  /// **'બુકિંગ ફક્ત આ ફોનમાં રહે છે; ખાતાના બેકઅપમાં જતાં નથી. અહીં આધાર, કાર્ડ કે બેંક નંબર ક્યારેય ન લખો.'**
  String get kitBookingsPrivate;

  /// No description provided for @kitNoBookings.
  ///
  /// In gu, this message translates to:
  /// **'બસ, ટ્રેન કે ફ્લાઇટનો PNR, હોટલ, સફારી કે પરમિટનો નંબર અહીં રાખો, જેથી રસ્તામાં તરત મળે.'**
  String get kitNoBookings;

  /// No description provided for @kitAddBooking.
  ///
  /// In gu, this message translates to:
  /// **'બુકિંગ ઉમેરો'**
  String get kitAddBooking;

  /// No description provided for @kitBookingWhat.
  ///
  /// In gu, this message translates to:
  /// **'શાનું બુકિંગ (દા.ત. અમદાવાદ → ભુજ બસ)'**
  String get kitBookingWhat;

  /// No description provided for @kitBookingRef.
  ///
  /// In gu, this message translates to:
  /// **'PNR કે બુકિંગ નંબર'**
  String get kitBookingRef;

  /// No description provided for @kitBookingRefHelp.
  ///
  /// In gu, this message translates to:
  /// **'ફક્ત બુકિંગનો નંબર. ઓળખપત્ર, કાર્ડ કે બેંકનો નંબર નહીં.'**
  String get kitBookingRefHelp;

  /// No description provided for @kitBookingIdWarn.
  ///
  /// In gu, this message translates to:
  /// **'આ ઓળખપત્ર, કાર્ડ કે બેંક નંબર જેવો લાગે છે. તે અહીં ન રાખો.'**
  String get kitBookingIdWarn;

  /// No description provided for @kitBookingNote.
  ///
  /// In gu, this message translates to:
  /// **'નોંધ (સમય, સ્થળ)'**
  String get kitBookingNote;

  /// No description provided for @kitCopyRef.
  ///
  /// In gu, this message translates to:
  /// **'નંબર કૉપિ કરો'**
  String get kitCopyRef;

  /// No description provided for @kitCopied.
  ///
  /// In gu, this message translates to:
  /// **'{ref} કૉપિ થયો'**
  String kitCopied(String ref);

  /// No description provided for @bookBus.
  ///
  /// In gu, this message translates to:
  /// **'બસ'**
  String get bookBus;

  /// No description provided for @bookTrain.
  ///
  /// In gu, this message translates to:
  /// **'ટ્રેન'**
  String get bookTrain;

  /// No description provided for @bookFlight.
  ///
  /// In gu, this message translates to:
  /// **'ફ્લાઇટ'**
  String get bookFlight;

  /// No description provided for @bookStay.
  ///
  /// In gu, this message translates to:
  /// **'રહેવાનું'**
  String get bookStay;

  /// No description provided for @bookSafari.
  ///
  /// In gu, this message translates to:
  /// **'સફારી'**
  String get bookSafari;

  /// No description provided for @bookPermit.
  ///
  /// In gu, this message translates to:
  /// **'પરમિટ'**
  String get bookPermit;

  /// No description provided for @bookOther.
  ///
  /// In gu, this message translates to:
  /// **'બીજું'**
  String get bookOther;

  /// No description provided for @todayBadge.
  ///
  /// In gu, this message translates to:
  /// **'આજે · દિવસ {day}'**
  String todayBadge(int day);

  /// No description provided for @todayOpenTrip.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા ખોલો'**
  String get todayOpenTrip;

  /// No description provided for @todayNothing.
  ///
  /// In gu, this message translates to:
  /// **'આજે કંઈ ગોઠવ્યું નથી.'**
  String get todayNothing;

  /// No description provided for @todaySeenOf.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {seen} જોયાં'**
  String todaySeenOf(int seen, int total);

  /// No description provided for @todayAllSeen.
  ///
  /// In gu, this message translates to:
  /// **'આજનું બધું જોઈ લીધું. શાબાશ!'**
  String get todayAllSeen;

  /// No description provided for @todayNext.
  ///
  /// In gu, this message translates to:
  /// **'હવે'**
  String get todayNext;

  /// No description provided for @todayGoNext.
  ///
  /// In gu, this message translates to:
  /// **'હવે પછીના સ્થળે જાઓ'**
  String get todayGoNext;

  /// No description provided for @todayRoute.
  ///
  /// In gu, this message translates to:
  /// **'આજનો રસ્તો'**
  String get todayRoute;

  /// No description provided for @todaySee.
  ///
  /// In gu, this message translates to:
  /// **'જોઈ લીધું'**
  String get todaySee;

  /// No description provided for @todayUnsee.
  ///
  /// In gu, this message translates to:
  /// **'હજી જોયું નથી'**
  String get todayUnsee;

  /// No description provided for @todaySeenSnack.
  ///
  /// In gu, this message translates to:
  /// **'જોઈ લીધું, અને પાસપોર્ટમાં યાદથી ઉમેર્યું'**
  String get todaySeenSnack;

  /// No description provided for @todayAddNote.
  ///
  /// In gu, this message translates to:
  /// **'નોંધ લખો'**
  String get todayAddNote;

  /// No description provided for @finderTitle.
  ///
  /// In gu, this message translates to:
  /// **'મારા માટે યાત્રા શોધો'**
  String get finderTitle;

  /// No description provided for @finderTile.
  ///
  /// In gu, this message translates to:
  /// **'દિવસો, શહેર અને ગમતું કહો'**
  String get finderTile;

  /// No description provided for @finderIntro.
  ///
  /// In gu, this message translates to:
  /// **'કેટલા દિવસ, ક્યાંથી, ક્યારે અને શું ગમે છે તે પસંદ કરો. એપ તૈયાર યાત્રાઓ અને તે મહિને જોવા જેવાં નજીકનાં સ્થળો બતાવશે; ગમે તે પસંદ કરી યાત્રા બનાવો.'**
  String get finderIntro;

  /// No description provided for @finderHowLong.
  ///
  /// In gu, this message translates to:
  /// **'કેટલા દિવસ'**
  String get finderHowLong;

  /// No description provided for @finderDays.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{1 દિવસ} other{{n} દિવસ}}'**
  String finderDays(int n);

  /// No description provided for @finderDaysMore.
  ///
  /// In gu, this message translates to:
  /// **'5+ દિવસ'**
  String get finderDaysMore;

  /// No description provided for @finderFrom.
  ///
  /// In gu, this message translates to:
  /// **'ક્યાંથી'**
  String get finderFrom;

  /// No description provided for @finderAnywhere.
  ///
  /// In gu, this message translates to:
  /// **'ગમે ત્યાંથી'**
  String get finderAnywhere;

  /// No description provided for @finderWhen.
  ///
  /// In gu, this message translates to:
  /// **'કયા મહિને'**
  String get finderWhen;

  /// No description provided for @finderLikes.
  ///
  /// In gu, this message translates to:
  /// **'શું ગમે છે'**
  String get finderLikes;

  /// No description provided for @finderTemples.
  ///
  /// In gu, this message translates to:
  /// **'મંદિર અને તીર્થ'**
  String get finderTemples;

  /// No description provided for @finderWildlife.
  ///
  /// In gu, this message translates to:
  /// **'જંગલ અને પક્ષી'**
  String get finderWildlife;

  /// No description provided for @finderHeritage.
  ///
  /// In gu, this message translates to:
  /// **'વારસો'**
  String get finderHeritage;

  /// No description provided for @finderNature.
  ///
  /// In gu, this message translates to:
  /// **'ડુંગર, ધોધ, તળાવ'**
  String get finderNature;

  /// No description provided for @finderBeaches.
  ///
  /// In gu, this message translates to:
  /// **'દરિયાકાંઠો'**
  String get finderBeaches;

  /// No description provided for @finderDesert.
  ///
  /// In gu, this message translates to:
  /// **'રણ'**
  String get finderDesert;

  /// No description provided for @finderVillages.
  ///
  /// In gu, this message translates to:
  /// **'ગામ અને સંગ્રહાલય'**
  String get finderVillages;

  /// No description provided for @finderReadyMade.
  ///
  /// In gu, this message translates to:
  /// **'બંધબેસતી તૈયાર યાત્રાઓ'**
  String get finderReadyMade;

  /// No description provided for @finderPlaces.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =0{કોઈ સ્થળ નથી} =1{1 સ્થળ} other{{n} સ્થળો}}'**
  String finderPlaces(int n);

  /// No description provided for @finderPickHelp.
  ///
  /// In gu, this message translates to:
  /// **'ગમતાં સ્થળો પર ✓ કરો, પછી નીચેથી યાત્રા બનાવો. શહેર પસંદ કરો તો અંતર પણ દેખાશે.'**
  String get finderPickHelp;

  /// No description provided for @finderKmNote.
  ///
  /// In gu, this message translates to:
  /// **'અંતર સીધી લીટીમાં છે; રસ્તે વધારે થાય છે. ગમતાં સ્થળો પર ✓ કરો.'**
  String get finderKmNote;

  /// No description provided for @finderNone.
  ///
  /// In gu, this message translates to:
  /// **'આ પસંદગીમાં કોઈ સ્થળ બંધબેસતું નથી. વધુ દિવસ, બીજો મહિનો કે બીજી પસંદ અજમાવો.'**
  String get finderNone;

  /// No description provided for @finderKm.
  ///
  /// In gu, this message translates to:
  /// **'આશરે {km} કિ.મી.'**
  String finderKm(int km);

  /// No description provided for @finderPick.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રામાં લો'**
  String get finderPick;

  /// No description provided for @finderMakeTrip.
  ///
  /// In gu, this message translates to:
  /// **'{n} સ્થળો સાથે {days} દિવસની યાત્રા બનાવો'**
  String finderMakeTrip(int n, int days);

  /// No description provided for @finderTripName.
  ///
  /// In gu, this message translates to:
  /// **'{days} દિવસની ગુજરાત યાત્રા'**
  String finderTripName(int days);

  /// No description provided for @finderTripNameFrom.
  ///
  /// In gu, this message translates to:
  /// **'{city}થી {days} દિવસની યાત્રા'**
  String finderTripNameFrom(int days, String city);

  /// No description provided for @qrShowMenu.
  ///
  /// In gu, this message translates to:
  /// **'QR કોડથી મોકલો'**
  String get qrShowMenu;

  /// No description provided for @qrShowTitle.
  ///
  /// In gu, this message translates to:
  /// **'આ યાત્રા બીજા ફોનમાં લો'**
  String get qrShowTitle;

  /// No description provided for @qrShowHelp.
  ///
  /// In gu, this message translates to:
  /// **'બીજા ફોનમાં ગુજરાત સફર ખોલો: યાત્રા → યાત્રા સ્કેન કરો. ફક્ત દિવસો અને સ્થળો જાય છે; નોંધો, ખર્ચ અને બુકિંગ આ ફોનમાં જ રહે છે.'**
  String get qrShowHelp;

  /// No description provided for @qrTooBig.
  ///
  /// In gu, this message translates to:
  /// **'આ યાત્રા એક QR કોડમાં સમાય એટલી નાની નથી. થોડાં સ્થળો ઓછાં કરો, અથવા લખાણ તરીકે શેર કરો.'**
  String get qrTooBig;

  /// No description provided for @qrScanTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા સ્કેન કરો'**
  String get qrScanTitle;

  /// No description provided for @qrScanTile.
  ///
  /// In gu, this message translates to:
  /// **'કુટુંબનો QR કોડ સ્કેન કરી એ જ યાત્રા મેળવો'**
  String get qrScanTile;

  /// No description provided for @qrScanHelp.
  ///
  /// In gu, this message translates to:
  /// **'બીજા ફોનમાં યાત્રા ખોલી “QR કોડથી મોકલો” દબાવો, અને કોડને આ ચોકઠામાં રાખો.'**
  String get qrScanHelp;

  /// No description provided for @qrNotATrip.
  ///
  /// In gu, this message translates to:
  /// **'આ ગુજરાત સફરની યાત્રાનો કોડ નથી.'**
  String get qrNotATrip;

  /// No description provided for @qrCameraFailed.
  ///
  /// In gu, this message translates to:
  /// **'કૅમેરા ખોલી ન શકાયો. ફોનના સેટિંગ્સમાં કૅમેરાની પરવાનગી આપો.'**
  String get qrCameraFailed;

  /// No description provided for @qrFoundSummary.
  ///
  /// In gu, this message translates to:
  /// **'{days} દિવસ · {stops} સ્થળો'**
  String qrFoundSummary(int days, int stops);

  /// No description provided for @qrSave.
  ///
  /// In gu, this message translates to:
  /// **'મારી યાત્રાઓમાં ઉમેરો'**
  String get qrSave;

  /// No description provided for @remindTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાદ અપાવો'**
  String get remindTitle;

  /// No description provided for @remindBody.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાના 3 દિવસ પહેલાં અને આગલી સાંજે, અને સાચવેલા મેળા-તહેવારના 2 દિવસ પહેલાં ફોન યાદ અપાવશે.'**
  String get remindBody;

  /// No description provided for @remindRefused.
  ///
  /// In gu, this message translates to:
  /// **'ફોને સૂચનાઓની પરવાનગી ન આપી. ફોનના સેટિંગ્સમાં ગુજરાત સફર માટે સૂચનાઓ ચાલુ કરો.'**
  String get remindRefused;

  /// No description provided for @remindTripSoonTitle.
  ///
  /// In gu, this message translates to:
  /// **'3 દિવસમાં: {title}'**
  String remindTripSoonTitle(String title);

  /// No description provided for @remindTripSoonBody.
  ///
  /// In gu, this message translates to:
  /// **'સામાનની યાદી, પરમિટ અને બુકિંગ તપાસી લો.'**
  String get remindTripSoonBody;

  /// No description provided for @remindTripTomorrowTitle.
  ///
  /// In gu, this message translates to:
  /// **'કાલે: {title}'**
  String remindTripTomorrowTitle(String title);

  /// No description provided for @remindTripTomorrowBody.
  ///
  /// In gu, this message translates to:
  /// **'શુભ યાત્રા! ફોન ચાર્જ કરો અને સફરને ઓફલાઇન સાચવી લો.'**
  String get remindTripTomorrowBody;

  /// No description provided for @remindFairTitle.
  ///
  /// In gu, this message translates to:
  /// **'2 દિવસમાં: {name}'**
  String remindFairTitle(String name);

  /// No description provided for @remindFairBody.
  ///
  /// In gu, this message translates to:
  /// **'તમે સાચવેલો મેળો કે તહેવાર નજીક છે.'**
  String get remindFairBody;

  /// No description provided for @memoryTitle.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રાની યાદ'**
  String get memoryTitle;

  /// No description provided for @memoryDays.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{દિવસ} other{દિવસ}}'**
  String memoryDays(int n);

  /// No description provided for @memorySeen.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{સ્થળ જોયું} other{સ્થળો જોયાં}}'**
  String memorySeen(int n);

  /// No description provided for @memoryRegions.
  ///
  /// In gu, this message translates to:
  /// **'{n, plural, =1{પ્રદેશ} other{પ્રદેશો}}'**
  String memoryRegions(int n);

  /// No description provided for @memoryKm.
  ///
  /// In gu, this message translates to:
  /// **'કિ.મી. (સીધી લીટીમાં)'**
  String get memoryKm;

  /// No description provided for @memoryFooter.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાત સફર · મારી યાત્રા'**
  String get memoryFooter;

  /// No description provided for @memoryShare.
  ///
  /// In gu, this message translates to:
  /// **'યાદ શેર કરો'**
  String get memoryShare;

  /// No description provided for @memoryShareText.
  ///
  /// In gu, this message translates to:
  /// **'મારી યાત્રા: {title}'**
  String memoryShareText(String title);

  /// No description provided for @offlineTripMenu.
  ///
  /// In gu, this message translates to:
  /// **'ઓફલાઇન માટે સાચવો'**
  String get offlineTripMenu;

  /// No description provided for @offlineTripNone.
  ///
  /// In gu, this message translates to:
  /// **'આ યાત્રાનાં સ્થળોનો પ્રદેશ હજી જાણીતો નથી. પ્રોફાઇલ → ઓફલાઇન પ્રદેશોમાંથી સાચવો.'**
  String get offlineTripNone;

  /// No description provided for @offlineTripStarted.
  ///
  /// In gu, this message translates to:
  /// **'ઓફલાઇન માટે સાચવી રહ્યા છીએ: {regions}'**
  String offlineTripStarted(String regions);

  /// No description provided for @offlineTripDone.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા ઓફલાઇન માટે સાચવાઈ ગઈ'**
  String get offlineTripDone;

  /// No description provided for @offlineTripSome.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {ok} પ્રદેશ સાચવાયા. નેટ સારું હોય ત્યારે ફરી પ્રયત્ન કરો.'**
  String offlineTripSome(int ok, int total);

  /// No description provided for @aiThinking.
  ///
  /// In gu, this message translates to:
  /// **'AI તમારી યાત્રા ગોઠવી રહ્યું છે…'**
  String get aiThinking;

  /// No description provided for @aiThinkingSub.
  ///
  /// In gu, this message translates to:
  /// **'તમારાં સ્થળોનાં અંતર, સારા મહિના અને બંધ રહેવાના સમય જોઈ રહ્યું છે.'**
  String get aiThinkingSub;

  /// No description provided for @aiMark.
  ///
  /// In gu, this message translates to:
  /// **'AI'**
  String get aiMark;

  /// No description provided for @aiOff.
  ///
  /// In gu, this message translates to:
  /// **'અત્યારે AI આયોજન ઉપલબ્ધ નથી, એટલે એપે અંતર પ્રમાણે ગોઠવ્યું છે.'**
  String get aiOff;

  /// No description provided for @aiLimit.
  ///
  /// In gu, this message translates to:
  /// **'આજના {count} AI આયોજન વપરાઈ ગયા, એટલે એપે અંતર પ્રમાણે ગોઠવ્યું છે. કાલે ફરી AI અજમાવો.'**
  String aiLimit(int count);

  /// No description provided for @aiFailed.
  ///
  /// In gu, this message translates to:
  /// **'આ વખતે AI ગોઠવી શક્યું નહીં, એટલે એપે અંતર પ્રમાણે ગોઠવ્યું છે.'**
  String get aiFailed;

  /// No description provided for @aiReadyTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારી યાત્રા તૈયાર છે'**
  String get aiReadyTitle;

  /// No description provided for @aiLeftOut.
  ///
  /// In gu, this message translates to:
  /// **'છોડેલાં સ્થળ'**
  String get aiLeftOut;

  /// No description provided for @aiCheckNote.
  ///
  /// In gu, this message translates to:
  /// **'એપની પોતાની સ્થળ-માહિતી પરથી Google Gemini AI એ ગોઠવ્યું છે. જતાં પહેલાં સમય, રસ્તા અને પરમિટ તપાસી લો.'**
  String get aiCheckNote;

  /// No description provided for @aiOpenTrip.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા ખોલો'**
  String get aiOpenTrip;

  /// No description provided for @aiNeedPlaces.
  ///
  /// In gu, this message translates to:
  /// **'પહેલાં નકશા પર સ્થાન હોય એવાં ઓછામાં ઓછાં બે સ્થળ ઉમેરો.'**
  String get aiNeedPlaces;

  /// No description provided for @aiRearrangeMenu.
  ///
  /// In gu, this message translates to:
  /// **'AI થી ફરી ગોઠવો'**
  String get aiRearrangeMenu;

  /// No description provided for @aiNotesMenu.
  ///
  /// In gu, this message translates to:
  /// **'AI થી દિવસની નોંધ'**
  String get aiNotesMenu;

  /// No description provided for @aiRearrangeTitle.
  ///
  /// In gu, this message translates to:
  /// **'AI નું નવું આયોજન'**
  String get aiRearrangeTitle;

  /// No description provided for @aiKeepMine.
  ///
  /// In gu, this message translates to:
  /// **'મારું રાખો'**
  String get aiKeepMine;

  /// No description provided for @aiUseThis.
  ///
  /// In gu, this message translates to:
  /// **'આ આયોજન વાપરો'**
  String get aiUseThis;

  /// No description provided for @aiNotesDone.
  ///
  /// In gu, this message translates to:
  /// **'દરેક દિવસમાં નોંધ ઉમેરાઈ.'**
  String get aiNotesDone;

  /// No description provided for @aiFillButton.
  ///
  /// In gu, this message translates to:
  /// **'ફાજલ સમય માટે સૂચન'**
  String get aiFillButton;

  /// No description provided for @aiFillTitle.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n} માટે સૂચન'**
  String aiFillTitle(int n);

  /// No description provided for @aiNoNearby.
  ///
  /// In gu, this message translates to:
  /// **'આ દિવસનાં સ્થળોની નજીક એપમાં બીજાં સ્થળ નથી.'**
  String get aiNoNearby;

  /// No description provided for @aiAdd.
  ///
  /// In gu, this message translates to:
  /// **'ઉમેરો'**
  String get aiAdd;

  /// No description provided for @aiRearrangeSame.
  ///
  /// In gu, this message translates to:
  /// **'તમારું આયોજન પહેલેથી શ્રેષ્ઠ ક્રમમાં છે. AI એ એ જ રાખ્યું; કારણ નીચે જુઓ.'**
  String get aiRearrangeSame;

  /// No description provided for @aiRearrangeSaves.
  ///
  /// In gu, this message translates to:
  /// **'આશરે {km} કિમી ઓછું ડ્રાઇવિંગ.'**
  String aiRearrangeSaves(int km);

  /// No description provided for @aiRearrangeBetterOrder.
  ///
  /// In gu, this message translates to:
  /// **'અંતર લગભગ સરખું, પણ દિવસ માટે વધુ સારો ક્રમ.'**
  String get aiRearrangeBetterOrder;

  /// No description provided for @aiChanged.
  ///
  /// In gu, this message translates to:
  /// **'બદલાયું'**
  String get aiChanged;

  /// No description provided for @aiWhyOff.
  ///
  /// In gu, this message translates to:
  /// **'અત્યારે AI ઉપલબ્ધ નથી.'**
  String get aiWhyOff;

  /// No description provided for @aiWhyLimit.
  ///
  /// In gu, this message translates to:
  /// **'આ ફોન પર આજની {count} AI વિનંતી વપરાઈ ગઈ.'**
  String aiWhyLimit(int count);

  /// No description provided for @aiWhyFailed.
  ///
  /// In gu, this message translates to:
  /// **'આ વખતે AI જવાબ આપી શક્યું નહીં.'**
  String get aiWhyFailed;

  /// No description provided for @aiThenUnchanged.
  ///
  /// In gu, this message translates to:
  /// **'તમારી યાત્રા બદલાઈ નથી; પછી ફરી પ્રયત્ન કરો.'**
  String get aiThenUnchanged;

  /// No description provided for @aiThenNearest.
  ///
  /// In gu, this message translates to:
  /// **'તેના બદલે સૌથી નજીકનાં સ્થળ બતાવ્યાં છે.'**
  String get aiThenNearest;

  /// No description provided for @aiWhatChanged.
  ///
  /// In gu, this message translates to:
  /// **'શું બદલાયું'**
  String get aiWhatChanged;

  /// No description provided for @aiMoved.
  ///
  /// In gu, this message translates to:
  /// **'{place}: દિવસ {from} → દિવસ {to}'**
  String aiMoved(String place, int from, int to);

  /// No description provided for @aiReordered.
  ///
  /// In gu, this message translates to:
  /// **'દિવસ {n}: નવો ક્રમ'**
  String aiReordered(int n);

  /// No description provided for @stampButton.
  ///
  /// In gu, this message translates to:
  /// **'મારા પાસપોર્ટમાં સિક્કો'**
  String get stampButton;

  /// No description provided for @stampManageHint.
  ///
  /// In gu, this message translates to:
  /// **'આ સ્થળનો તમારો સિક્કો ખોલે છે'**
  String get stampManageHint;

  /// No description provided for @stampCheckedInOn.
  ///
  /// In gu, this message translates to:
  /// **'અહીં પહોંચ્યા · {date}'**
  String stampCheckedInOn(String date);

  /// No description provided for @stampRememberedOn.
  ///
  /// In gu, this message translates to:
  /// **'મુલાકાત · {date} · યાદથી'**
  String stampRememberedOn(String date);

  /// No description provided for @stampSheetIntro.
  ///
  /// In gu, this message translates to:
  /// **'અહીં હો ત્યારે ચેક-ઇન કરો તો સોનેરી સિક્કો મળે, અથવા જૂની મુલાકાત યાદથી ઉમેરો.'**
  String get stampSheetIntro;

  /// No description provided for @stampSheetGold.
  ///
  /// In gu, this message translates to:
  /// **'તમે અહીં ચેક-ઇન કર્યું છે, તેથી આ સિક્કો સોનેરી છે.'**
  String get stampSheetGold;

  /// No description provided for @stampSheetMemory.
  ///
  /// In gu, this message translates to:
  /// **'આ સિક્કો યાદથી ઉમેરેલો છે. અહીં હો ત્યારે ચેક-ઇન કરીને તેને સોનેરી બનાવો.'**
  String get stampSheetMemory;

  /// No description provided for @stampCheckIn.
  ///
  /// In gu, this message translates to:
  /// **'અહીં ચેક-ઇન કરો'**
  String get stampCheckIn;

  /// No description provided for @stampMakeGold.
  ///
  /// In gu, this message translates to:
  /// **'હમણાં ચેક-ઇન કરીને સોનેરી બનાવો'**
  String get stampMakeGold;

  /// No description provided for @stampCheckInSub.
  ///
  /// In gu, this message translates to:
  /// **'સોનેરી સિક્કો. સ્થળથી {km} કિમીની અંદર ચાલે છે. તમારું સ્થાન ફક્ત આ ફોન પર એક વાર જોવાય છે, ક્યારેય સાચવાતું નથી.'**
  String stampCheckInSub(String km);

  /// No description provided for @stampNoPoint.
  ///
  /// In gu, this message translates to:
  /// **'આ પાના પર હજી નકશાનું સ્થાન નથી, તેથી ચેક-ઇન થઈ શકતું નથી.'**
  String get stampNoPoint;

  /// No description provided for @stampFromMemory.
  ///
  /// In gu, this message translates to:
  /// **'હું પહેલાં ગયો/ગઈ છું'**
  String get stampFromMemory;

  /// No description provided for @stampFromMemorySub.
  ///
  /// In gu, this message translates to:
  /// **'જૂની મુલાકાત માટે આછો સિક્કો. પછી ચેક-ઇન કરીને સોનેરી બનાવી શકો.'**
  String get stampFromMemorySub;

  /// No description provided for @stampRemove.
  ///
  /// In gu, this message translates to:
  /// **'આ સિક્કો કાઢો'**
  String get stampRemove;

  /// No description provided for @stampRemoveSub.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળને તમારા પાસપોર્ટ અને યાત્રા ડાયરીમાંથી કાઢે છે.'**
  String get stampRemoveSub;

  /// No description provided for @stampLocating.
  ///
  /// In gu, this message translates to:
  /// **'તમે ક્યાં છો તે શોધીએ છીએ…'**
  String get stampLocating;

  /// No description provided for @stampTooFarTitle.
  ///
  /// In gu, this message translates to:
  /// **'હજી અહીં નથી'**
  String get stampTooFarTitle;

  /// No description provided for @stampTooFar.
  ///
  /// In gu, this message translates to:
  /// **'તમે લગભગ {km} કિમી દૂર છો. ચેક-ઇન સ્થળથી {radius} કિમીની અંદર ચાલે છે. અહીં આવો ત્યારે ફરી કરો, અથવા જૂની મુલાકાત યાદથી ઉમેરો.'**
  String stampTooFar(String km, String radius);

  /// No description provided for @stampOk.
  ///
  /// In gu, this message translates to:
  /// **'બરાબર'**
  String get stampOk;

  /// No description provided for @stampServiceOff.
  ///
  /// In gu, this message translates to:
  /// **'ચેક-ઇન કરવા ફોનમાં લોકેશન ચાલુ કરો.'**
  String get stampServiceOff;

  /// No description provided for @stampDenied.
  ///
  /// In gu, this message translates to:
  /// **'ચેક-ઇન માટે એક વાર તમારું સ્થાન જોઈએ. સોનેરી સિક્કા માટે મંજૂરી આપો.'**
  String get stampDenied;

  /// No description provided for @stampDeniedForever.
  ///
  /// In gu, this message translates to:
  /// **'આ એપ માટે લોકેશન બંધ છે. ચેક-ઇન માટે સેટિંગ્સમાં મંજૂરી આપો.'**
  String get stampDeniedForever;

  /// No description provided for @stampOpenSettings.
  ///
  /// In gu, this message translates to:
  /// **'સેટિંગ્સ'**
  String get stampOpenSettings;

  /// No description provided for @stampFailed.
  ///
  /// In gu, this message translates to:
  /// **'તમારું સ્થાન મળ્યું નહીં. ખુલ્લામાં, ઊંચી દીવાલોથી દૂર ફરી પ્રયત્ન કરો.'**
  String get stampFailed;

  /// No description provided for @stampGoldDone.
  ///
  /// In gu, this message translates to:
  /// **'સોનેરી સિક્કો! તમે {place} પર ચેક-ઇન કર્યું.'**
  String stampGoldDone(String place);

  /// No description provided for @stampMemoryDone.
  ///
  /// In gu, this message translates to:
  /// **'{place} તમારા પાસપોર્ટમાં યાદથી ઉમેરાયું.'**
  String stampMemoryDone(String place);

  /// No description provided for @stampKindGold.
  ///
  /// In gu, this message translates to:
  /// **'ચેક-ઇન'**
  String get stampKindGold;

  /// No description provided for @stampKindMemory.
  ///
  /// In gu, this message translates to:
  /// **'યાદથી'**
  String get stampKindMemory;

  /// No description provided for @colUnesco.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતનો યુનેસ્કો વિશ્વ વારસો'**
  String get colUnesco;

  /// No description provided for @colStepwells.
  ///
  /// In gu, this message translates to:
  /// **'વાવ'**
  String get colStepwells;

  /// No description provided for @colForts.
  ///
  /// In gu, this message translates to:
  /// **'કિલ્લા'**
  String get colForts;

  /// No description provided for @colTemples.
  ///
  /// In gu, this message translates to:
  /// **'મંદિરો અને યાત્રાધામ'**
  String get colTemples;

  /// No description provided for @colWildlife.
  ///
  /// In gu, this message translates to:
  /// **'વન્યજીવ અને પક્ષી અભયારણ્ય'**
  String get colWildlife;

  /// No description provided for @colBeaches.
  ///
  /// In gu, this message translates to:
  /// **'દરિયાકિનારા અને ટાપુ'**
  String get colBeaches;

  /// No description provided for @colRoute.
  ///
  /// In gu, this message translates to:
  /// **'યાત્રા'**
  String get colRoute;

  /// No description provided for @passportShareCard.
  ///
  /// In gu, this message translates to:
  /// **'મારો ગુજરાત સફર પાસપોર્ટ: 6માંથી {regions} પ્રદેશમાં {stamps} સિક્કા.'**
  String passportShareCard(int stamps, int regions);

  /// No description provided for @passportShareDone.
  ///
  /// In gu, this message translates to:
  /// **'મેં મારા ગુજરાત સફર પાસપોર્ટમાં {name} પૂરું કર્યું!'**
  String passportShareDone(String name);

  /// No description provided for @passportCompleted.
  ///
  /// In gu, this message translates to:
  /// **'પૂર્ણ'**
  String get passportCompleted;

  /// No description provided for @passportFigStamps.
  ///
  /// In gu, this message translates to:
  /// **'સિક્કા'**
  String get passportFigStamps;

  /// No description provided for @passportFigGold.
  ///
  /// In gu, this message translates to:
  /// **'ચેક-ઇન'**
  String get passportFigGold;

  /// No description provided for @passportFigRegions.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get passportFigRegions;

  /// No description provided for @passportFigSets.
  ///
  /// In gu, this message translates to:
  /// **'પૂરા સેટ'**
  String get passportFigSets;

  /// No description provided for @passportNext.
  ///
  /// In gu, this message translates to:
  /// **'તમારા માટે આગળના સિક્કા'**
  String get passportNext;

  /// No description provided for @passportNextSub.
  ///
  /// In gu, this message translates to:
  /// **'જે સ્થળો સેટ પૂરો કરવાની સૌથી નજીક લઈ જાય, તમારા છેલ્લા સિક્કાથી નજીકનાં પહેલાં.'**
  String get passportNextSub;

  /// No description provided for @passportRegionsSub.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશનો વિઝા ત્યાંની પહેલી મુલાકાતે લાગે છે. આંકડો બતાવે છે કે ત્યાંનાં કેટલાં સ્થળોના સિક્કા તમારી પાસે છે.'**
  String get passportRegionsSub;

  /// No description provided for @passportCollections.
  ///
  /// In gu, this message translates to:
  /// **'સંગ્રહ'**
  String get passportCollections;

  /// No description provided for @passportCollectionsSub.
  ///
  /// In gu, this message translates to:
  /// **'એપનાં પાનાં પરથી બનેલા સેટ. સેટનાં બધાં સ્થળોના સિક્કા મેળવો તો તેની મહોર મળે.'**
  String get passportCollectionsSub;

  /// No description provided for @passportStampSplit.
  ///
  /// In gu, this message translates to:
  /// **'{gold} ચેક-ઇન · {memory} યાદથી'**
  String passportStampSplit(int gold, int memory);

  /// No description provided for @passportNoteStamps.
  ///
  /// In gu, this message translates to:
  /// **'સોનેરી સિક્કા ચેક-ઇન છે: “અહીં ચેક-ઇન કરો” દબાવ્યું ત્યારે ફોન સ્થળની નજીક હતો. આછા સિક્કા યાદથી ઉમેરેલા છે. તમારું સ્થાન ફક્ત તે ક્ષણે, આ ફોન પર જોવાય છે; ક્યારેય સાચવાતું કે મોકલાતું નથી.'**
  String get passportNoteStamps;

  /// No description provided for @passportHowTitle.
  ///
  /// In gu, this message translates to:
  /// **'તમારો પાસપોર્ટ કેવી રીતે ચાલે છે'**
  String get passportHowTitle;

  /// No description provided for @passportHowGold.
  ///
  /// In gu, this message translates to:
  /// **'સ્થળ પર હો ત્યારે તેનું પાનું ખોલો અને “મારા પાસપોર્ટમાં સિક્કો” → “અહીં ચેક-ઇન કરો” દબાવો, સોનેરી સિક્કો મળશે.'**
  String get passportHowGold;

  /// No description provided for @passportHowMemory.
  ///
  /// In gu, this message translates to:
  /// **'પહેલાં ક્યાંક ગયા છો? “હું પહેલાં ગયો/ગઈ છું”થી આછો સિક્કો ઉમેરો.'**
  String get passportHowMemory;

  /// No description provided for @passportHowSets.
  ///
  /// In gu, this message translates to:
  /// **'સિક્કા તમારા પ્રદેશ વિઝા અને વાવ કે યુનેસ્કો સ્થળો જેવા સંગ્રહ ભરે છે. એક પૂરો કરો તો શેર કરી શકાય તેવું પ્રમાણપત્ર મળે.'**
  String get passportHowSets;

  /// No description provided for @passportNextFor.
  ///
  /// In gu, this message translates to:
  /// **'{set} · {total}માંથી {n} થશે'**
  String passportNextFor(String set, int n, int total);

  /// No description provided for @passportVisaCount.
  ///
  /// In gu, this message translates to:
  /// **'{total}માંથી {done} સ્થળ'**
  String passportVisaCount(int done, int total);

  /// No description provided for @artisansHeroTitle.
  ///
  /// In gu, this message translates to:
  /// **'ગુજરાતની કળા પાછળના હાથ'**
  String get artisansHeroTitle;

  /// No description provided for @artisansStatMakers.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર'**
  String get artisansStatMakers;

  /// No description provided for @artisansStatCrafts.
  ///
  /// In gu, this message translates to:
  /// **'કળા'**
  String get artisansStatCrafts;

  /// No description provided for @artisansStatRegions.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get artisansStatRegions;

  /// No description provided for @artisansSearchHint.
  ///
  /// In gu, this message translates to:
  /// **'નામ, કળા કે ગામ શોધો'**
  String get artisansSearchHint;

  /// No description provided for @artisansWhy1.
  ///
  /// In gu, this message translates to:
  /// **'બનતું જુઓ'**
  String get artisansWhy1;

  /// No description provided for @artisansWhy1Body.
  ///
  /// In gu, this message translates to:
  /// **'હાથથી વણાટ, છાપ કે રંગકામ થતું જુઓ.'**
  String get artisansWhy1Body;

  /// No description provided for @artisansWhy2.
  ///
  /// In gu, this message translates to:
  /// **'સીધું ખરીદો'**
  String get artisansWhy2;

  /// No description provided for @artisansWhy2Body.
  ///
  /// In gu, this message translates to:
  /// **'વચ્ચે દુકાન વિના સીધા કારીગરને પૈસા આપો.'**
  String get artisansWhy2Body;

  /// No description provided for @artisansWhy3.
  ///
  /// In gu, this message translates to:
  /// **'વાત સાંભળો'**
  String get artisansWhy3;

  /// No description provided for @artisansWhy3Body.
  ///
  /// In gu, this message translates to:
  /// **'પરિવારે કળા કેવી રીતે જીવંત રાખી તે જાણો.'**
  String get artisansWhy3Body;

  /// No description provided for @artisansByCraft.
  ///
  /// In gu, this message translates to:
  /// **'કળા અને તેના કારીગરો'**
  String get artisansByCraft;

  /// No description provided for @artisansByCraftSub.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ કળા દબાવો તો ફક્ત તેના કારીગરો દેખાશે.'**
  String get artisansByCraftSub;

  /// No description provided for @artisansMakerCount.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{કારીગર: {count}} other{કારીગર: {count}}}'**
  String artisansMakerCount(int count);

  /// No description provided for @artisansFind.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર શોધો'**
  String get artisansFind;

  /// No description provided for @artisansFilterShips.
  ///
  /// In gu, this message translates to:
  /// **'આખા ભારતમાં મોકલે'**
  String get artisansFilterShips;

  /// No description provided for @artisansFilterWorks.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિઓ જોઈ શકાય'**
  String get artisansFilterWorks;

  /// No description provided for @artisansClear.
  ///
  /// In gu, this message translates to:
  /// **'સાફ કરો'**
  String get artisansClear;

  /// No description provided for @artisansWorks.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{{count} કૃતિ} other{{count} કૃતિ}}'**
  String artisansWorks(int count);

  /// No description provided for @artisansGenerations.
  ///
  /// In gu, this message translates to:
  /// **'{count} પેઢીથી'**
  String artisansGenerations(int count);

  /// No description provided for @artisansYears.
  ///
  /// In gu, this message translates to:
  /// **'{count} વર્ષથી આ કળામાં'**
  String artisansYears(int count);

  /// No description provided for @artisansVisitTitle.
  ///
  /// In gu, this message translates to:
  /// **'કારીગરના ઘરે જતાં પહેલાં'**
  String get artisansVisitTitle;

  /// No description provided for @artisansVisitSub.
  ///
  /// In gu, this message translates to:
  /// **'મોટા ભાગની કાર્યશાળા પરિવારનું ઘર જ હોય છે. થોડી કાળજીથી મુલાકાત સૌ માટે સારી બને.'**
  String get artisansVisitSub;

  /// No description provided for @artisansTip1.
  ///
  /// In gu, this message translates to:
  /// **'જતાં પહેલાં ફોન કે સંદેશો કરો, અને ક્યારે પહોંચશો તે જણાવો.'**
  String get artisansTip1;

  /// No description provided for @artisansTip2.
  ///
  /// In gu, this message translates to:
  /// **'પરિવાર જ્યાં ચંપલ ઉતારે ત્યાં તમે પણ ઉતારો, અને કામ ચાલુ હોય તો મુલાકાત ટૂંકી રાખો.'**
  String get artisansTip2;

  /// No description provided for @artisansTip3.
  ///
  /// In gu, this message translates to:
  /// **'લોકોના કે નવી ડિઝાઇનના ફોટા પાડતાં પહેલાં પૂછો.'**
  String get artisansTip3;

  /// No description provided for @artisansTip4.
  ///
  /// In gu, this message translates to:
  /// **'હાથથી એક કૃતિ બનતાં દિવસો કે અઠવાડિયાં લાગે છે. ભાવ ઓછો કરાવવો હોય તો નમ્રતાથી.'**
  String get artisansTip4;

  /// No description provided for @artisansTip5.
  ///
  /// In gu, this message translates to:
  /// **'નાની કાર્યશાળામાં ઘણી વાર ફક્ત રોકડ કે UPI ચાલે છે.'**
  String get artisansTip5;

  /// No description provided for @artisansAddTitle.
  ///
  /// In gu, this message translates to:
  /// **'કોઈ કારીગરને ઓળખો છો? તમે પોતે કારીગર છો?'**
  String get artisansAddTitle;

  /// No description provided for @artisansAddBody.
  ///
  /// In gu, this message translates to:
  /// **'અમને જણાવો. અમારી ટીમ પહેલાં કારીગરને પૂછે છે, અને તેમની સંમતિથી જ પ્રોફાઇલ મૂકાય છે.'**
  String get artisansAddBody;

  /// No description provided for @artisansAddButton.
  ///
  /// In gu, this message translates to:
  /// **'કારીગર સૂચવો'**
  String get artisansAddButton;

  /// No description provided for @artisanAtGlance.
  ///
  /// In gu, this message translates to:
  /// **'એક નજરે'**
  String get artisanAtGlance;

  /// No description provided for @artisanFactPlace.
  ///
  /// In gu, this message translates to:
  /// **'ગામ'**
  String get artisanFactPlace;

  /// No description provided for @artisanFactRegion.
  ///
  /// In gu, this message translates to:
  /// **'પ્રદેશ'**
  String get artisanFactRegion;

  /// No description provided for @artisanFactYears.
  ///
  /// In gu, this message translates to:
  /// **'કળામાં'**
  String get artisanFactYears;

  /// No description provided for @artisanFactFamily.
  ///
  /// In gu, this message translates to:
  /// **'પરિવાર'**
  String get artisanFactFamily;

  /// No description provided for @artisanFactWorks.
  ///
  /// In gu, this message translates to:
  /// **'કૃતિઓ'**
  String get artisanFactWorks;

  /// No description provided for @artisanFactLanguages.
  ///
  /// In gu, this message translates to:
  /// **'બોલે છે'**
  String get artisanFactLanguages;

  /// No description provided for @artisanForSale.
  ///
  /// In gu, this message translates to:
  /// **'વેચાણ માટેની કૃતિઓ'**
  String get artisanForSale;

  /// No description provided for @artisanForSaleSub.
  ///
  /// In gu, this message translates to:
  /// **'{count, plural, =0{હાટ બજારમાં ભાવ સાથે {count} કૃતિ.} other{હાટ બજારમાં ભાવ સાથે {count} કૃતિ.}}'**
  String artisanForSaleSub(int count);

  /// No description provided for @artisanAllInBazaar.
  ///
  /// In gu, this message translates to:
  /// **'હાટ બજારમાં બધું જુઓ'**
  String get artisanAllInBazaar;

  /// No description provided for @artisanMoreWorks.
  ///
  /// In gu, this message translates to:
  /// **'તેમની બીજી કૃતિઓ'**
  String get artisanMoreWorks;

  /// No description provided for @artisanMoreMakers.
  ///
  /// In gu, this message translates to:
  /// **'બીજા કારીગરોને મળો'**
  String get artisanMoreMakers;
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
      <String>['en', 'gu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
