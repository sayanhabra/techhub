import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('bn'),
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing history'**
  String get libraryTitle;

  /// No description provided for @libraryHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get libraryHistory;

  /// No description provided for @libraryDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get libraryDrafts;

  /// No description provided for @librarySearch.
  ///
  /// In en, this message translates to:
  /// **'Search saved writing'**
  String get librarySearch;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved writing here yet'**
  String get libraryEmpty;

  /// No description provided for @libraryNone.
  ///
  /// In en, this message translates to:
  /// **'No matching entries'**
  String get libraryNone;

  /// No description provided for @libraryLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your writing library'**
  String get libraryLogin;

  /// No description provided for @libraryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry from this device? This cannot be undone.'**
  String get libraryDelete;

  /// No description provided for @libraryExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get libraryExport;

  /// No description provided for @libraryPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF supports basic Latin text here. Use DOCX or TXT for other scripts.'**
  String get libraryPdf;

  /// No description provided for @libraryError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete this action. Please try again.'**
  String get libraryError;

  /// No description provided for @libraryFailed.
  ///
  /// In en, this message translates to:
  /// **'Generated successfully, but history could not be saved. Copy the result before leaving.'**
  String get libraryFailed;

  /// No description provided for @librarySave.
  ///
  /// In en, this message translates to:
  /// **'Save input draft'**
  String get librarySave;

  /// No description provided for @libraryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in tool'**
  String get libraryOpen;

  /// No description provided for @libraryLocal.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get libraryLocal;

  /// No description provided for @libraryInput.
  ///
  /// In en, this message translates to:
  /// **'Original input'**
  String get libraryInput;

  /// No description provided for @libraryOutput.
  ///
  /// In en, this message translates to:
  /// **'Generated output'**
  String get libraryOutput;

  /// No description provided for @libraryFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter by tool'**
  String get libraryFilter;

  /// No description provided for @librarySaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get librarySaved;

  /// No description provided for @libraryOutputDraft.
  ///
  /// In en, this message translates to:
  /// **'Saved result'**
  String get libraryOutputDraft;

  /// No description provided for @creativeSource.
  ///
  /// In en, this message translates to:
  /// **'Source language'**
  String get creativeSource;

  /// No description provided for @creativeTarget.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get creativeTarget;

  /// No description provided for @creativeAuto.
  ///
  /// In en, this message translates to:
  /// **'Detect automatically'**
  String get creativeAuto;

  /// No description provided for @creativeDifferent.
  ///
  /// In en, this message translates to:
  /// **'Choose a different target language.'**
  String get creativeDifferent;

  /// No description provided for @creativeExplain.
  ///
  /// In en, this message translates to:
  /// **'Explain difficult expressions'**
  String get creativeExplain;

  /// No description provided for @creativeTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translated text'**
  String get creativeTranslation;

  /// No description provided for @creativeAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative phrasing'**
  String get creativeAlternative;

  /// No description provided for @creativeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Expression notes'**
  String get creativeExplanation;

  /// No description provided for @creativeNotice.
  ///
  /// In en, this message translates to:
  /// **'AI translation for reference only. It is not certified or legally authoritative.'**
  String get creativeNotice;

  /// No description provided for @creativeGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get creativeGenre;

  /// No description provided for @creativeShort.
  ///
  /// In en, this message translates to:
  /// **'Short story'**
  String get creativeShort;

  /// No description provided for @creativeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video script'**
  String get creativeVideo;

  /// No description provided for @creativeDialogue.
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get creativeDialogue;

  /// No description provided for @creativeEducational.
  ///
  /// In en, this message translates to:
  /// **'Educational script'**
  String get creativeEducational;

  /// No description provided for @creativeStorytelling.
  ///
  /// In en, this message translates to:
  /// **'Creative storytelling'**
  String get creativeStorytelling;

  /// No description provided for @creativeStory.
  ///
  /// In en, this message translates to:
  /// **'Story or script'**
  String get creativeStory;

  /// No description provided for @creativeMotivational.
  ///
  /// In en, this message translates to:
  /// **'Motivational speech'**
  String get creativeMotivational;

  /// No description provided for @creativeSchool.
  ///
  /// In en, this message translates to:
  /// **'School speech'**
  String get creativeSchool;

  /// No description provided for @creativeOffice.
  ///
  /// In en, this message translates to:
  /// **'Office presentation'**
  String get creativeOffice;

  /// No description provided for @creativeEvent.
  ///
  /// In en, this message translates to:
  /// **'Event speech'**
  String get creativeEvent;

  /// No description provided for @creativeOutline.
  ///
  /// In en, this message translates to:
  /// **'Presentation outline'**
  String get creativeOutline;

  /// No description provided for @creativeOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get creativeOpening;

  /// No description provided for @creativePoints.
  ///
  /// In en, this message translates to:
  /// **'Main points'**
  String get creativePoints;

  /// No description provided for @creativeClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get creativeClosing;

  /// No description provided for @creativeProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional bio'**
  String get creativeProfessional;

  /// No description provided for @creativeSocial.
  ///
  /// In en, this message translates to:
  /// **'Social media bio'**
  String get creativeSocial;

  /// No description provided for @creativeFreelancer.
  ///
  /// In en, this message translates to:
  /// **'Freelancer bio'**
  String get creativeFreelancer;

  /// No description provided for @creativeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business introduction'**
  String get creativeBusiness;

  /// No description provided for @creativeAbout.
  ///
  /// In en, this message translates to:
  /// **'About Me'**
  String get creativeAbout;

  /// No description provided for @creativeFacts.
  ///
  /// In en, this message translates to:
  /// **'Facts about you or your business'**
  String get creativeFacts;

  /// No description provided for @creativeBio.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get creativeBio;

  /// No description provided for @creativeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check that every detail matches the facts you supplied.'**
  String get creativeCheck;

  /// No description provided for @creatorName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get creatorName;

  /// No description provided for @creatorCategory.
  ///
  /// In en, this message translates to:
  /// **'Product category'**
  String get creatorCategory;

  /// No description provided for @creatorFeatures.
  ///
  /// In en, this message translates to:
  /// **'Product features'**
  String get creatorFeatures;

  /// No description provided for @creatorSpecs.
  ///
  /// In en, this message translates to:
  /// **'Material or specifications (optional)'**
  String get creatorSpecs;

  /// No description provided for @creatorPlatform.
  ///
  /// In en, this message translates to:
  /// **'Selling platform'**
  String get creatorPlatform;

  /// No description provided for @creatorBlog.
  ///
  /// In en, this message translates to:
  /// **'Blog topic'**
  String get creatorBlog;

  /// No description provided for @creatorVideo.
  ///
  /// In en, this message translates to:
  /// **'Video topic'**
  String get creatorVideo;

  /// No description provided for @creatorStyle.
  ///
  /// In en, this message translates to:
  /// **'Content style'**
  String get creatorStyle;

  /// No description provided for @creatorVideoStyle.
  ///
  /// In en, this message translates to:
  /// **'Video style'**
  String get creatorVideoStyle;

  /// No description provided for @creatorHow.
  ///
  /// In en, this message translates to:
  /// **'How-to guide'**
  String get creatorHow;

  /// No description provided for @creatorEducational.
  ///
  /// In en, this message translates to:
  /// **'Educational'**
  String get creatorEducational;

  /// No description provided for @creatorList.
  ///
  /// In en, this message translates to:
  /// **'List article'**
  String get creatorList;

  /// No description provided for @creatorOpinion.
  ///
  /// In en, this message translates to:
  /// **'Opinion'**
  String get creatorOpinion;

  /// No description provided for @creatorStory.
  ///
  /// In en, this message translates to:
  /// **'Storytelling'**
  String get creatorStory;

  /// No description provided for @creatorTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tutorial'**
  String get creatorTutorial;

  /// No description provided for @creatorVlog.
  ///
  /// In en, this message translates to:
  /// **'Vlog'**
  String get creatorVlog;

  /// No description provided for @creatorReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get creatorReview;

  /// No description provided for @creatorExplainer.
  ///
  /// In en, this message translates to:
  /// **'Explainer'**
  String get creatorExplainer;

  /// No description provided for @creatorInterview.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get creatorInterview;

  /// No description provided for @creatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Product title'**
  String get creatorTitle;

  /// No description provided for @creatorShort.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get creatorShort;

  /// No description provided for @creatorDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed description'**
  String get creatorDetailed;

  /// No description provided for @creatorKey.
  ///
  /// In en, this message translates to:
  /// **'Key features'**
  String get creatorKey;

  /// No description provided for @creatorKeywords.
  ///
  /// In en, this message translates to:
  /// **'Suggested search keywords'**
  String get creatorKeywords;

  /// No description provided for @creatorSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Title idea'**
  String get creatorSuggestion;

  /// No description provided for @creatorIntro.
  ///
  /// In en, this message translates to:
  /// **'Introduction idea'**
  String get creatorIntro;

  /// No description provided for @creatorOutline.
  ///
  /// In en, this message translates to:
  /// **'Heading outline'**
  String get creatorOutline;

  /// No description provided for @creatorFaq.
  ///
  /// In en, this message translates to:
  /// **'Suggested FAQs'**
  String get creatorFaq;

  /// No description provided for @creatorDescription.
  ///
  /// In en, this message translates to:
  /// **'Video description'**
  String get creatorDescription;

  /// No description provided for @creatorChapters.
  ///
  /// In en, this message translates to:
  /// **'Suggested chapters'**
  String get creatorChapters;

  /// No description provided for @creatorTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get creatorTags;

  /// No description provided for @creatorProductNotice.
  ///
  /// In en, this message translates to:
  /// **'Check all claims against the product specifications before publishing.'**
  String get creatorProductNotice;

  /// No description provided for @creatorBlogNotice.
  ///
  /// In en, this message translates to:
  /// **'These ideas do not use verified search volume or ranking data.'**
  String get creatorBlogNotice;

  /// No description provided for @creatorVideoNotice.
  ///
  /// In en, this message translates to:
  /// **'Review chapters against your video. Views are not guaranteed.'**
  String get creatorVideoNotice;

  /// No description provided for @marketPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get marketPlatform;

  /// No description provided for @marketEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji preference'**
  String get marketEmoji;

  /// No description provided for @marketNone.
  ///
  /// In en, this message translates to:
  /// **'No emojis'**
  String get marketNone;

  /// No description provided for @marketLight.
  ///
  /// In en, this message translates to:
  /// **'One or two'**
  String get marketLight;

  /// No description provided for @marketExpressive.
  ///
  /// In en, this message translates to:
  /// **'Expressive'**
  String get marketExpressive;

  /// No description provided for @marketCount.
  ///
  /// In en, this message translates to:
  /// **'Number of hashtags'**
  String get marketCount;

  /// No description provided for @marketTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic or caption'**
  String get marketTopic;

  /// No description provided for @marketProduct.
  ///
  /// In en, this message translates to:
  /// **'Product or service'**
  String get marketProduct;

  /// No description provided for @marketAudience.
  ///
  /// In en, this message translates to:
  /// **'Target audience'**
  String get marketAudience;

  /// No description provided for @marketBenefit.
  ///
  /// In en, this message translates to:
  /// **'Main benefit'**
  String get marketBenefit;

  /// No description provided for @marketCta.
  ///
  /// In en, this message translates to:
  /// **'Call to action'**
  String get marketCta;

  /// No description provided for @marketOptional.
  ///
  /// In en, this message translates to:
  /// **'Call to action (optional)'**
  String get marketOptional;

  /// No description provided for @marketVariation.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get marketVariation;

  /// No description provided for @marketGeneral.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get marketGeneral;

  /// No description provided for @marketNiche.
  ///
  /// In en, this message translates to:
  /// **'Specialized tags'**
  String get marketNiche;

  /// No description provided for @marketTags.
  ///
  /// In en, this message translates to:
  /// **'Copy hashtags'**
  String get marketTags;

  /// No description provided for @marketHeadline.
  ///
  /// In en, this message translates to:
  /// **'Headline'**
  String get marketHeadline;

  /// No description provided for @marketPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary copy'**
  String get marketPrimary;

  /// No description provided for @marketAlternative.
  ///
  /// In en, this message translates to:
  /// **'Short alternative'**
  String get marketAlternative;

  /// No description provided for @marketNotice.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are based on your topic. Live trends have not been checked.'**
  String get marketNotice;

  /// No description provided for @marketReview.
  ///
  /// In en, this message translates to:
  /// **'Check that you can support every claim before publishing.'**
  String get marketReview;

  /// No description provided for @commType.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get commType;

  /// No description provided for @commRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient role (optional)'**
  String get commRecipient;

  /// No description provided for @commPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get commPurpose;

  /// No description provided for @commPoints.
  ///
  /// In en, this message translates to:
  /// **'Key points (optional)'**
  String get commPoints;

  /// No description provided for @commIncoming.
  ///
  /// In en, this message translates to:
  /// **'Paste a message or email'**
  String get commIncoming;

  /// No description provided for @commGuidance.
  ///
  /// In en, this message translates to:
  /// **'What should the reply say? (optional)'**
  String get commGuidance;

  /// No description provided for @commPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only the text you provide is used. Nothing is sent to recipients.'**
  String get commPrivacy;

  /// No description provided for @commJob.
  ///
  /// In en, this message translates to:
  /// **'Job application'**
  String get commJob;

  /// No description provided for @commLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave request'**
  String get commLeave;

  /// No description provided for @commFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get commFollow;

  /// No description provided for @commComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get commComplaint;

  /// No description provided for @commSupport.
  ///
  /// In en, this message translates to:
  /// **'Customer support'**
  String get commSupport;

  /// No description provided for @commSales.
  ///
  /// In en, this message translates to:
  /// **'Sales email'**
  String get commSales;

  /// No description provided for @commThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank-you email'**
  String get commThanks;

  /// No description provided for @commFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal letter'**
  String get commFormal;

  /// No description provided for @commApplication.
  ///
  /// In en, this message translates to:
  /// **'Leave application'**
  String get commApplication;

  /// No description provided for @commEducation.
  ///
  /// In en, this message translates to:
  /// **'School or college application'**
  String get commEducation;

  /// No description provided for @commOffice.
  ///
  /// In en, this message translates to:
  /// **'Office application'**
  String get commOffice;

  /// No description provided for @commComplaintLetter.
  ///
  /// In en, this message translates to:
  /// **'Complaint letter'**
  String get commComplaintLetter;

  /// No description provided for @commRequest.
  ///
  /// In en, this message translates to:
  /// **'Request letter'**
  String get commRequest;

  /// No description provided for @commPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite'**
  String get commPolite;

  /// No description provided for @commWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp business message'**
  String get commWhatsapp;

  /// No description provided for @commCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer response'**
  String get commCustomer;

  /// No description provided for @commTeam.
  ///
  /// In en, this message translates to:
  /// **'Team announcement'**
  String get commTeam;

  /// No description provided for @commMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting request'**
  String get commMeeting;

  /// No description provided for @commSender.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get commSender;

  /// No description provided for @commAddress.
  ///
  /// In en, this message translates to:
  /// **'Your address (optional)'**
  String get commAddress;

  /// No description provided for @commDestination.
  ///
  /// In en, this message translates to:
  /// **'Recipient address (optional)'**
  String get commDestination;

  /// No description provided for @commDate.
  ///
  /// In en, this message translates to:
  /// **'Letter date (optional)'**
  String get commDate;

  /// No description provided for @commSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get commSubject;

  /// No description provided for @commAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative subject'**
  String get commAlternative;

  /// No description provided for @commBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get commBody;

  /// No description provided for @commCopySubject.
  ///
  /// In en, this message translates to:
  /// **'Copy subject'**
  String get commCopySubject;

  /// No description provided for @commCopyBody.
  ///
  /// In en, this message translates to:
  /// **'Copy body'**
  String get commCopyBody;

  /// No description provided for @commReview.
  ///
  /// In en, this message translates to:
  /// **'Check details and replace any placeholders before sharing.'**
  String get commReview;

  /// No description provided for @commDraft.
  ///
  /// In en, this message translates to:
  /// **'Prepare a draft'**
  String get commDraft;

  /// No description provided for @summaryFormat.
  ///
  /// In en, this message translates to:
  /// **'Summary format'**
  String get summaryFormat;

  /// No description provided for @summaryShort.
  ///
  /// In en, this message translates to:
  /// **'Short summary'**
  String get summaryShort;

  /// No description provided for @summaryDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed summary'**
  String get summaryDetailed;

  /// No description provided for @summaryBullets.
  ///
  /// In en, this message translates to:
  /// **'Bullet points'**
  String get summaryBullets;

  /// No description provided for @summaryTakeaways.
  ///
  /// In en, this message translates to:
  /// **'Key takeaways'**
  String get summaryTakeaways;

  /// No description provided for @summaryExecutive.
  ///
  /// In en, this message translates to:
  /// **'Executive summary'**
  String get summaryExecutive;

  /// No description provided for @summaryStudent.
  ///
  /// In en, this message translates to:
  /// **'Student-friendly summary'**
  String get summaryStudent;

  /// No description provided for @summarySource.
  ///
  /// In en, this message translates to:
  /// **'Source type'**
  String get summarySource;

  /// No description provided for @summarySentence.
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get summarySentence;

  /// No description provided for @summaryNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get summaryNotes;

  /// No description provided for @summaryOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get summaryOutline;

  /// No description provided for @summaryMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get summaryMessage;

  /// No description provided for @summaryCaption.
  ///
  /// In en, this message translates to:
  /// **'Social caption'**
  String get summaryCaption;

  /// No description provided for @summaryParagraph.
  ///
  /// In en, this message translates to:
  /// **'Long paragraph'**
  String get summaryParagraph;

  /// No description provided for @summaryTarget.
  ///
  /// In en, this message translates to:
  /// **'Approximate length'**
  String get summaryTarget;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get summaryTitle;

  /// No description provided for @summaryBody.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryBody;

  /// No description provided for @summaryPoints.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get summaryPoints;

  /// No description provided for @summaryActions.
  ///
  /// In en, this message translates to:
  /// **'Suggested actions'**
  String get summaryActions;

  /// No description provided for @summaryCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get summaryCopy;

  /// No description provided for @summaryCheck.
  ///
  /// In en, this message translates to:
  /// **'AI summary based on the supplied text. Check details against the original.'**
  String get summaryCheck;

  /// No description provided for @summarySend.
  ///
  /// In en, this message translates to:
  /// **'Summarize in Writing Lab'**
  String get summarySend;

  /// No description provided for @summaryPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Review or paste text here. Text is sent only when you generate.'**
  String get summaryPrivacy;

  /// No description provided for @improvePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous result. Generate again to apply the current text and settings.'**
  String get improvePrevious;

  /// No description provided for @improveUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get improveUndo;

  /// No description provided for @improveOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original text'**
  String get improveOriginal;

  /// No description provided for @improveCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get improveCharacters;

  /// No description provided for @improveWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get improveWords;

  /// No description provided for @improvePreference.
  ///
  /// In en, this message translates to:
  /// **'Correction preference'**
  String get improvePreference;

  /// No description provided for @improveMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get improveMinimal;

  /// No description provided for @improveStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get improveStandard;

  /// No description provided for @improveThorough.
  ///
  /// In en, this message translates to:
  /// **'Thorough'**
  String get improveThorough;

  /// No description provided for @improveStyle.
  ///
  /// In en, this message translates to:
  /// **'Rewrite style'**
  String get improveStyle;

  /// No description provided for @improveSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get improveSimple;

  /// No description provided for @improveCreative.
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get improveCreative;

  /// No description provided for @improveAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get improveAcademic;

  /// No description provided for @improveShorter.
  ///
  /// In en, this message translates to:
  /// **'Shorter'**
  String get improveShorter;

  /// No description provided for @improveDetailed.
  ///
  /// In en, this message translates to:
  /// **'More detailed'**
  String get improveDetailed;

  /// No description provided for @improveCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get improveCasual;

  /// No description provided for @improvePersuasive.
  ///
  /// In en, this message translates to:
  /// **'Persuasive'**
  String get improvePersuasive;

  /// No description provided for @improveEmpathetic.
  ///
  /// In en, this message translates to:
  /// **'Empathetic'**
  String get improveEmpathetic;

  /// No description provided for @improveConfident.
  ///
  /// In en, this message translates to:
  /// **'Confident'**
  String get improveConfident;

  /// No description provided for @improveExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get improveExpand;

  /// No description provided for @improveShorten.
  ///
  /// In en, this message translates to:
  /// **'Shorten'**
  String get improveShorten;

  /// No description provided for @improveBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get improveBefore;

  /// No description provided for @improveAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get improveAfter;

  /// No description provided for @improveReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace original'**
  String get improveReplace;

  /// No description provided for @improveCheck.
  ///
  /// In en, this message translates to:
  /// **'Review the meaning and details before replacing your original.'**
  String get improveCheck;

  /// No description provided for @improveCorrections.
  ///
  /// In en, this message translates to:
  /// **'Important corrections'**
  String get improveCorrections;

  /// No description provided for @improveReadability.
  ///
  /// In en, this message translates to:
  /// **'Readability suggestions'**
  String get improveReadability;

  /// No description provided for @improveUnchanged.
  ///
  /// In en, this message translates to:
  /// **'No changes suggested'**
  String get improveUnchanged;

  /// No description provided for @improveDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard your edits and generate again?'**
  String get improveDiscard;

  /// No description provided for @improveReplaced.
  ///
  /// In en, this message translates to:
  /// **'Original text replaced'**
  String get improveReplaced;

  /// No description provided for @improveLimit.
  ///
  /// In en, this message translates to:
  /// **'Leave room for expansion by entering fewer than 4,000 characters.'**
  String get improveLimit;

  /// No description provided for @writerTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get writerTopic;

  /// No description provided for @writerType.
  ///
  /// In en, this message translates to:
  /// **'Content type'**
  String get writerType;

  /// No description provided for @writerArticle.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get writerArticle;

  /// No description provided for @writerParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get writerParagraph;

  /// No description provided for @writerIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get writerIntroduction;

  /// No description provided for @writerConclusion.
  ///
  /// In en, this message translates to:
  /// **'Conclusion'**
  String get writerConclusion;

  /// No description provided for @writerProduct.
  ///
  /// In en, this message translates to:
  /// **'Product content'**
  String get writerProduct;

  /// No description provided for @writerWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website content'**
  String get writerWebsite;

  /// No description provided for @writerInfo.
  ///
  /// In en, this message translates to:
  /// **'Informational content'**
  String get writerInfo;

  /// No description provided for @writerPromo.
  ///
  /// In en, this message translates to:
  /// **'Promotional content'**
  String get writerPromo;

  /// No description provided for @writerKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords (optional)'**
  String get writerKeywords;

  /// No description provided for @writerInstructions.
  ///
  /// In en, this message translates to:
  /// **'Additional instructions (optional)'**
  String get writerInstructions;

  /// No description provided for @writerBrief.
  ///
  /// In en, this message translates to:
  /// **'Plan your draft'**
  String get writerBrief;

  /// No description provided for @writerCost.
  ///
  /// In en, this message translates to:
  /// **'Credits per generation'**
  String get writerCost;

  /// No description provided for @writerRetry.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get writerRetry;

  /// No description provided for @writerAlternate.
  ///
  /// In en, this message translates to:
  /// **'Alternative title'**
  String get writerAlternate;

  /// No description provided for @writerTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested title'**
  String get writerTitle;

  /// No description provided for @writerBody.
  ///
  /// In en, this message translates to:
  /// **'Generated content'**
  String get writerBody;

  /// No description provided for @writerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit result'**
  String get writerEdit;

  /// No description provided for @writerPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get writerPreview;

  /// No description provided for @writerSave.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get writerSave;

  /// No description provided for @writerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open saved draft'**
  String get writerOpen;

  /// No description provided for @writerSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device'**
  String get writerSaved;

  /// No description provided for @writerMissing.
  ///
  /// In en, this message translates to:
  /// **'No draft saved on this device'**
  String get writerMissing;

  /// No description provided for @writerReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace the saved draft on this device?'**
  String get writerReplace;

  /// No description provided for @writerError.
  ///
  /// In en, this message translates to:
  /// **'Could not access the saved draft.'**
  String get writerError;

  /// No description provided for @writerReview.
  ///
  /// In en, this message translates to:
  /// **'Check facts and sources before publishing.'**
  String get writerReview;

  /// No description provided for @writingGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get writingGenerate;

  /// No description provided for @writingInput.
  ///
  /// In en, this message translates to:
  /// **'Text or brief'**
  String get writingInput;

  /// No description provided for @writingAudience.
  ///
  /// In en, this message translates to:
  /// **'Audience (optional)'**
  String get writingAudience;

  /// No description provided for @writingContext.
  ///
  /// In en, this message translates to:
  /// **'Context (optional)'**
  String get writingContext;

  /// No description provided for @writingTone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get writingTone;

  /// No description provided for @writingLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get writingLength;

  /// No description provided for @writingNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get writingNeutral;

  /// No description provided for @writingFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get writingFormal;

  /// No description provided for @writingFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get writingFriendly;

  /// No description provided for @writingProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get writingProfessional;

  /// No description provided for @writingShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get writingShort;

  /// No description provided for @writingMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get writingMedium;

  /// No description provided for @writingLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get writingLong;

  /// No description provided for @writingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm generation. Retry unchanged to avoid a second charge.'**
  String get writingFailed;

  /// No description provided for @writingDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already completed. No additional charge.'**
  String get writingDuplicate;

  /// No description provided for @writingLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit or request limit reached.'**
  String get writingLimit;

  /// No description provided for @writingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check your input and shorten the text or options.'**
  String get writingInvalid;

  /// No description provided for @writingPreview.
  ///
  /// In en, this message translates to:
  /// **'Development preview'**
  String get writingPreview;

  /// No description provided for @writingUsed.
  ///
  /// In en, this message translates to:
  /// **'Credits used'**
  String get writingUsed;

  /// No description provided for @writingSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get writingSuggestions;

  /// No description provided for @writingTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Writing Lab'**
  String get writingTitle;

  /// No description provided for @writingHero.
  ///
  /// In en, this message translates to:
  /// **'From first idea to final draft'**
  String get writingHero;

  /// No description provided for @writingIntro.
  ///
  /// In en, this message translates to:
  /// **'Explore 20 tools for writing, editing and translation.'**
  String get writingIntro;

  /// No description provided for @writingEditing.
  ///
  /// In en, this message translates to:
  /// **'Writing & Editing'**
  String get writingEditing;

  /// No description provided for @writingCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get writingCommunication;

  /// No description provided for @writingMarketing.
  ///
  /// In en, this message translates to:
  /// **'Social Media & Marketing'**
  String get writingMarketing;

  /// No description provided for @writingCreative.
  ///
  /// In en, this message translates to:
  /// **'Language & Creative Writing'**
  String get writingCreative;

  /// No description provided for @writingBalance.
  ///
  /// In en, this message translates to:
  /// **'AI credits'**
  String get writingBalance;

  /// No description provided for @writingOffline.
  ///
  /// In en, this message translates to:
  /// **'Balance unavailable'**
  String get writingOffline;

  /// No description provided for @writingLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your AI credits'**
  String get writingLogin;

  /// No description provided for @writingSearch.
  ///
  /// In en, this message translates to:
  /// **'Search writing tools'**
  String get writingSearch;

  /// No description provided for @writingAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get writingAll;

  /// No description provided for @writingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get writingSoon;

  /// No description provided for @writingEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimated credits'**
  String get writingEstimate;

  /// No description provided for @writingRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get writingRecent;

  /// No description provided for @writingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your writing activity will appear here.'**
  String get writingEmpty;

  /// No description provided for @writingNone.
  ///
  /// In en, this message translates to:
  /// **'No matching tools'**
  String get writingNone;

  /// No description provided for @writingReset.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get writingReset;

  /// No description provided for @writingContentWriter.
  ///
  /// In en, this message translates to:
  /// **'AI Content Writer'**
  String get writingContentWriter;

  /// No description provided for @writingContentWriterHint.
  ///
  /// In en, this message translates to:
  /// **'Draft an article from a brief.'**
  String get writingContentWriterHint;

  /// No description provided for @writingGrammarCorrector.
  ///
  /// In en, this message translates to:
  /// **'Grammar & Spelling Corrector'**
  String get writingGrammarCorrector;

  /// No description provided for @writingGrammarCorrectorHint.
  ///
  /// In en, this message translates to:
  /// **'Fix grammar, spelling and punctuation.'**
  String get writingGrammarCorrectorHint;

  /// No description provided for @writingTextRewriter.
  ///
  /// In en, this message translates to:
  /// **'Text Rewriter & Paraphraser'**
  String get writingTextRewriter;

  /// No description provided for @writingTextRewriterHint.
  ///
  /// In en, this message translates to:
  /// **'Rephrase text while keeping its meaning.'**
  String get writingTextRewriterHint;

  /// No description provided for @writingTextSummarizer.
  ///
  /// In en, this message translates to:
  /// **'Text Summarizer'**
  String get writingTextSummarizer;

  /// No description provided for @writingTextSummarizerHint.
  ///
  /// In en, this message translates to:
  /// **'Extract the main ideas from a passage.'**
  String get writingTextSummarizerHint;

  /// No description provided for @writingTextResizer.
  ///
  /// In en, this message translates to:
  /// **'Text Expander & Shortener'**
  String get writingTextResizer;

  /// No description provided for @writingTextResizerHint.
  ///
  /// In en, this message translates to:
  /// **'Add detail or trim a draft.'**
  String get writingTextResizerHint;

  /// No description provided for @writingToneChanger.
  ///
  /// In en, this message translates to:
  /// **'Tone Changer'**
  String get writingToneChanger;

  /// No description provided for @writingToneChangerHint.
  ///
  /// In en, this message translates to:
  /// **'Adapt your voice to your audience.'**
  String get writingToneChangerHint;

  /// No description provided for @writingEmailWriter.
  ///
  /// In en, this message translates to:
  /// **'AI Email Writer'**
  String get writingEmailWriter;

  /// No description provided for @writingEmailWriterHint.
  ///
  /// In en, this message translates to:
  /// **'Turn notes into a polished email.'**
  String get writingEmailWriterHint;

  /// No description provided for @writingLetterWriter.
  ///
  /// In en, this message translates to:
  /// **'Letter & Application Writer'**
  String get writingLetterWriter;

  /// No description provided for @writingLetterWriterHint.
  ///
  /// In en, this message translates to:
  /// **'Prepare a formal letter or application.'**
  String get writingLetterWriterHint;

  /// No description provided for @writingReplyGenerator.
  ///
  /// In en, this message translates to:
  /// **'AI Reply Generator'**
  String get writingReplyGenerator;

  /// No description provided for @writingReplyGeneratorHint.
  ///
  /// In en, this message translates to:
  /// **'Draft a reply that fits the conversation.'**
  String get writingReplyGeneratorHint;

  /// No description provided for @writingProfessionalMessage.
  ///
  /// In en, this message translates to:
  /// **'Professional Message Writer'**
  String get writingProfessionalMessage;

  /// No description provided for @writingProfessionalMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write clear workplace updates.'**
  String get writingProfessionalMessageHint;

  /// No description provided for @writingCaptionGenerator.
  ///
  /// In en, this message translates to:
  /// **'Caption Generator'**
  String get writingCaptionGenerator;

  /// No description provided for @writingCaptionGeneratorHint.
  ///
  /// In en, this message translates to:
  /// **'Write captions for social posts.'**
  String get writingCaptionGeneratorHint;

  /// No description provided for @writingHashtagGenerator.
  ///
  /// In en, this message translates to:
  /// **'Hashtag Generator'**
  String get writingHashtagGenerator;

  /// No description provided for @writingHashtagGeneratorHint.
  ///
  /// In en, this message translates to:
  /// **'Find relevant tags for a topic.'**
  String get writingHashtagGeneratorHint;

  /// No description provided for @writingProductDescription.
  ///
  /// In en, this message translates to:
  /// **'Product Description Generator'**
  String get writingProductDescription;

  /// No description provided for @writingProductDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Turn features into buyer benefits.'**
  String get writingProductDescriptionHint;

  /// No description provided for @writingAdCopy.
  ///
  /// In en, this message translates to:
  /// **'Advertisement Copy Generator'**
  String get writingAdCopy;

  /// No description provided for @writingAdCopyHint.
  ///
  /// In en, this message translates to:
  /// **'Draft a headline and call to action.'**
  String get writingAdCopyHint;

  /// No description provided for @writingBlogOutline.
  ///
  /// In en, this message translates to:
  /// **'Blog Title & Outline Generator'**
  String get writingBlogOutline;

  /// No description provided for @writingBlogOutlineHint.
  ///
  /// In en, this message translates to:
  /// **'Organize a topic into blog sections.'**
  String get writingBlogOutlineHint;

  /// No description provided for @writingYoutubeMetadata.
  ///
  /// In en, this message translates to:
  /// **'YouTube Title & Description Generator'**
  String get writingYoutubeMetadata;

  /// No description provided for @writingYoutubeMetadataHint.
  ///
  /// In en, this message translates to:
  /// **'Introduce a video to viewers.'**
  String get writingYoutubeMetadataHint;

  /// No description provided for @writingTranslator.
  ///
  /// In en, this message translates to:
  /// **'AI Translator'**
  String get writingTranslator;

  /// No description provided for @writingTranslatorHint.
  ///
  /// In en, this message translates to:
  /// **'Translate text across languages.'**
  String get writingTranslatorHint;

  /// No description provided for @writingStoryScript.
  ///
  /// In en, this message translates to:
  /// **'Story & Script Writer'**
  String get writingStoryScript;

  /// No description provided for @writingStoryScriptHint.
  ///
  /// In en, this message translates to:
  /// **'Develop a premise into scenes.'**
  String get writingStoryScriptHint;

  /// No description provided for @writingSpeechPresentation.
  ///
  /// In en, this message translates to:
  /// **'Speech & Presentation Writer'**
  String get writingSpeechPresentation;

  /// No description provided for @writingSpeechPresentationHint.
  ///
  /// In en, this message translates to:
  /// **'Shape talking points into a speech.'**
  String get writingSpeechPresentationHint;

  /// No description provided for @writingBioGenerator.
  ///
  /// In en, this message translates to:
  /// **'Bio & About Me Generator'**
  String get writingBioGenerator;

  /// No description provided for @writingBioGeneratorHint.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself in a short profile.'**
  String get writingBioGeneratorHint;

  /// Application brand name
  ///
  /// In en, this message translates to:
  /// **'TechHub+'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your Everyday Digital Toolkit.'**
  String get tagline;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @bengali.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get bengali;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get hindi;

  /// No description provided for @designSystemPreview.
  ///
  /// In en, this message translates to:
  /// **'Design System Preview'**
  String get designSystemPreview;

  /// No description provided for @typographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Typography Scale'**
  String get typographyTitle;

  /// No description provided for @colorPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand Color Palette'**
  String get colorPaletteTitle;

  /// No description provided for @buttonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buttons & Feedback'**
  String get buttonsTitle;

  /// No description provided for @inputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Fields'**
  String get inputsTitle;

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cards & States'**
  String get cardsTitle;

  /// No description provided for @primaryButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Action'**
  String get primaryButtonLabel;

  /// No description provided for @secondaryButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary Action'**
  String get secondaryButtonLabel;

  /// No description provided for @inputHint.
  ///
  /// In en, this message translates to:
  /// **'Search tools, PDFs, or calculators'**
  String get inputHint;

  /// No description provided for @inputLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Input'**
  String get inputLabel;

  /// No description provided for @sampleCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline PDF & Image Suite'**
  String get sampleCardTitle;

  /// No description provided for @sampleCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast, private on-device processing with zero uploads.'**
  String get sampleCardSubtitle;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent items yet'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools you open or favorite will appear here for quick access.'**
  String get emptyStateSubtitle;

  /// No description provided for @initializingApp.
  ///
  /// In en, this message translates to:
  /// **'Preparing your toolkit...'**
  String get initializingApp;

  /// No description provided for @initializationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not start TechHub+'**
  String get initializationErrorTitle;

  /// No description provided for @initializationErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local settings failed to load. Please retry.'**
  String get initializationErrorSubtitle;

  /// No description provided for @welcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeGreeting;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast, privacy-first tools ready on your device'**
  String get welcomeSubtitle;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications will be available in a future release.'**
  String get notificationsUnavailable;

  /// No description provided for @featuredBannerBadge.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE-FIRST'**
  String get featuredBannerBadge;

  /// No description provided for @featuredBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Private Mobile Toolbox'**
  String get featuredBannerTitle;

  /// No description provided for @featuredBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDF, image, QR, and everyday utilities designed to run locally without uploads.'**
  String get featuredBannerSubtitle;

  /// No description provided for @exploreTools.
  ///
  /// In en, this message translates to:
  /// **'Explore Tools'**
  String get exploreTools;

  /// No description provided for @popularTools.
  ///
  /// In en, this message translates to:
  /// **'Popular Tools'**
  String get popularTools;

  /// No description provided for @toolCategories.
  ///
  /// In en, this message translates to:
  /// **'Tool Categories'**
  String get toolCategories;

  /// No description provided for @recentlyUsed.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get recentlyUsed;

  /// No description provided for @noRecentToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent tools yet'**
  String get noRecentToolsTitle;

  /// No description provided for @noRecentToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tools you run successfully will appear here.'**
  String get noRecentToolsSubtitle;

  /// No description provided for @premiumPromoTitle.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ Pro (Coming Soon)'**
  String get premiumPromoTitle;

  /// No description provided for @premiumPromoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI tools, cloud sync, and ad-free pro packs will launch after core utilities.'**
  String get premiumPromoSubtitle;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn More'**
  String get learnMore;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @searchToolsHint.
  ///
  /// In en, this message translates to:
  /// **'Search PDF, image, QR, or smart tools...'**
  String get searchToolsHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently Added'**
  String get recentlyAdded;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching tools'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear the active category filter.'**
  String get emptySearchSubtitle;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @demoCatalogNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview catalog — live backend sync starts in Phase 6.'**
  String get demoCatalogNotice;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineReady;

  /// No description provided for @onlineRequired.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineRequired;

  /// No description provided for @premiumLabel.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get premiumLabel;

  /// No description provided for @previewNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Tool Execution Coming Soon'**
  String get previewNoticeTitle;

  /// No description provided for @previewNoticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is a UI shell preview. Local utility engines and backend APIs will be wired in upcoming phases.'**
  String get previewNoticeSubtitle;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @toolNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Tool not found'**
  String get toolNotFoundTitle;

  /// No description provided for @toolNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The requested tool link is unavailable or invalid.'**
  String get toolNotFoundSubtitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorite tools yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any tool card to keep it handy here.'**
  String get favoritesEmptySubtitle;

  /// No description provided for @browseTools.
  ///
  /// In en, this message translates to:
  /// **'Browse Tools'**
  String get browseTools;

  /// No description provided for @favoritesPreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview mode: favorites are stored in memory until offline cache and account sync are added.'**
  String get favoritesPreviewNotice;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @addedToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavorites;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @guestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Using TechHub+ locally without an account'**
  String get guestSubtitle;

  /// No description provided for @accountSignInPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Account & Sync'**
  String get accountSignInPlaceholder;

  /// No description provided for @accountSignInComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Sign-in and cloud backup will be available in Phase 5.'**
  String get accountSignInComingSoon;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @aboutTechHub.
  ///
  /// In en, this message translates to:
  /// **'About TechHub+'**
  String get aboutTechHub;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0 (Shell Preview)'**
  String get appVersionLabel;

  /// No description provided for @privacySummary.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ processes local files on your device wherever possible. Online features (such as AI tools and cloud sync) will request explicit action when integrated.'**
  String get privacySummary;

  /// No description provided for @termsSummary.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ utilities are provided for everyday productivity. Licensed media, offers, and recovery guides follow platform storage rules and copyright policies.'**
  String get termsSummary;

  /// No description provided for @aboutSummary.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ brings PDF tools, image utilities, QR tools, calculators, guides, and optional AI utilities together in one clean, privacy-focused app.'**
  String get aboutSummary;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The requested route does not exist in TechHub+.'**
  String get pageNotFoundSubtitle;

  /// No description provided for @catPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF Tools'**
  String get catPdf;

  /// No description provided for @catImage.
  ///
  /// In en, this message translates to:
  /// **'Image Tools'**
  String get catImage;

  /// No description provided for @catQr.
  ///
  /// In en, this message translates to:
  /// **'QR & Barcode'**
  String get catQr;

  /// No description provided for @catEveryday.
  ///
  /// In en, this message translates to:
  /// **'Smart Tools'**
  String get catEveryday;

  /// No description provided for @catGuides.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get catGuides;

  /// No description provided for @catAi.
  ///
  /// In en, this message translates to:
  /// **'AI Utilities'**
  String get catAi;

  /// No description provided for @toolsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tools'**
  String toolsCount(int count);

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @welcomeBackAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign in to TechHub+'**
  String get welcomeBackAuth;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access cloud sync, AI credits, and your saved tools.'**
  String get loginSubtitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a free TechHub+ account using your email.'**
  String get registerSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get confirmPasswordHint;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get fullNameHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'New to TechHub+? Create Account'**
  String get noAccountYet;

  /// No description provided for @agreeTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms & Conditions and Privacy Policy.'**
  String get agreeTermsLabel;

  /// No description provided for @mustAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms & Conditions and Privacy Policy.'**
  String get mustAgreeTerms;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordMinLength;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get fullNameRequired;

  /// No description provided for @fullNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get fullNameMinLength;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You can continue using offline tools as a guest after logging out.'**
  String get logoutConfirmMessage;

  /// No description provided for @loggedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Signed out safely.'**
  String get loggedOutMessage;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account Permanently?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your TechHub+ account and all synced cloud data.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @accountDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account and synced data have been deleted.'**
  String get accountDeletedMessage;

  /// No description provided for @authenticatedStatus.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get authenticatedStatus;

  /// No description provided for @guestModeBadge.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestModeBadge;

  /// No description provided for @memberBadge.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberBadge;

  /// No description provided for @accountDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetailsTitle;

  /// No description provided for @accountEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmailLabel;

  /// No description provided for @accountRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Role'**
  String get accountRoleLabel;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get sessionExpiredMessage;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authEmailConflict.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authEmailConflict;

  /// No description provided for @authRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authRateLimited;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Check your connection and retry.'**
  String get authNetworkError;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Authentication could not be completed. Please try again.'**
  String get authGenericError;

  /// No description provided for @welcomeUserGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String welcomeUserGreeting(String name);

  /// No description provided for @featuredTools.
  ///
  /// In en, this message translates to:
  /// **'Featured Tools'**
  String get featuredTools;

  /// No description provided for @hybridMode.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get hybridMode;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResultsTitle;

  /// No description provided for @noToolsAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'No tools available'**
  String get noToolsAvailableTitle;

  /// No description provided for @noToolsAvailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The catalog is currently empty. Pull down or retry to check again.'**
  String get noToolsAvailableSubtitle;

  /// No description provided for @catalogLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load catalog'**
  String get catalogLoadErrorTitle;

  /// No description provided for @toolDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tool Details'**
  String get toolDetailsTitle;

  /// No description provided for @minAppVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum App Version'**
  String get minAppVersionLabel;

  /// No description provided for @executionModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Execution Mode'**
  String get executionModeLabel;

  /// No description provided for @featuredTagLabel.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featuredTagLabel;

  /// No description provided for @clientSearchNotice.
  ///
  /// In en, this message translates to:
  /// **'Connected to live catalog; search filters fetched tools by name and description.'**
  String get clientSearchNotice;

  /// No description provided for @favoritesSyncDeferredNotice.
  ///
  /// In en, this message translates to:
  /// **'Favorite syncing with your TechHub+ account will arrive in a future phase.'**
  String get favoritesSyncDeferredNotice;

  /// No description provided for @calculateAction.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculateAction;

  /// No description provided for @generateQrAction.
  ///
  /// In en, this message translates to:
  /// **'Generate QR Code'**
  String get generateQrAction;

  /// No description provided for @compressImageAction.
  ///
  /// In en, this message translates to:
  /// **'Compress Image'**
  String get compressImageAction;

  /// No description provided for @resetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAction;

  /// No description provided for @copyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyAction;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard.'**
  String get copiedToClipboard;

  /// No description provided for @clearHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearHistoryAction;

  /// No description provided for @resultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultLabel;

  /// No description provided for @localExecutionReadyBadge.
  ///
  /// In en, this message translates to:
  /// **'Works Offline'**
  String get localExecutionReadyBadge;

  /// No description provided for @validationInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive amount.'**
  String get validationInvalidAmount;

  /// No description provided for @validationInvalidTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Enter a tax percentage between 0 and 100.'**
  String get validationInvalidTaxRate;

  /// No description provided for @validationInvalidUpiId.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid UPI ID (e.g. name@bank).'**
  String get validationInvalidUpiId;

  /// No description provided for @validationInvalidPayeeName.
  ///
  /// In en, this message translates to:
  /// **'Enter the recipient name.'**
  String get validationInvalidPayeeName;

  /// No description provided for @validationInvalidNote.
  ///
  /// In en, this message translates to:
  /// **'Note must be 80 characters or fewer.'**
  String get validationInvalidNote;

  /// No description provided for @validationInvalidWifiSsid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Wi-Fi network name (1–32 bytes).'**
  String get validationInvalidWifiSsid;

  /// No description provided for @validationMissingWifiPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is required for secured Wi-Fi.'**
  String get validationMissingWifiPassword;

  /// No description provided for @validationWeakWifiPassword.
  ///
  /// In en, this message translates to:
  /// **'Password does not meet security length rules.'**
  String get validationWeakWifiPassword;

  /// No description provided for @validationInvalidNoteInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a note title or body before saving.'**
  String get validationInvalidNoteInput;

  /// No description provided for @validationMissingFile.
  ///
  /// In en, this message translates to:
  /// **'Select a valid image file first.'**
  String get validationMissingFile;

  /// No description provided for @validationInvalidFileType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG, and WebP images are supported.'**
  String get validationInvalidFileType;

  /// No description provided for @validationFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image exceeds the 25 MB local limit.'**
  String get validationFileTooLarge;

  /// No description provided for @validationUnreadableImage.
  ///
  /// In en, this message translates to:
  /// **'Selected image could not be decoded.'**
  String get validationUnreadableImage;

  /// No description provided for @validationGenericExecutionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete operation locally.'**
  String get validationGenericExecutionError;

  /// No description provided for @gstAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get gstAmountLabel;

  /// No description provided for @gstRateLabel.
  ///
  /// In en, this message translates to:
  /// **'GST Rate (%)'**
  String get gstRateLabel;

  /// No description provided for @gstExclusiveMode.
  ///
  /// In en, this message translates to:
  /// **'Add GST (+)'**
  String get gstExclusiveMode;

  /// No description provided for @gstInclusiveMode.
  ///
  /// In en, this message translates to:
  /// **'Extract GST'**
  String get gstInclusiveMode;

  /// No description provided for @gstBasePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Base Amount'**
  String get gstBasePriceLabel;

  /// No description provided for @gstTotalTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Total GST'**
  String get gstTotalTaxLabel;

  /// No description provided for @gstCgstLabel.
  ///
  /// In en, this message translates to:
  /// **'CGST'**
  String get gstCgstLabel;

  /// No description provided for @gstSgstLabel.
  ///
  /// In en, this message translates to:
  /// **'SGST'**
  String get gstSgstLabel;

  /// No description provided for @gstTotalPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get gstTotalPriceLabel;

  /// No description provided for @upiIdLabel.
  ///
  /// In en, this message translates to:
  /// **'UPI ID (VPA)'**
  String get upiIdLabel;

  /// No description provided for @upiIdHint.
  ///
  /// In en, this message translates to:
  /// **'merchant@upi'**
  String get upiIdHint;

  /// No description provided for @upiPayeeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Payee Name'**
  String get upiPayeeNameLabel;

  /// No description provided for @upiPayeeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Merchant or personal name'**
  String get upiPayeeNameHint;

  /// No description provided for @upiOptionalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount in ₹ (Optional)'**
  String get upiOptionalAmountLabel;

  /// No description provided for @upiOptionalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get upiOptionalNoteLabel;

  /// No description provided for @upiUriLabel.
  ///
  /// In en, this message translates to:
  /// **'UPI Link'**
  String get upiUriLabel;

  /// No description provided for @wifiSsidLabel.
  ///
  /// In en, this message translates to:
  /// **'Network Name (SSID)'**
  String get wifiSsidLabel;

  /// No description provided for @wifiSsidHint.
  ///
  /// In en, this message translates to:
  /// **'HomeWiFi'**
  String get wifiSsidHint;

  /// No description provided for @wifiSecurityLabel.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get wifiSecurityLabel;

  /// No description provided for @wifiPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi Password'**
  String get wifiPasswordLabel;

  /// No description provided for @wifiHiddenNetwork.
  ///
  /// In en, this message translates to:
  /// **'Hidden network'**
  String get wifiHiddenNetwork;

  /// No description provided for @wifiPayloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi QR Data'**
  String get wifiPayloadLabel;

  /// No description provided for @noteTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Note Title'**
  String get noteTitleLabel;

  /// No description provided for @noteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter title'**
  String get noteTitleHint;

  /// No description provided for @noteContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Note Content'**
  String get noteContentLabel;

  /// No description provided for @noteContentHint.
  ///
  /// In en, this message translates to:
  /// **'Write your offline note...'**
  String get noteContentHint;

  /// No description provided for @saveNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Save Note'**
  String get saveNoteAction;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No local notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notes saved here stay privately on your device.'**
  String get notesEmptySubtitle;

  /// No description provided for @notesLocalOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Stored locally in SQLite on this device. Cloud sync arrives in a future phase.'**
  String get notesLocalOnlyNotice;

  /// No description provided for @deleteNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNoteTooltip;

  /// No description provided for @pickImageAction.
  ///
  /// In en, this message translates to:
  /// **'Choose Image'**
  String get pickImageAction;

  /// No description provided for @selectedFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected File'**
  String get selectedFileLabel;

  /// No description provided for @compressionQualityLabel.
  ///
  /// In en, this message translates to:
  /// **'Compression Quality'**
  String get compressionQualityLabel;

  /// No description provided for @compressionCustomTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum output size'**
  String get compressionCustomTargetLabel;

  /// No description provided for @compressionCustomTargetHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500'**
  String get compressionCustomTargetHint;

  /// No description provided for @compressionCustomTargetWarning.
  ///
  /// In en, this message translates to:
  /// **'Custom compression uses 72 DPI and minimum JPEG quality. Very small targets may noticeably reduce image readability.'**
  String get compressionCustomTargetWarning;

  /// No description provided for @compressionTargetStatusAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get compressionTargetStatusAchieved;

  /// No description provided for @compressionTargetStatusNotAchieved.
  ///
  /// In en, this message translates to:
  /// **'Not achieved safely'**
  String get compressionTargetStatusNotAchieved;

  /// No description provided for @compressionTargetNotAchievedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your PDF could not be compressed to the selected size without excessive quality loss. The smallest available output is shown.'**
  String get compressionTargetNotAchievedMessage;

  /// No description provided for @originalSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Size'**
  String get originalSizeLabel;

  /// No description provided for @compressedSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Compressed Size'**
  String get compressedSizeLabel;

  /// No description provided for @spaceSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get spaceSavedLabel;

  /// No description provided for @imageDimensionLabel.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get imageDimensionLabel;

  /// No description provided for @imageTempNotice.
  ///
  /// In en, this message translates to:
  /// **'Creates a compressed copy in temporary storage without modifying your original photo.'**
  String get imageTempNotice;

  /// No description provided for @addFavoriteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavoriteTooltip;

  /// No description provided for @favoriteUnavailableBadge.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in catalog'**
  String get favoriteUnavailableBadge;

  /// No description provided for @favoriteUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'This tool is not in the latest catalog. Saved offline info is shown.'**
  String get favoriteUnavailableHint;

  /// No description provided for @executionHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Execution History'**
  String get executionHistoryTitle;

  /// No description provided for @viewExecutionHistory.
  ///
  /// In en, this message translates to:
  /// **'History Log'**
  String get viewExecutionHistory;

  /// No description provided for @executionHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No execution logs yet'**
  String get executionHistoryEmptyTitle;

  /// No description provided for @executionHistoryEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Safe metadata from tool runs will appear here.'**
  String get executionHistoryEmptySubtitle;

  /// No description provided for @executionStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get executionStatusSuccess;

  /// No description provided for @executionStatusFailure.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get executionStatusFailure;

  /// No description provided for @usedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count}× used'**
  String usedCountLabel(int count);

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes...'**
  String get searchNotesHint;

  /// No description provided for @notesNoSearchResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching notes'**
  String get notesNoSearchResultsTitle;

  /// No description provided for @notesNoSearchResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try a different search keyword.'**
  String get notesNoSearchResultsSubtitle;

  /// No description provided for @pinNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pin note'**
  String get pinNoteTooltip;

  /// No description provided for @unpinNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unpin note'**
  String get unpinNoteTooltip;

  /// No description provided for @pinnedBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedBadgeLabel;

  /// No description provided for @deleteNoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get deleteNoteConfirmTitle;

  /// No description provided for @deleteNoteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this local note? This cannot be undone.'**
  String get deleteNoteConfirmMessage;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @clearHistoryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear local history?'**
  String get clearHistoryConfirmTitle;

  /// No description provided for @clearHistoryConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This clears recently used tools and safe execution logs on this device.'**
  String get clearHistoryConfirmMessage;

  /// No description provided for @updatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updatedLabel;

  /// No description provided for @syncSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Synchronization'**
  String get syncSectionTitle;

  /// No description provided for @syncStatusLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get syncStatusLocalOnly;

  /// No description provided for @syncStatusLocalOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync favorites, notes, and safe usage metadata.'**
  String get syncStatusLocalOnlySubtitle;

  /// No description provided for @syncStatusAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication required'**
  String get syncStatusAuthRequired;

  /// No description provided for @syncStatusAuthRequiredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Pending changes are saved safely until you sign in.'**
  String get syncStatusAuthRequiredSubtitle;

  /// No description provided for @syncStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending synchronization'**
  String get syncStatusPending;

  /// No description provided for @syncStatusSynchronizing.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing...'**
  String get syncStatusSynchronizing;

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// No description provided for @syncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncStatusFailed;

  /// No description provided for @syncPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String syncPendingCount(int count);

  /// No description provided for @syncLastSyncedAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {timestamp}'**
  String syncLastSyncedAt(String timestamp);

  /// No description provided for @syncOfflineNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline mode — changes stay queued on this device.'**
  String get syncOfflineNotice;

  /// No description provided for @syncNowAction.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNowAction;

  /// No description provided for @syncRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry Sync'**
  String get syncRetryAction;

  /// No description provided for @syncConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync conflict detected'**
  String get syncConflictTitle;

  /// No description provided for @syncConflictCountNotice.
  ///
  /// In en, this message translates to:
  /// **'{count} note conflict(s) require your review.'**
  String syncConflictCountNotice(int count);

  /// No description provided for @syncConflictNoteWarning.
  ///
  /// In en, this message translates to:
  /// **'A newer note version exists on the server. Choose which copy to keep.'**
  String get syncConflictNoteWarning;

  /// No description provided for @syncConflictServerPreview.
  ///
  /// In en, this message translates to:
  /// **'Server version: {preview}'**
  String syncConflictServerPreview(String preview);

  /// No description provided for @keepLocalVersionAction.
  ///
  /// In en, this message translates to:
  /// **'Keep Mine'**
  String get keepLocalVersionAction;

  /// No description provided for @useServerVersionAction.
  ///
  /// In en, this message translates to:
  /// **'Use Server'**
  String get useServerVersionAction;

  /// No description provided for @guidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery Guides'**
  String get guidesTitle;

  /// No description provided for @guidesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step official backup and account recovery help.'**
  String get guidesSubtitle;

  /// No description provided for @allPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allPlatforms;

  /// No description provided for @platformWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get platformWhatsapp;

  /// No description provided for @platformInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get platformInstagram;

  /// No description provided for @platformSnapchat.
  ///
  /// In en, this message translates to:
  /// **'Snapchat'**
  String get platformSnapchat;

  /// No description provided for @platformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get platformAndroid;

  /// No description provided for @savedBookmarksFilter.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedBookmarksFilter;

  /// No description provided for @searchGuidesHint.
  ///
  /// In en, this message translates to:
  /// **'Search recovery guides...'**
  String get searchGuidesHint;

  /// No description provided for @guideStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps'**
  String guideStepsCount(int count);

  /// No description provided for @androidSdkRequirement.
  ///
  /// In en, this message translates to:
  /// **'Android API {sdk}+'**
  String androidSdkRequirement(int sdk);

  /// No description provided for @guideBookmarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Bookmark guide'**
  String get guideBookmarkAdd;

  /// No description provided for @guideBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get guideBookmarkRemove;

  /// No description provided for @guideBookmarkedNotice.
  ///
  /// In en, this message translates to:
  /// **'Saved to bookmarks'**
  String get guideBookmarkedNotice;

  /// No description provided for @guideUnbookmarkedNotice.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get guideUnbookmarkedNotice;

  /// No description provided for @guideCachedOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Showing cached guides (offline mode).'**
  String get guideCachedOfflineBanner;

  /// No description provided for @guideOfflineCopyBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline copy'**
  String get guideOfflineCopyBadge;

  /// No description provided for @guideDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Disclaimer'**
  String get guideDisclaimerTitle;

  /// No description provided for @guideProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} steps completed'**
  String guideProgressLabel(int completed, int total);

  /// No description provided for @guideSettingsActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Android Settings: {action}'**
  String guideSettingsActionLabel(String action);

  /// No description provided for @guideNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Guide not found'**
  String get guideNotFoundTitle;

  /// No description provided for @guideNotFoundSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This recovery guide may have been removed or unpublished.'**
  String get guideNotFoundSubtitle;

  /// No description provided for @guidesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recovery guides available'**
  String get guidesEmptyTitle;

  /// No description provided for @guidesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and pull down to load guides.'**
  String get guidesEmptySubtitle;

  /// No description provided for @guidesNoBookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved guides yet'**
  String get guidesNoBookmarksTitle;

  /// No description provided for @guidesNoBookmarksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark icon on any guide to keep it handy.'**
  String get guidesNoBookmarksSubtitle;

  /// No description provided for @guideServerContentNote.
  ///
  /// In en, this message translates to:
  /// **'Guide instructions are shown in the server\'s published language.'**
  String get guideServerContentNote;

  /// No description provided for @openGuidesAction.
  ///
  /// In en, this message translates to:
  /// **'Browse Guides'**
  String get openGuidesAction;

  /// No description provided for @saveToDeviceAction.
  ///
  /// In en, this message translates to:
  /// **'Save to Device'**
  String get saveToDeviceAction;

  /// No description provided for @savingToDeviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingToDeviceLabel;

  /// No description provided for @shareImageAction.
  ///
  /// In en, this message translates to:
  /// **'Share Image'**
  String get shareImageAction;

  /// No description provided for @compressAnotherImageAction.
  ///
  /// In en, this message translates to:
  /// **'Compress Another Image'**
  String get compressAnotherImageAction;

  /// No description provided for @compressedPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Compressed Preview'**
  String get compressedPreviewLabel;

  /// No description provided for @imageSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Compressed image saved to your device gallery.'**
  String get imageSavedSuccess;

  /// No description provided for @imageSavePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Storage permission is required to save images on this device.'**
  String get imageSavePermissionDenied;

  /// No description provided for @imageSaveNotEnoughSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage space to save this image.'**
  String get imageSaveNotEnoughSpace;

  /// No description provided for @imageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save compressed image. Please try again.'**
  String get imageSaveFailed;

  /// No description provided for @imageShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to share compressed image. Please try again.'**
  String get imageShareFailed;

  /// No description provided for @imageShareCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sharing cancelled.'**
  String get imageShareCancelled;

  /// No description provided for @guidesFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured Guides'**
  String get guidesFeaturedTitle;

  /// No description provided for @guidesAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get guidesAllCategories;

  /// No description provided for @guideReadTime.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String guideReadTime(int minutes);

  /// No description provided for @guideDifficultyBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get guideDifficultyBeginner;

  /// No description provided for @guideDifficultyIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get guideDifficultyIntermediate;

  /// No description provided for @guideDifficultyAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get guideDifficultyAdvanced;

  /// No description provided for @guidePrerequisitesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get guidePrerequisitesTitle;

  /// No description provided for @guideWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety Warnings'**
  String get guideWarningsTitle;

  /// No description provided for @guideRelatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Related Guides'**
  String get guideRelatedTitle;

  /// No description provided for @guideLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more guides'**
  String get guideLoadMore;

  /// No description provided for @guideFeaturedOnlyFilter.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get guideFeaturedOnlyFilter;

  /// No description provided for @guideFallbackLanguageBadge.
  ///
  /// In en, this message translates to:
  /// **'Showing {language} content'**
  String guideFallbackLanguageBadge(String language);

  /// No description provided for @catalogColdStartHint.
  ///
  /// In en, this message translates to:
  /// **'Connecting to TechHub+ services. Initial startup may take up to 90 seconds.'**
  String get catalogColdStartHint;

  /// No description provided for @catalogRefreshingCachedBanner.
  ///
  /// In en, this message translates to:
  /// **'Showing saved catalog while checking for updates...'**
  String get catalogRefreshingCachedBanner;

  /// No description provided for @catalogCachedOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Showing saved catalog'**
  String get catalogCachedOfflineBanner;

  /// No description provided for @toolBasicOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic Options'**
  String get toolBasicOptionsTitle;

  /// No description provided for @toolAdvancedOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Options'**
  String get toolAdvancedOptionsTitle;

  /// No description provided for @validationInvalidTransactionRef.
  ///
  /// In en, this message translates to:
  /// **'Reference ID must be 1–35 letters, numbers, dots, underscores, or hyphens.'**
  String get validationInvalidTransactionRef;

  /// No description provided for @validationInvalidDimensions.
  ///
  /// In en, this message translates to:
  /// **'Enter valid dimensions between 1 and 10,000 px.'**
  String get validationInvalidDimensions;

  /// No description provided for @validationInvalidTargetSize.
  ///
  /// In en, this message translates to:
  /// **'Enter a target size between 10 KB and 25,600 KB.'**
  String get validationInvalidTargetSize;

  /// No description provided for @noteUndoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get noteUndoTooltip;

  /// No description provided for @noteRedoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get noteRedoTooltip;

  /// No description provided for @notePreviewModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get notePreviewModeLabel;

  /// No description provided for @noteEditModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get noteEditModeLabel;

  /// No description provided for @noteCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get noteCategoryLabel;

  /// No description provided for @noteTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags (comma separated)'**
  String get noteTagsLabel;

  /// No description provided for @noteTagsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. urgent, receipts, travel'**
  String get noteTagsHint;

  /// No description provided for @noteSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get noteSortLabel;

  /// No description provided for @noteSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently Updated'**
  String get noteSortUpdated;

  /// No description provided for @noteSortCreated.
  ///
  /// In en, this message translates to:
  /// **'Recently Created'**
  String get noteSortCreated;

  /// No description provided for @noteSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title (A–Z)'**
  String get noteSortTitle;

  /// No description provided for @noteFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get noteFilterAll;

  /// No description provided for @noteFilterPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned Only'**
  String get noteFilterPinned;

  /// No description provided for @noteFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get noteFilterFavorites;

  /// No description provided for @favoriteNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark as favorite'**
  String get favoriteNoteTooltip;

  /// No description provided for @unfavoriteNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get unfavoriteNoteTooltip;

  /// No description provided for @notesAutosaveSaving.
  ///
  /// In en, this message translates to:
  /// **'Autosaving...'**
  String get notesAutosaveSaving;

  /// No description provided for @notesAutosaveSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved locally'**
  String get notesAutosaveSaved;

  /// No description provided for @notesAutosaveUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get notesAutosaveUnsaved;

  /// No description provided for @notesAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get notesAllCategories;

  /// No description provided for @gstReverseMode.
  ///
  /// In en, this message translates to:
  /// **'Reverse GST'**
  String get gstReverseMode;

  /// No description provided for @gstSupplyTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax Split'**
  String get gstSupplyTypeLabel;

  /// No description provided for @gstIntraStateLabel.
  ///
  /// In en, this message translates to:
  /// **'CGST + SGST (Intra-State)'**
  String get gstIntraStateLabel;

  /// No description provided for @gstInterStateLabel.
  ///
  /// In en, this message translates to:
  /// **'IGST (Inter-State)'**
  String get gstInterStateLabel;

  /// No description provided for @gstIgstLabel.
  ///
  /// In en, this message translates to:
  /// **'IGST'**
  String get gstIgstLabel;

  /// No description provided for @gstEnteredAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Amount'**
  String get gstEnteredAmountLabel;

  /// No description provided for @gstRoundingModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get gstRoundingModeLabel;

  /// No description provided for @gstRoundingHalfUp.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get gstRoundingHalfUp;

  /// No description provided for @gstRoundingCeil.
  ///
  /// In en, this message translates to:
  /// **'Round Up'**
  String get gstRoundingCeil;

  /// No description provided for @gstRoundingFloor.
  ///
  /// In en, this message translates to:
  /// **'Round Down'**
  String get gstRoundingFloor;

  /// No description provided for @gstRoundingNearestRupee.
  ///
  /// In en, this message translates to:
  /// **'Nearest ₹'**
  String get gstRoundingNearestRupee;

  /// No description provided for @gstPrecisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Decimal Places'**
  String get gstPrecisionLabel;

  /// No description provided for @gstRoundingDiffLabel.
  ///
  /// In en, this message translates to:
  /// **'Rounding Adjustment'**
  String get gstRoundingDiffLabel;

  /// No description provided for @gstFormulaLabel.
  ///
  /// In en, this message translates to:
  /// **'Calculation Breakdown'**
  String get gstFormulaLabel;

  /// No description provided for @gstHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Calculations'**
  String get gstHistoryTitle;

  /// No description provided for @upiRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Reference (Optional)'**
  String get upiRefLabel;

  /// No description provided for @upiRefHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. INV-2026-01'**
  String get upiRefHint;

  /// No description provided for @upiDisclaimerNotice.
  ///
  /// In en, this message translates to:
  /// **'Generates an offline payment QR only. TechHub+ does not process or verify payments.'**
  String get upiDisclaimerNotice;

  /// No description provided for @qrSavePngAction.
  ///
  /// In en, this message translates to:
  /// **'Save QR PNG'**
  String get qrSavePngAction;

  /// No description provided for @qrSharePngAction.
  ///
  /// In en, this message translates to:
  /// **'Share QR'**
  String get qrSharePngAction;

  /// No description provided for @qrSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'QR code saved to your device gallery.'**
  String get qrSavedSuccess;

  /// No description provided for @qrErrorCorrectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Error Correction'**
  String get qrErrorCorrectionLabel;

  /// No description provided for @qrDimensionLabel.
  ///
  /// In en, this message translates to:
  /// **'Export Size'**
  String get qrDimensionLabel;

  /// No description provided for @qrMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get qrMarginLabel;

  /// No description provided for @qrColorsLabel.
  ///
  /// In en, this message translates to:
  /// **'High-Contrast Colors'**
  String get qrColorsLabel;

  /// No description provided for @wifiWpaLabel.
  ///
  /// In en, this message translates to:
  /// **'WPA / WPA2 / WPA3-PSK'**
  String get wifiWpaLabel;

  /// No description provided for @wifiPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi passwords stay in memory only and are never recorded in history logs.'**
  String get wifiPrivacyNotice;

  /// No description provided for @wifiWepWarning.
  ///
  /// In en, this message translates to:
  /// **'WEP is a legacy protocol. Prefer WPA/WPA2/WPA3 when supported by your router.'**
  String get wifiWepWarning;

  /// No description provided for @wifiWpa3SupportNote.
  ///
  /// In en, this message translates to:
  /// **'Uses standard T:WPA format compatible with WPA2 and WPA3-Personal devices.'**
  String get wifiWpa3SupportNote;

  /// No description provided for @pickImagesAction.
  ///
  /// In en, this message translates to:
  /// **'Choose Images'**
  String get pickImagesAction;

  /// No description provided for @selectedImagesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} image(s) selected'**
  String selectedImagesCountLabel(int count);

  /// No description provided for @imagePresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Compression Preset'**
  String get imagePresetLabel;

  /// No description provided for @imagePresetLowSize.
  ///
  /// In en, this message translates to:
  /// **'Low Size'**
  String get imagePresetLowSize;

  /// No description provided for @imagePresetBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get imagePresetBalanced;

  /// No description provided for @imagePresetHighQuality.
  ///
  /// In en, this message translates to:
  /// **'High Quality'**
  String get imagePresetHighQuality;

  /// No description provided for @imagePresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get imagePresetCustom;

  /// No description provided for @imageOutputFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Output Format'**
  String get imageOutputFormatLabel;

  /// No description provided for @imageFormatOriginal.
  ///
  /// In en, this message translates to:
  /// **'Keep Original'**
  String get imageFormatOriginal;

  /// No description provided for @imageResizeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Resize Mode'**
  String get imageResizeModeLabel;

  /// No description provided for @imageResizeOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get imageResizeOriginal;

  /// No description provided for @imageResizePercent.
  ///
  /// In en, this message translates to:
  /// **'Scale %'**
  String get imageResizePercent;

  /// No description provided for @imageResizeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom W×H'**
  String get imageResizeCustom;

  /// No description provided for @imageScalePercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Scale Percentage'**
  String get imageScalePercentLabel;

  /// No description provided for @imageWidthLabel.
  ///
  /// In en, this message translates to:
  /// **'Width (px)'**
  String get imageWidthLabel;

  /// No description provided for @imageHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (px)'**
  String get imageHeightLabel;

  /// No description provided for @imageAspectRatioLock.
  ///
  /// In en, this message translates to:
  /// **'Lock aspect ratio'**
  String get imageAspectRatioLock;

  /// No description provided for @imageTargetSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Size'**
  String get imageTargetSizeLabel;

  /// No description provided for @imageTargetAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get imageTargetAuto;

  /// No description provided for @imageTargetCustomKbLabel.
  ///
  /// In en, this message translates to:
  /// **'Target KB'**
  String get imageTargetCustomKbLabel;

  /// No description provided for @imageStripMetadataLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove EXIF metadata (Privacy)'**
  String get imageStripMetadataLabel;

  /// No description provided for @imageStripMetadataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Strips camera, lens, and GPS metadata where supported.'**
  String get imageStripMetadataSubtitle;

  /// No description provided for @imageOriginalPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get imageOriginalPreviewLabel;

  /// No description provided for @imageAfterPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get imageAfterPreviewLabel;

  /// No description provided for @imageSaveAllAction.
  ///
  /// In en, this message translates to:
  /// **'Save All ({count})'**
  String imageSaveAllAction(int count);

  /// No description provided for @imageBatchProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Compressing {done} of {total}...'**
  String imageBatchProgressLabel(int done, int total);

  /// No description provided for @imageCancelBatchAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get imageCancelBatchAction;

  /// No description provided for @imageBatchSavedSummary.
  ///
  /// In en, this message translates to:
  /// **'Saved {saved} image(s) ({failed} failed).'**
  String imageBatchSavedSummary(int saved, int failed);

  /// No description provided for @imageTransparencyNotice.
  ///
  /// In en, this message translates to:
  /// **'Transparency is preserved in PNG and WebP; JPG flattens transparent pixels onto white.'**
  String get imageTransparencyNotice;

  /// No description provided for @aiDocLabTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Document Lab'**
  String get aiDocLabTitle;

  /// No description provided for @aiDocLabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transform documents into smarter, more useful results.'**
  String get aiDocLabSubtitle;

  /// No description provided for @aiDocLabBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Workspace'**
  String get aiDocLabBadgeLabel;

  /// No description provided for @aiDocLabEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'15 smart tools for PDFs, resumes, study & business'**
  String get aiDocLabEntrySubtitle;

  /// No description provided for @aiDocLabInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'About AI Document Lab'**
  String get aiDocLabInfoTooltip;

  /// No description provided for @aiDocLabInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'About AI Document Lab'**
  String get aiDocLabInfoTitle;

  /// No description provided for @aiDocLabInfoPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Documents are never uploaded automatically. AI workflows will run securely via TechHub+ servers only when you choose to run an available tool.'**
  String get aiDocLabInfoPrivacy;

  /// No description provided for @aiDocLabInfoCredits.
  ///
  /// In en, this message translates to:
  /// **'When tools launch, AI usage will share your existing TechHub+ credit balance. Unavailable tools never consume credits.'**
  String get aiDocLabInfoCredits;

  /// No description provided for @aiDocLabInfoRoadmap.
  ///
  /// In en, this message translates to:
  /// **'This workspace introduces the AI Document Lab foundation and catalog. Individual tool workflows will roll out progressively.'**
  String get aiDocLabInfoRoadmap;

  /// No description provided for @aiDocLabCreditsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} credits'**
  String aiDocLabCreditsLabel(int count);

  /// No description provided for @aiDocLabCreditsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in for credits'**
  String get aiDocLabCreditsSignIn;

  /// No description provided for @aiDocLabQuickAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get aiDocLabQuickAccessTitle;

  /// No description provided for @aiDocLabAllToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Tools'**
  String get aiDocLabAllToolsTitle;

  /// No description provided for @aiDocLabAllCategoriesChip.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get aiDocLabAllCategoriesChip;

  /// No description provided for @aiDocLabToolsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tools'**
  String aiDocLabToolsCount(int count);

  /// No description provided for @aiDocLabRecentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get aiDocLabRecentActivityTitle;

  /// No description provided for @aiDocLabEmptyActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent activity yet'**
  String get aiDocLabEmptyActivityTitle;

  /// No description provided for @aiDocLabEmptyActivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your completed AI Document Lab sessions will appear here once tools are available and used.'**
  String get aiDocLabEmptyActivitySubtitle;

  /// No description provided for @aiDocLabOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Showing offline catalog. Connect to check live availability.'**
  String get aiDocLabOfflineBanner;

  /// No description provided for @aiDocLabModuleDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Document Lab is temporarily disabled'**
  String get aiDocLabModuleDisabledTitle;

  /// No description provided for @aiDocLabModuleDisabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This workspace is currently turned off by configuration. Please check back later.'**
  String get aiDocLabModuleDisabledSubtitle;

  /// No description provided for @aiDocLabErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh catalog'**
  String get aiDocLabErrorTitle;

  /// No description provided for @aiDocLabComingSoonBadge.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get aiDocLabComingSoonBadge;

  /// No description provided for @aiDocLabAvailableBadge.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get aiDocLabAvailableBadge;

  /// No description provided for @aiDocLabDisabledBadge.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get aiDocLabDisabledBadge;

  /// No description provided for @aiDocLabMaintenanceBadge.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get aiDocLabMaintenanceBadge;

  /// No description provided for @aiDocLabPremiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get aiDocLabPremiumBadge;

  /// No description provided for @aiDocLabComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'{tool} is coming soon. No credits were used.'**
  String aiDocLabComingSoonMessage(String tool);

  /// No description provided for @aiDocLabDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'{tool} is currently unavailable. No credits were used.'**
  String aiDocLabDisabledMessage(String tool);

  /// No description provided for @aiDocLabPremiumSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ Pro Access'**
  String get aiDocLabPremiumSectionTitle;

  /// No description provided for @aiDocLabPremiumActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Pro entitlement is active. Pro document workflows will unlock automatically as they launch.'**
  String get aiDocLabPremiumActiveSubtitle;

  /// No description provided for @aiDocLabPremiumInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Selected advanced AI document workflows will require TechHub+ Pro when launched. All tools share your existing account and credits.'**
  String get aiDocLabPremiumInfoSubtitle;

  /// No description provided for @aiDocLabPremiumUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'Subscription management is not enabled yet in this build.'**
  String get aiDocLabPremiumUnavailableNote;

  /// No description provided for @aiDocLabCatPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF Intelligence'**
  String get aiDocLabCatPdfTitle;

  /// No description provided for @aiDocLabCatPdfDesc.
  ///
  /// In en, this message translates to:
  /// **'Summarize, question, and extract key ideas from PDFs.'**
  String get aiDocLabCatPdfDesc;

  /// No description provided for @aiDocLabCatCareerTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume & Career'**
  String get aiDocLabCatCareerTitle;

  /// No description provided for @aiDocLabCatCareerDesc.
  ///
  /// In en, this message translates to:
  /// **'Craft tailored resumes, match jobs, and write cover letters.'**
  String get aiDocLabCatCareerDesc;

  /// No description provided for @aiDocLabCatStudyTitle.
  ///
  /// In en, this message translates to:
  /// **'Study & Learning'**
  String get aiDocLabCatStudyTitle;

  /// No description provided for @aiDocLabCatStudyDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn study material into clear notes, quizzes, and flashcards.'**
  String get aiDocLabCatStudyDesc;

  /// No description provided for @aiDocLabCatBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Documents'**
  String get aiDocLabCatBusinessTitle;

  /// No description provided for @aiDocLabCatBusinessDesc.
  ///
  /// In en, this message translates to:
  /// **'Translate, simplify, recap meetings, and draft invoices.'**
  String get aiDocLabCatBusinessDesc;

  /// No description provided for @aiDocLabToolPdfSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'AI PDF Summary'**
  String get aiDocLabToolPdfSummaryTitle;

  /// No description provided for @aiDocLabToolPdfSummaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Condense long PDFs into crisp, structured summaries.'**
  String get aiDocLabToolPdfSummaryDesc;

  /// No description provided for @aiDocLabToolChatPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Chat with PDF'**
  String get aiDocLabToolChatPdfTitle;

  /// No description provided for @aiDocLabToolChatPdfDesc.
  ///
  /// In en, this message translates to:
  /// **'Ask focused questions directly across your PDF pages.'**
  String get aiDocLabToolChatPdfDesc;

  /// No description provided for @aiDocLabToolKeyPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Important Point Extractor'**
  String get aiDocLabToolKeyPointsTitle;

  /// No description provided for @aiDocLabToolKeyPointsDesc.
  ///
  /// In en, this message translates to:
  /// **'Pull out key takeaways, dates, and action items.'**
  String get aiDocLabToolKeyPointsDesc;

  /// No description provided for @aiDocLabToolResumeBuilderTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Resume Builder'**
  String get aiDocLabToolResumeBuilderTitle;

  /// No description provided for @aiDocLabToolResumeBuilderDesc.
  ///
  /// In en, this message translates to:
  /// **'Build a clean, structured resume tailored to your goals.'**
  String get aiDocLabToolResumeBuilderDesc;

  /// No description provided for @aiDocLabToolResumeAnalyzerTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Resume Analyzer'**
  String get aiDocLabToolResumeAnalyzerTitle;

  /// No description provided for @aiDocLabToolResumeAnalyzerDesc.
  ///
  /// In en, this message translates to:
  /// **'Review clarity, structure, and strengths in your resume.'**
  String get aiDocLabToolResumeAnalyzerDesc;

  /// No description provided for @aiDocLabToolJobMatcherTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Job Description Matcher'**
  String get aiDocLabToolJobMatcherTitle;

  /// No description provided for @aiDocLabToolJobMatcherDesc.
  ///
  /// In en, this message translates to:
  /// **'Compare your resume against a target job description.'**
  String get aiDocLabToolJobMatcherDesc;

  /// No description provided for @aiDocLabToolCoverLetterTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Cover Letter Generator'**
  String get aiDocLabToolCoverLetterTitle;

  /// No description provided for @aiDocLabToolCoverLetterDesc.
  ///
  /// In en, this message translates to:
  /// **'Draft concise, role-specific cover letters quickly.'**
  String get aiDocLabToolCoverLetterDesc;

  /// No description provided for @aiDocLabToolNotesGenTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Notes Generator'**
  String get aiDocLabToolNotesGenTitle;

  /// No description provided for @aiDocLabToolNotesGenDesc.
  ///
  /// In en, this message translates to:
  /// **'Organize lectures or source text into structured notes.'**
  String get aiDocLabToolNotesGenDesc;

  /// No description provided for @aiDocLabToolQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Notes to Quiz'**
  String get aiDocLabToolQuizTitle;

  /// No description provided for @aiDocLabToolQuizDesc.
  ///
  /// In en, this message translates to:
  /// **'Convert study notes into practice questions automatically.'**
  String get aiDocLabToolQuizDesc;

  /// No description provided for @aiDocLabToolFlashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Flashcard Maker'**
  String get aiDocLabToolFlashcardsTitle;

  /// No description provided for @aiDocLabToolFlashcardsDesc.
  ///
  /// In en, this message translates to:
  /// **'Create quick-review flashcards from key concepts.'**
  String get aiDocLabToolFlashcardsDesc;

  /// No description provided for @aiDocLabToolAssignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assignment Helper'**
  String get aiDocLabToolAssignmentTitle;

  /// No description provided for @aiDocLabToolAssignmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Break down prompts and outline structured drafts.'**
  String get aiDocLabToolAssignmentDesc;

  /// No description provided for @aiDocLabToolTranslatorTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Document Translator'**
  String get aiDocLabToolTranslatorTitle;

  /// No description provided for @aiDocLabToolTranslatorDesc.
  ///
  /// In en, this message translates to:
  /// **'Translate document text across English, Bengali, and Hindi.'**
  String get aiDocLabToolTranslatorDesc;

  /// No description provided for @aiDocLabToolMeetingSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Meeting Summary'**
  String get aiDocLabToolMeetingSummaryTitle;

  /// No description provided for @aiDocLabToolMeetingSummaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn meeting transcripts into decisions and next steps.'**
  String get aiDocLabToolMeetingSummaryDesc;

  /// No description provided for @aiDocLabToolSimplifierTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Document Simplifier'**
  String get aiDocLabToolSimplifierTitle;

  /// No description provided for @aiDocLabToolSimplifierDesc.
  ///
  /// In en, this message translates to:
  /// **'Rewrite dense legal or technical text in plain language.'**
  String get aiDocLabToolSimplifierDesc;

  /// No description provided for @aiDocLabToolInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Invoice Generator'**
  String get aiDocLabToolInvoiceTitle;

  /// No description provided for @aiDocLabToolInvoiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Draft clean, itemized business invoices with smart totals.'**
  String get aiDocLabToolInvoiceDesc;

  /// No description provided for @aiDocLabCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get aiDocLabCloseAction;

  /// No description provided for @aiPdfSumTitle.
  ///
  /// In en, this message translates to:
  /// **'AI PDF Summary'**
  String get aiPdfSumTitle;

  /// No description provided for @aiPdfSumUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a PDF document'**
  String get aiPdfSumUploadTitle;

  /// No description provided for @aiPdfSumUploadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a text-based PDF up to 10 MB. Files are never uploaded until you tap Generate Summary.'**
  String get aiPdfSumUploadSubtitle;

  /// No description provided for @aiPdfSumChooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose PDF'**
  String get aiPdfSumChooseAction;

  /// No description provided for @aiPdfSumReplaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get aiPdfSumReplaceAction;

  /// No description provided for @aiPdfSumRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get aiPdfSumRemoveAction;

  /// No description provided for @aiPdfSumPagesLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} pages'**
  String aiPdfSumPagesLabel(int count);

  /// No description provided for @aiPdfSumPagesUnknown.
  ///
  /// In en, this message translates to:
  /// **'Page count unavailable'**
  String get aiPdfSumPagesUnknown;

  /// No description provided for @aiPdfSumConfigureAction.
  ///
  /// In en, this message translates to:
  /// **'Summary Options'**
  String get aiPdfSumConfigureAction;

  /// No description provided for @aiPdfSumConfigureTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary Configuration'**
  String get aiPdfSumConfigureTitle;

  /// No description provided for @aiPdfSumModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary style'**
  String get aiPdfSumModeLabel;

  /// No description provided for @aiPdfSumModeShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get aiPdfSumModeShort;

  /// No description provided for @aiPdfSumModeDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get aiPdfSumModeDetailed;

  /// No description provided for @aiPdfSumModeBullets.
  ///
  /// In en, this message translates to:
  /// **'Bullet points'**
  String get aiPdfSumModeBullets;

  /// No description provided for @aiPdfSumModeTakeaways.
  ///
  /// In en, this message translates to:
  /// **'Key takeaways'**
  String get aiPdfSumModeTakeaways;

  /// No description provided for @aiPdfSumLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary language'**
  String get aiPdfSumLanguageLabel;

  /// No description provided for @aiPdfSumInstructionLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom instruction (optional)'**
  String get aiPdfSumInstructionLabel;

  /// No description provided for @aiPdfSumInstructionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Focus on deadlines, budgets, or key risks'**
  String get aiPdfSumInstructionHint;

  /// No description provided for @aiPdfSumApplyConfigAction.
  ///
  /// In en, this message translates to:
  /// **'Apply Options'**
  String get aiPdfSumApplyConfigAction;

  /// No description provided for @aiPdfSumGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate Summary'**
  String get aiPdfSumGenerateAction;

  /// No description provided for @aiPdfSumUploadDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Your PDF is uploaded securely only after confirmation and deleted from temporary server storage right after processing.'**
  String get aiPdfSumUploadDisclosure;

  /// No description provided for @aiPdfSumProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Summarizing your PDF…'**
  String get aiPdfSumProcessingTitle;

  /// No description provided for @aiPdfSumProcessingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Extracting text, structuring sections, and synthesizing key points. Please keep this screen open.'**
  String get aiPdfSumProcessingSubtitle;

  /// No description provided for @aiPdfSumCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiPdfSumCancelAction;

  /// No description provided for @aiPdfSumCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Summarization cancelled'**
  String get aiPdfSumCancelledTitle;

  /// No description provided for @aiPdfSumCancelledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No further processing is running. You can adjust options or start again whenever ready.'**
  String get aiPdfSumCancelledSubtitle;

  /// No description provided for @aiPdfSumSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in required'**
  String get aiPdfSumSignInTitle;

  /// No description provided for @aiPdfSumSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI PDF Summary uses your TechHub+ account and shared AI credits. Sign in to generate a summary.'**
  String get aiPdfSumSignInSubtitle;

  /// No description provided for @aiPdfSumSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get aiPdfSumSignInAction;

  /// No description provided for @aiPdfSumOverviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get aiPdfSumOverviewLabel;

  /// No description provided for @aiPdfSumTakeawaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Key Takeaways'**
  String get aiPdfSumTakeawaysLabel;

  /// No description provided for @aiPdfSumUncertaintyLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes & Uncertainty'**
  String get aiPdfSumUncertaintyLabel;

  /// No description provided for @aiPdfSumPagesRefPrefix.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get aiPdfSumPagesRefPrefix;

  /// No description provided for @aiPdfSumMockBanner.
  ///
  /// In en, this message translates to:
  /// **'Development preview: This summary was generated by the local stub provider (AI_PROVIDER=stub), not a live AI model.'**
  String get aiPdfSumMockBanner;

  /// No description provided for @aiPdfSumWarningsLabel.
  ///
  /// In en, this message translates to:
  /// **'Processing notices'**
  String get aiPdfSumWarningsLabel;

  /// No description provided for @aiPdfSumCreditsUsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Credits used: {used} • Remaining: {remaining}'**
  String aiPdfSumCreditsUsedLabel(int used, int remaining);

  /// No description provided for @aiPdfSumCopyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aiPdfSumCopyAction;

  /// No description provided for @aiPdfSumShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get aiPdfSumShareAction;

  /// No description provided for @aiPdfSumExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export TXT'**
  String get aiPdfSumExportAction;

  /// No description provided for @aiPdfSumCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Summary copied to clipboard.'**
  String get aiPdfSumCopiedMessage;

  /// No description provided for @aiPdfSumExportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Summary saved to {path}'**
  String aiPdfSumExportedMessage(String path);

  /// No description provided for @aiPdfSumExportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not export summary file.'**
  String get aiPdfSumExportFailedMessage;

  /// No description provided for @aiPdfSumNewSummaryAction.
  ///
  /// In en, this message translates to:
  /// **'New Summary'**
  String get aiPdfSumNewSummaryAction;

  /// No description provided for @aiPdfSumRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get aiPdfSumRetryAction;

  /// No description provided for @aiPdfSumErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not summarize PDF'**
  String get aiPdfSumErrorTitle;

  /// No description provided for @aiPdfSumGenericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while processing your PDF. Please try again.'**
  String get aiPdfSumGenericError;

  /// No description provided for @aiPdfSumEncryptedError.
  ///
  /// In en, this message translates to:
  /// **'Password-protected PDFs cannot be summarized. Please unlock the file and try again.'**
  String get aiPdfSumEncryptedError;

  /// No description provided for @aiPdfSumAuthRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to run AI PDF Summary.'**
  String get aiPdfSumAuthRequiredError;

  /// No description provided for @aiChatPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with PDF'**
  String get aiChatPdfTitle;

  /// No description provided for @aiChatPdfHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask questions about your PDF'**
  String get aiChatPdfHeroTitle;

  /// No description provided for @aiChatPdfHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF document to ask grounded questions and view source page references.'**
  String get aiChatPdfHeroSubtitle;

  /// No description provided for @aiChatPdfSelectButton.
  ///
  /// In en, this message translates to:
  /// **'Select PDF Document'**
  String get aiChatPdfSelectButton;

  /// No description provided for @aiChatPdfStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Document Chat'**
  String get aiChatPdfStartButton;

  /// No description provided for @aiChatPdfReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get aiChatPdfReplaceFile;

  /// No description provided for @aiChatPdfRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get aiChatPdfRemoveFile;

  /// No description provided for @aiChatPdfEncryptedWarning.
  ///
  /// In en, this message translates to:
  /// **'Password-protected PDFs cannot be processed yet. Please unlock it first.'**
  String get aiChatPdfEncryptedWarning;

  /// No description provided for @aiChatPdfSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to upload a PDF and chat with your document.'**
  String get aiChatPdfSignInRequired;

  /// No description provided for @aiChatPdfResumeSession.
  ///
  /// In en, this message translates to:
  /// **'Recent document session'**
  String get aiChatPdfResumeSession;

  /// No description provided for @aiChatPdfResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get aiChatPdfResumeAction;

  /// No description provided for @aiChatPdfPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Files are processed only after you tap Start Document Chat and temporary copies are deleted immediately after extraction.'**
  String get aiChatPdfPrivacyNote;

  /// No description provided for @aiChatPdfProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Processing your PDF for chat...'**
  String get aiChatPdfProcessingTitle;

  /// No description provided for @aiChatPdfCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiChatPdfCancel;

  /// No description provided for @aiChatPdfEmptyChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Your document is ready'**
  String get aiChatPdfEmptyChatTitle;

  /// No description provided for @aiChatPdfEmptyChatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about the PDF or choose a quick shortcut below.'**
  String get aiChatPdfEmptyChatSubtitle;

  /// No description provided for @aiChatPdfSuggestionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions'**
  String get aiChatPdfSuggestionsLabel;

  /// No description provided for @aiChatPdfSuggestionAbout.
  ///
  /// In en, this message translates to:
  /// **'What is this document about?'**
  String get aiChatPdfSuggestionAbout;

  /// No description provided for @aiChatPdfSuggestionSections.
  ///
  /// In en, this message translates to:
  /// **'Summarize the important sections.'**
  String get aiChatPdfSuggestionSections;

  /// No description provided for @aiChatPdfSuggestionFindings.
  ///
  /// In en, this message translates to:
  /// **'Explain the key findings.'**
  String get aiChatPdfSuggestionFindings;

  /// No description provided for @aiChatPdfSuggestionConclusions.
  ///
  /// In en, this message translates to:
  /// **'What conclusions does the document contain?'**
  String get aiChatPdfSuggestionConclusions;

  /// No description provided for @aiChatPdfInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about this PDF...'**
  String get aiChatPdfInputHint;

  /// No description provided for @aiChatPdfSend.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get aiChatPdfSend;

  /// No description provided for @aiChatPdfClearConversation.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get aiChatPdfClearConversation;

  /// No description provided for @aiChatPdfNewDocument.
  ///
  /// In en, this message translates to:
  /// **'New document'**
  String get aiChatPdfNewDocument;

  /// No description provided for @aiChatPdfRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get aiChatPdfRetry;

  /// No description provided for @aiChatPdfCopied.
  ///
  /// In en, this message translates to:
  /// **'Response copied to clipboard.'**
  String get aiChatPdfCopied;

  /// No description provided for @aiChatPdfInsufficientContext.
  ///
  /// In en, this message translates to:
  /// **'Based on the retrieved excerpts, the document may not contain enough information.'**
  String get aiChatPdfInsufficientContext;

  /// No description provided for @aiChatPdfMockBanner.
  ///
  /// In en, this message translates to:
  /// **'Development mock mode is active (AI_PROVIDER=stub). Answers are preview placeholders.'**
  String get aiChatPdfMockBanner;

  /// No description provided for @aiChatPdfPageRef.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String aiChatPdfPageRef(int page);

  /// No description provided for @aiKeyPtsTitle.
  ///
  /// In en, this message translates to:
  /// **'Important Point Extractor'**
  String get aiKeyPtsTitle;

  /// No description provided for @aiKeyPtsInputTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Input source'**
  String get aiKeyPtsInputTypeLabel;

  /// No description provided for @aiKeyPtsInputPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get aiKeyPtsInputPdf;

  /// No description provided for @aiKeyPtsInputText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get aiKeyPtsInputText;

  /// No description provided for @aiKeyPtsInputSession.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get aiKeyPtsInputSession;

  /// No description provided for @aiKeyPtsSelectPdf.
  ///
  /// In en, this message translates to:
  /// **'Select PDF document'**
  String get aiKeyPtsSelectPdf;

  /// No description provided for @aiKeyPtsTextHint.
  ///
  /// In en, this message translates to:
  /// **'Paste text, meeting notes, or article content here...'**
  String get aiKeyPtsTextHint;

  /// No description provided for @aiKeyPtsNoActiveSession.
  ///
  /// In en, this message translates to:
  /// **'No active Chat with PDF session found. Start a PDF chat first or choose PDF/Text input.'**
  String get aiKeyPtsNoActiveSession;

  /// No description provided for @aiKeyPtsUseSession.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get aiKeyPtsUseSession;

  /// No description provided for @aiKeyPtsSessionSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get aiKeyPtsSessionSelected;

  /// No description provided for @aiKeyPtsModesLabel.
  ///
  /// In en, this message translates to:
  /// **'What to extract'**
  String get aiKeyPtsModesLabel;

  /// No description provided for @aiKeyPtsModeKeyPoints.
  ///
  /// In en, this message translates to:
  /// **'Key points'**
  String get aiKeyPtsModeKeyPoints;

  /// No description provided for @aiKeyPtsModeFacts.
  ///
  /// In en, this message translates to:
  /// **'Facts & figures'**
  String get aiKeyPtsModeFacts;

  /// No description provided for @aiKeyPtsModeDates.
  ///
  /// In en, this message translates to:
  /// **'Dates & deadlines'**
  String get aiKeyPtsModeDates;

  /// No description provided for @aiKeyPtsModeActions.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get aiKeyPtsModeActions;

  /// No description provided for @aiKeyPtsModeEntities.
  ///
  /// In en, this message translates to:
  /// **'Names & entities'**
  String get aiKeyPtsModeEntities;

  /// No description provided for @aiKeyPtsModeDecisions.
  ///
  /// In en, this message translates to:
  /// **'Decisions'**
  String get aiKeyPtsModeDecisions;

  /// No description provided for @aiKeyPtsModeRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks & concerns'**
  String get aiKeyPtsModeRisks;

  /// No description provided for @aiKeyPtsModeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get aiKeyPtsModeCustom;

  /// No description provided for @aiKeyPtsCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom extraction instruction (optional)'**
  String get aiKeyPtsCustomLabel;

  /// No description provided for @aiKeyPtsCustomHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Extract all payment terms and renewal clauses'**
  String get aiKeyPtsCustomHint;

  /// No description provided for @aiKeyPtsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Output language'**
  String get aiKeyPtsLanguageLabel;

  /// No description provided for @aiKeyPtsGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Extract Important Points'**
  String get aiKeyPtsGenerateButton;

  /// No description provided for @aiKeyPtsProcessing.
  ///
  /// In en, this message translates to:
  /// **'Extracting structured points...'**
  String get aiKeyPtsProcessing;

  /// No description provided for @aiKeyPtsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiKeyPtsCancel;

  /// No description provided for @aiKeyPtsSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to run Important Point Extractor.'**
  String get aiKeyPtsSignInRequired;

  /// No description provided for @aiKeyPtsEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get aiKeyPtsEmptyCategory;

  /// No description provided for @aiKeyPtsNoItemsFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the supplied content matched this category.'**
  String get aiKeyPtsNoItemsFound;

  /// No description provided for @aiKeyPtsCopyItem.
  ///
  /// In en, this message translates to:
  /// **'Copy item'**
  String get aiKeyPtsCopyItem;

  /// No description provided for @aiKeyPtsItemCopied.
  ///
  /// In en, this message translates to:
  /// **'Item copied to clipboard.'**
  String get aiKeyPtsItemCopied;

  /// No description provided for @aiKeyPtsCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get aiKeyPtsCopyAll;

  /// No description provided for @aiKeyPtsAllCopied.
  ///
  /// In en, this message translates to:
  /// **'All extracted points copied.'**
  String get aiKeyPtsAllCopied;

  /// No description provided for @aiKeyPtsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get aiKeyPtsShare;

  /// No description provided for @aiKeyPtsEditAgain.
  ///
  /// In en, this message translates to:
  /// **'New extraction'**
  String get aiKeyPtsEditAgain;

  /// No description provided for @aiKeyPtsInferredBadge.
  ///
  /// In en, this message translates to:
  /// **'Inferred'**
  String get aiKeyPtsInferredBadge;

  /// No description provided for @aiKeyPtsUncertainBadge.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get aiKeyPtsUncertainBadge;

  /// No description provided for @aiKeyPtsMockBanner.
  ///
  /// In en, this message translates to:
  /// **'Development mock mode is active (AI_PROVIDER=stub). Output is a preview placeholder.'**
  String get aiKeyPtsMockBanner;

  /// No description provided for @aiKeyPtsResultMeta.
  ///
  /// In en, this message translates to:
  /// **'{items} item(s) across {categories} category(ies)'**
  String aiKeyPtsResultMeta(int items, int categories);

  /// No description provided for @aiResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Resume Builder'**
  String get aiResumeTitle;

  /// No description provided for @aiResumeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Build a clean, readable resume'**
  String get aiResumeHeroTitle;

  /// No description provided for @aiResumeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draft locally on your device, customize templates, preview live, and export selectable A4 PDFs. AI assistance is optional.'**
  String get aiResumeHeroSubtitle;

  /// No description provided for @aiResumeCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create New Resume'**
  String get aiResumeCreateNew;

  /// No description provided for @aiResumeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get aiResumeCreate;

  /// No description provided for @aiResumeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get aiResumeCancel;

  /// No description provided for @aiResumeSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get aiResumeSave;

  /// No description provided for @aiResumeRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get aiResumeRename;

  /// No description provided for @aiResumeDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get aiResumeDuplicate;

  /// No description provided for @aiResumeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiResumeDelete;

  /// No description provided for @aiResumeTitleField.
  ///
  /// In en, this message translates to:
  /// **'Resume title'**
  String get aiResumeTitleField;

  /// No description provided for @aiResumeTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Software Developer Resume'**
  String get aiResumeTitleHint;

  /// No description provided for @aiResumeMyResumes.
  ///
  /// In en, this message translates to:
  /// **'My resumes'**
  String get aiResumeMyResumes;

  /// No description provided for @aiResumeEmptyList.
  ///
  /// In en, this message translates to:
  /// **'No resumes yet. Tap Create New Resume to get started.'**
  String get aiResumeEmptyList;

  /// No description provided for @aiResumeTabEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get aiResumeTabEdit;

  /// No description provided for @aiResumeTabDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get aiResumeTabDesign;

  /// No description provided for @aiResumeTabExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get aiResumeTabExport;

  /// No description provided for @aiResumePersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get aiResumePersonalInfo;

  /// No description provided for @aiResumeFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get aiResumeFullName;

  /// No description provided for @aiResumeJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Target role / headline'**
  String get aiResumeJobTitle;

  /// No description provided for @aiResumeEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get aiResumeEmail;

  /// No description provided for @aiResumePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get aiResumePhone;

  /// No description provided for @aiResumeLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get aiResumeLocation;

  /// No description provided for @aiResumeLinkedIn.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn URL'**
  String get aiResumeLinkedIn;

  /// No description provided for @aiResumeWebsite.
  ///
  /// In en, this message translates to:
  /// **'Portfolio / Website'**
  String get aiResumeWebsite;

  /// No description provided for @aiResumeSectionSummary.
  ///
  /// In en, this message translates to:
  /// **'Professional summary'**
  String get aiResumeSectionSummary;

  /// No description provided for @aiResumeSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe your background and key strengths...'**
  String get aiResumeSummaryHint;

  /// No description provided for @aiResumeSectionExperience.
  ///
  /// In en, this message translates to:
  /// **'Work experience'**
  String get aiResumeSectionExperience;

  /// No description provided for @aiResumeRole.
  ///
  /// In en, this message translates to:
  /// **'Job title / role'**
  String get aiResumeRole;

  /// No description provided for @aiResumeCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get aiResumeCompany;

  /// No description provided for @aiResumeStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get aiResumeStartDate;

  /// No description provided for @aiResumeEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get aiResumeEndDate;

  /// No description provided for @aiResumeBullets.
  ///
  /// In en, this message translates to:
  /// **'Key responsibilities (one per line)'**
  String get aiResumeBullets;

  /// No description provided for @aiResumeSectionEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get aiResumeSectionEducation;

  /// No description provided for @aiResumeDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree / qualification'**
  String get aiResumeDegree;

  /// No description provided for @aiResumeInstitution.
  ///
  /// In en, this message translates to:
  /// **'School / university'**
  String get aiResumeInstitution;

  /// No description provided for @aiResumeSectionSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get aiResumeSectionSkills;

  /// No description provided for @aiResumeSkillName.
  ///
  /// In en, this message translates to:
  /// **'Skill name'**
  String get aiResumeSkillName;

  /// No description provided for @aiResumeLevelOptional.
  ///
  /// In en, this message translates to:
  /// **'Level (optional)'**
  String get aiResumeLevelOptional;

  /// No description provided for @aiResumeSectionProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get aiResumeSectionProjects;

  /// No description provided for @aiResumeProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Project title'**
  String get aiResumeProjectTitle;

  /// No description provided for @aiResumeProjectDesc.
  ///
  /// In en, this message translates to:
  /// **'Short description'**
  String get aiResumeProjectDesc;

  /// No description provided for @aiResumeSectionCertifications.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get aiResumeSectionCertifications;

  /// No description provided for @aiResumeCertName.
  ///
  /// In en, this message translates to:
  /// **'Certification name'**
  String get aiResumeCertName;

  /// No description provided for @aiResumeIssuer.
  ///
  /// In en, this message translates to:
  /// **'Issuing organization'**
  String get aiResumeIssuer;

  /// No description provided for @aiResumeSectionLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get aiResumeSectionLanguages;

  /// No description provided for @aiResumeLanguageName.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get aiResumeLanguageName;

  /// No description provided for @aiResumeProficiency.
  ///
  /// In en, this message translates to:
  /// **'Proficiency'**
  String get aiResumeProficiency;

  /// No description provided for @aiResumeTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap to edit'**
  String get aiResumeTapToEdit;

  /// No description provided for @aiResumeTapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap to add an entry'**
  String get aiResumeTapToAdd;

  /// No description provided for @aiResumeAiImprove.
  ///
  /// In en, this message translates to:
  /// **'AI assist'**
  String get aiResumeAiImprove;

  /// No description provided for @aiResumeTemplatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get aiResumeTemplatesLabel;

  /// No description provided for @aiResumeTemplateClean.
  ///
  /// In en, this message translates to:
  /// **'Clean Single Column'**
  String get aiResumeTemplateClean;

  /// No description provided for @aiResumeTemplateClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic Minimal'**
  String get aiResumeTemplateClassic;

  /// No description provided for @aiResumeTemplateModern.
  ///
  /// In en, this message translates to:
  /// **'Modern Professional'**
  String get aiResumeTemplateModern;

  /// No description provided for @aiResumeAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get aiResumeAccentColor;

  /// No description provided for @aiResumeFontLabel.
  ///
  /// In en, this message translates to:
  /// **'Font family'**
  String get aiResumeFontLabel;

  /// No description provided for @aiResumeSectionOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Section order & visibility'**
  String get aiResumeSectionOrderLabel;

  /// No description provided for @aiResumeExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export A4 PDF'**
  String get aiResumeExportPdf;

  /// No description provided for @aiResumeExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export resume PDF. Please try again.'**
  String get aiResumeExportFailed;

  /// No description provided for @aiResumeLocalPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your resume drafts are stored locally on this device and are only sent to the server when you explicitly tap AI assist.'**
  String get aiResumeLocalPrivacyNote;

  /// No description provided for @aiCareerUploadPdf.
  ///
  /// In en, this message translates to:
  /// **'Upload Resume PDF'**
  String get aiCareerUploadPdf;

  /// No description provided for @aiCareerOrSelectDraft.
  ///
  /// In en, this message translates to:
  /// **'Or select a Resume Builder draft'**
  String get aiCareerOrSelectDraft;

  /// No description provided for @aiCareerPasteResume.
  ///
  /// In en, this message translates to:
  /// **'Paste resume text'**
  String get aiCareerPasteResume;

  /// No description provided for @aiCareerTargetRoleOptional.
  ///
  /// In en, this message translates to:
  /// **'Target role (optional)'**
  String get aiCareerTargetRoleOptional;

  /// No description provided for @aiCareerResumeInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload a PDF, select a draft, or paste resume text.'**
  String get aiCareerResumeInputRequired;

  /// No description provided for @aiCareerGenericError.
  ///
  /// In en, this message translates to:
  /// **'Request failed. Please try again.'**
  String get aiCareerGenericError;

  /// No description provided for @aiCareerCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard.'**
  String get aiCareerCopied;

  /// No description provided for @aiCareerMockBanner.
  ///
  /// In en, this message translates to:
  /// **'Development mock mode is active (AI_PROVIDER=stub). Output is a preview placeholder.'**
  String get aiCareerMockBanner;

  /// No description provided for @aiCareerStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get aiCareerStartOver;

  /// No description provided for @aiAnalyzerTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Resume Analyzer'**
  String get aiAnalyzerTitle;

  /// No description provided for @aiAnalyzerAction.
  ///
  /// In en, this message translates to:
  /// **'Analyze Resume'**
  String get aiAnalyzerAction;

  /// No description provided for @aiAnalyzerProcessing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing your resume...'**
  String get aiAnalyzerProcessing;

  /// No description provided for @aiAnalyzerStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get aiAnalyzerStrengths;

  /// No description provided for @aiAnalyzerPriorities.
  ///
  /// In en, this message translates to:
  /// **'Priority recommendations'**
  String get aiAnalyzerPriorities;

  /// No description provided for @aiAnalyzerImprovements.
  ///
  /// In en, this message translates to:
  /// **'Improvement opportunities'**
  String get aiAnalyzerImprovements;

  /// No description provided for @aiAnalyzerFormatting.
  ///
  /// In en, this message translates to:
  /// **'Formatting notes'**
  String get aiAnalyzerFormatting;

  /// No description provided for @aiMatcherTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Description Matcher'**
  String get aiMatcherTitle;

  /// No description provided for @aiMatcherJobDescription.
  ///
  /// In en, this message translates to:
  /// **'Job description'**
  String get aiMatcherJobDescription;

  /// No description provided for @aiMatcherJdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a job description.'**
  String get aiMatcherJdRequired;

  /// No description provided for @aiMatcherAction.
  ///
  /// In en, this message translates to:
  /// **'Compare with Job'**
  String get aiMatcherAction;

  /// No description provided for @aiMatcherProcessing.
  ///
  /// In en, this message translates to:
  /// **'Comparing resume and job description...'**
  String get aiMatcherProcessing;

  /// No description provided for @aiMatcherMatchingSkills.
  ///
  /// In en, this message translates to:
  /// **'Matching skills'**
  String get aiMatcherMatchingSkills;

  /// No description provided for @aiMatcherMissingSkills.
  ///
  /// In en, this message translates to:
  /// **'Missing skills'**
  String get aiMatcherMissingSkills;

  /// No description provided for @aiMatcherSupportedKeywords.
  ///
  /// In en, this message translates to:
  /// **'Supported keywords'**
  String get aiMatcherSupportedKeywords;

  /// No description provided for @aiMatcherImprovements.
  ///
  /// In en, this message translates to:
  /// **'Suggested improvements'**
  String get aiMatcherImprovements;

  /// No description provided for @aiMatcherInterviewTopics.
  ///
  /// In en, this message translates to:
  /// **'Interview prep topics'**
  String get aiMatcherInterviewTopics;

  /// No description provided for @aiCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Cover Letter Generator'**
  String get aiCoverTitle;

  /// No description provided for @aiCoverJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Target job title'**
  String get aiCoverJobTitle;

  /// No description provided for @aiCoverCompany.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get aiCoverCompany;

  /// No description provided for @aiCoverFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name, target job title, company, and job description.'**
  String get aiCoverFieldsRequired;

  /// No description provided for @aiCoverToneLabel.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get aiCoverToneLabel;

  /// No description provided for @aiCoverLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get aiCoverLengthLabel;

  /// No description provided for @aiCoverGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate Cover Letter'**
  String get aiCoverGenerateAction;

  /// No description provided for @aiCoverProcessing.
  ///
  /// In en, this message translates to:
  /// **'Drafting cover letter...'**
  String get aiCoverProcessing;

  /// No description provided for @aiCoverRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get aiCoverRegenerate;

  /// No description provided for @aiCoverExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get aiCoverExportPdf;

  /// No description provided for @aiStudyNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Notes Generator'**
  String get aiStudyNotesTitle;

  /// No description provided for @aiStudyNotesProcessing.
  ///
  /// In en, this message translates to:
  /// **'Generating structured study notes...'**
  String get aiStudyNotesProcessing;

  /// No description provided for @aiStudyInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload a PDF, paste text, or enter a topic.'**
  String get aiStudyInputRequired;

  /// No description provided for @aiStudyTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic (optional)'**
  String get aiStudyTopicLabel;

  /// No description provided for @aiStudyPasteLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste study text or notes'**
  String get aiStudyPasteLabel;

  /// No description provided for @aiStudyStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Note style'**
  String get aiStudyStyleLabel;

  /// No description provided for @aiStudyGenerateNotes.
  ///
  /// In en, this message translates to:
  /// **'Generate Notes'**
  String get aiStudyGenerateNotes;

  /// No description provided for @aiStudySavedNotes.
  ///
  /// In en, this message translates to:
  /// **'Saved study notes'**
  String get aiStudySavedNotes;

  /// No description provided for @aiStudySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved locally.'**
  String get aiStudySaved;

  /// No description provided for @aiStudyKeyConcepts.
  ///
  /// In en, this message translates to:
  /// **'Key concepts'**
  String get aiStudyKeyConcepts;

  /// No description provided for @aiStudyDefinitions.
  ///
  /// In en, this message translates to:
  /// **'Definitions'**
  String get aiStudyDefinitions;

  /// No description provided for @aiStudyImportantFacts.
  ///
  /// In en, this message translates to:
  /// **'Important facts'**
  String get aiStudyImportantFacts;

  /// No description provided for @aiStudyExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get aiStudyExamples;

  /// No description provided for @aiStudyChecklist.
  ///
  /// In en, this message translates to:
  /// **'Revision checklist'**
  String get aiStudyChecklist;

  /// No description provided for @aiQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Notes to Quiz'**
  String get aiQuizTitle;

  /// No description provided for @aiQuizProcessing.
  ///
  /// In en, this message translates to:
  /// **'Generating quiz questions...'**
  String get aiQuizProcessing;

  /// No description provided for @aiQuizCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of questions'**
  String get aiQuizCountLabel;

  /// No description provided for @aiQuizDifficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get aiQuizDifficultyLabel;

  /// No description provided for @aiQuizTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Question type'**
  String get aiQuizTypeLabel;

  /// No description provided for @aiQuizFocusOptional.
  ///
  /// In en, this message translates to:
  /// **'Topic focus (optional)'**
  String get aiQuizFocusOptional;

  /// No description provided for @aiQuizGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate Quiz'**
  String get aiQuizGenerateAction;

  /// No description provided for @aiQuizSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Quiz'**
  String get aiQuizSubmit;

  /// No description provided for @aiQuizRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry Quiz'**
  String get aiQuizRetry;

  /// No description provided for @aiFlashTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Flashcard Maker'**
  String get aiFlashTitle;

  /// No description provided for @aiFlashCreateDeck.
  ///
  /// In en, this message translates to:
  /// **'Create Deck'**
  String get aiFlashCreateDeck;

  /// No description provided for @aiFlashDeckTitle.
  ///
  /// In en, this message translates to:
  /// **'Deck title'**
  String get aiFlashDeckTitle;

  /// No description provided for @aiFlashAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add Card'**
  String get aiFlashAddCard;

  /// No description provided for @aiFlashFront.
  ///
  /// In en, this message translates to:
  /// **'Front (term / question)'**
  String get aiFlashFront;

  /// No description provided for @aiFlashBack.
  ///
  /// In en, this message translates to:
  /// **'Back (definition / answer)'**
  String get aiFlashBack;

  /// No description provided for @aiFlashGenerateAi.
  ///
  /// In en, this message translates to:
  /// **'Generate with AI'**
  String get aiFlashGenerateAi;

  /// No description provided for @aiFlashStartStudy.
  ///
  /// In en, this message translates to:
  /// **'Study Deck'**
  String get aiFlashStartStudy;

  /// No description provided for @aiFlashEmptyDeck.
  ///
  /// In en, this message translates to:
  /// **'No cards yet. Add a card manually or generate with AI.'**
  String get aiFlashEmptyDeck;

  /// No description provided for @aiFlashNoDecks.
  ///
  /// In en, this message translates to:
  /// **'No flashcard decks yet.'**
  String get aiFlashNoDecks;

  /// No description provided for @aiFlashTapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap card to flip'**
  String get aiFlashTapToFlip;

  /// No description provided for @aiFlashMarkKnown.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get aiFlashMarkKnown;

  /// No description provided for @aiFlashNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get aiFlashNeedsReview;

  /// No description provided for @aiFlashPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get aiFlashPrevious;

  /// No description provided for @aiFlashNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get aiFlashNext;

  /// No description provided for @aiAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assignment Helper'**
  String get aiAssignTitle;

  /// No description provided for @aiAssignProcessing.
  ///
  /// In en, this message translates to:
  /// **'Preparing guided explanation...'**
  String get aiAssignProcessing;

  /// No description provided for @aiAssignInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload a PDF or enter your assignment question.'**
  String get aiAssignInputRequired;

  /// No description provided for @aiAssignSubjectOptional.
  ///
  /// In en, this message translates to:
  /// **'Subject (optional)'**
  String get aiAssignSubjectOptional;

  /// No description provided for @aiAssignQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Assignment question or prompt'**
  String get aiAssignQuestionLabel;

  /// No description provided for @aiAssignLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Education level'**
  String get aiAssignLevelLabel;

  /// No description provided for @aiAssignModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Assistance mode'**
  String get aiAssignModeLabel;

  /// No description provided for @aiAssignDraftLabel.
  ///
  /// In en, this message translates to:
  /// **'Your draft for review'**
  String get aiAssignDraftLabel;

  /// No description provided for @aiAssignAction.
  ///
  /// In en, this message translates to:
  /// **'Get Guided Help'**
  String get aiAssignAction;

  /// No description provided for @aiAssignHints.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get aiAssignHints;

  /// No description provided for @aiAssignNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Suggested next steps'**
  String get aiAssignNextSteps;

  /// No description provided for @aiSimplifyTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Document Simplifier'**
  String get aiSimplifyTitle;

  /// No description provided for @aiSimplifyProcessing.
  ///
  /// In en, this message translates to:
  /// **'Simplifying document...'**
  String get aiSimplifyProcessing;

  /// No description provided for @aiSimplifyInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload a PDF or paste text to simplify.'**
  String get aiSimplifyInputRequired;

  /// No description provided for @aiSimplifyPasteLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste complex text or clauses'**
  String get aiSimplifyPasteLabel;

  /// No description provided for @aiSimplifyLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Simplification level'**
  String get aiSimplifyLevelLabel;

  /// No description provided for @aiSimplifyAction.
  ///
  /// In en, this message translates to:
  /// **'Simplify Document'**
  String get aiSimplifyAction;

  /// No description provided for @aiSimplifyWarnings.
  ///
  /// In en, this message translates to:
  /// **'Preserved warnings & conditions'**
  String get aiSimplifyWarnings;

  /// No description provided for @aiSimplifyGlossary.
  ///
  /// In en, this message translates to:
  /// **'Glossary'**
  String get aiSimplifyGlossary;

  /// No description provided for @aiTranslateTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Document Translator'**
  String get aiTranslateTitle;

  /// No description provided for @aiTranslateProcessing.
  ///
  /// In en, this message translates to:
  /// **'Translating document...'**
  String get aiTranslateProcessing;

  /// No description provided for @aiTranslateInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload a PDF or enter text to translate.'**
  String get aiTranslateInputRequired;

  /// No description provided for @aiTranslateSourceLang.
  ///
  /// In en, this message translates to:
  /// **'Source language'**
  String get aiTranslateSourceLang;

  /// No description provided for @aiTranslateTargetLang.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get aiTranslateTargetLang;

  /// No description provided for @aiTranslateTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Text to translate'**
  String get aiTranslateTextLabel;

  /// No description provided for @aiTranslateFormality.
  ///
  /// In en, this message translates to:
  /// **'Formality'**
  String get aiTranslateFormality;

  /// No description provided for @aiTranslatePreserveTerms.
  ///
  /// In en, this message translates to:
  /// **'Preserve technical terms'**
  String get aiTranslatePreserveTerms;

  /// No description provided for @aiTranslatePreserveStructure.
  ///
  /// In en, this message translates to:
  /// **'Preserve document structure'**
  String get aiTranslatePreserveStructure;

  /// No description provided for @aiTranslateAction.
  ///
  /// In en, this message translates to:
  /// **'Translate Document'**
  String get aiTranslateAction;

  /// No description provided for @aiMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Meeting Summary'**
  String get aiMeetingTitle;

  /// No description provided for @aiMeetingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Generating meeting minutes...'**
  String get aiMeetingProcessing;

  /// No description provided for @aiMeetingInputRequired.
  ///
  /// In en, this message translates to:
  /// **'Please upload a document or paste a meeting transcript.'**
  String get aiMeetingInputRequired;

  /// No description provided for @aiMeetingTitleField.
  ///
  /// In en, this message translates to:
  /// **'Meeting title'**
  String get aiMeetingTitleField;

  /// No description provided for @aiMeetingDateField.
  ///
  /// In en, this message translates to:
  /// **'Meeting date (optional)'**
  String get aiMeetingDateField;

  /// No description provided for @aiMeetingParticipantsField.
  ///
  /// In en, this message translates to:
  /// **'Participants (optional)'**
  String get aiMeetingParticipantsField;

  /// No description provided for @aiMeetingContextField.
  ///
  /// In en, this message translates to:
  /// **'Context (optional)'**
  String get aiMeetingContextField;

  /// No description provided for @aiMeetingTranscriptLabel.
  ///
  /// In en, this message translates to:
  /// **'Meeting transcript or notes'**
  String get aiMeetingTranscriptLabel;

  /// No description provided for @aiMeetingAction.
  ///
  /// In en, this message translates to:
  /// **'Generate Meeting Summary'**
  String get aiMeetingAction;

  /// No description provided for @aiMeetingTopics.
  ///
  /// In en, this message translates to:
  /// **'Discussion topics'**
  String get aiMeetingTopics;

  /// No description provided for @aiMeetingDecisions.
  ///
  /// In en, this message translates to:
  /// **'Key decisions'**
  String get aiMeetingDecisions;

  /// No description provided for @aiMeetingActions.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get aiMeetingActions;

  /// No description provided for @aiMeetingOpenQuestions.
  ///
  /// In en, this message translates to:
  /// **'Open questions'**
  String get aiMeetingOpenQuestions;

  /// No description provided for @aiMeetingFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-up items'**
  String get aiMeetingFollowUps;

  /// No description provided for @aiInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Invoice Generator'**
  String get aiInvoiceTitle;

  /// No description provided for @aiInvoiceCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create Invoice'**
  String get aiInvoiceCreateNew;

  /// No description provided for @aiInvoiceEmptyList.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet. Tap Create Invoice to begin.'**
  String get aiInvoiceEmptyList;

  /// No description provided for @aiInvoiceSeller.
  ///
  /// In en, this message translates to:
  /// **'Seller information'**
  String get aiInvoiceSeller;

  /// No description provided for @aiInvoiceCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer information'**
  String get aiInvoiceCustomer;

  /// No description provided for @aiInvoiceAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get aiInvoiceAddress;

  /// No description provided for @aiInvoiceGstinOptional.
  ///
  /// In en, this message translates to:
  /// **'GSTIN (optional)'**
  String get aiInvoiceGstinOptional;

  /// No description provided for @aiInvoiceItems.
  ///
  /// In en, this message translates to:
  /// **'Line items'**
  String get aiInvoiceItems;

  /// No description provided for @aiInvoiceAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get aiInvoiceAddItem;

  /// No description provided for @aiInvoiceItemDesc.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get aiInvoiceItemDesc;

  /// No description provided for @aiInvoiceQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get aiInvoiceQty;

  /// No description provided for @aiInvoiceUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get aiInvoiceUnitPrice;

  /// No description provided for @aiInvoiceDiscountPct.
  ///
  /// In en, this message translates to:
  /// **'Discount %'**
  String get aiInvoiceDiscountPct;

  /// No description provided for @aiInvoiceTaxPct.
  ///
  /// In en, this message translates to:
  /// **'Tax %'**
  String get aiInvoiceTaxPct;

  /// No description provided for @aiInvoicePaymentInfo.
  ///
  /// In en, this message translates to:
  /// **'Payment information'**
  String get aiInvoicePaymentInfo;

  /// No description provided for @aiInvoiceNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment & notes'**
  String get aiInvoiceNotesLabel;

  /// No description provided for @aiInvoiceSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get aiInvoiceSubtotal;

  /// No description provided for @aiInvoiceTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get aiInvoiceTax;

  /// No description provided for @aiInvoiceGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get aiInvoiceGrandTotal;

  /// No description provided for @aiInvoiceTemplateClean.
  ///
  /// In en, this message translates to:
  /// **'Clean Business'**
  String get aiInvoiceTemplateClean;

  /// No description provided for @aiInvoiceTemplateMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal Professional'**
  String get aiInvoiceTemplateMinimal;

  /// No description provided for @aiInvoiceExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export Invoice PDF'**
  String get aiInvoiceExportPdf;

  /// No description provided for @aiInvoiceExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export invoice PDF.'**
  String get aiInvoiceExportFailed;

  /// No description provided for @visionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Vision Studio'**
  String get visionTitle;

  /// No description provided for @visionHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Image & OCR Workspace'**
  String get visionHeroTitle;

  /// No description provided for @visionHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Analyze, extract text, enhance photos, and create accessible visuals in one studio.'**
  String get visionHeroSubtitle;

  /// No description provided for @visionEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Analyze images, OCR, enhance photos & more'**
  String get visionEntrySubtitle;

  /// No description provided for @visionSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get visionSelectImage;

  /// No description provided for @visionSelectImageSoon.
  ///
  /// In en, this message translates to:
  /// **'Image analysis workflows will unlock in upcoming Phase 16 updates.'**
  String get visionSelectImageSoon;

  /// No description provided for @visionAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get visionAllCategories;

  /// No description provided for @visionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search vision tools...'**
  String get visionSearchHint;

  /// No description provided for @visionFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured Tools'**
  String get visionFeaturedTitle;

  /// No description provided for @visionCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get visionCategoriesTitle;

  /// No description provided for @visionAllToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'All Planned Tools'**
  String get visionAllToolsTitle;

  /// No description provided for @visionRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get visionRecentTitle;

  /// No description provided for @visionRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent vision activity yet.'**
  String get visionRecentEmpty;

  /// No description provided for @visionCreditsLabel.
  ///
  /// In en, this message translates to:
  /// **'Credits available'**
  String get visionCreditsLabel;

  /// No description provided for @visionCreditsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view credits'**
  String get visionCreditsSignIn;

  /// No description provided for @visionCreditsOffline.
  ///
  /// In en, this message translates to:
  /// **'Credits unavailable offline'**
  String get visionCreditsOffline;

  /// No description provided for @visionComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get visionComingSoon;

  /// No description provided for @visionEstimateLabel.
  ///
  /// In en, this message translates to:
  /// **'Est. credits'**
  String get visionEstimateLabel;

  /// No description provided for @visionNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching tools found.'**
  String get visionNoResults;

  /// No description provided for @visionResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get visionResetFilters;

  /// No description provided for @visionUploadLimits.
  ///
  /// In en, this message translates to:
  /// **'JPEG, PNG, WebP · up to 10 MB · max 4096 px'**
  String get visionUploadLimits;

  /// No description provided for @visionCatIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Image Intelligence'**
  String get visionCatIntelligence;

  /// No description provided for @visionCatOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR & Text Intelligence'**
  String get visionCatOcr;

  /// No description provided for @visionCatBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business & E-commerce'**
  String get visionCatBusiness;

  /// No description provided for @visionCatPhotoStudio.
  ///
  /// In en, this message translates to:
  /// **'AI Photo Studio'**
  String get visionCatPhotoStudio;

  /// No description provided for @visionCatCreative.
  ///
  /// In en, this message translates to:
  /// **'Creative & Accessibility'**
  String get visionCatCreative;

  /// No description provided for @visionToolSceneTitle.
  ///
  /// In en, this message translates to:
  /// **'Scene Explainer'**
  String get visionToolSceneTitle;

  /// No description provided for @visionToolSceneDesc.
  ///
  /// In en, this message translates to:
  /// **'Describe scenes, context, and key visual details.'**
  String get visionToolSceneDesc;

  /// No description provided for @visionToolObjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Object Detector'**
  String get visionToolObjectTitle;

  /// No description provided for @visionToolObjectDesc.
  ///
  /// In en, this message translates to:
  /// **'Identify visible objects and structured labels.'**
  String get visionToolObjectDesc;

  /// No description provided for @visionToolPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Color Palette Extractor'**
  String get visionToolPaletteTitle;

  /// No description provided for @visionToolPaletteDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract dominant color swatches locally.'**
  String get visionToolPaletteDesc;

  /// No description provided for @visionToolQualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Quality Inspector'**
  String get visionToolQualityTitle;

  /// No description provided for @visionToolQualityDesc.
  ///
  /// In en, this message translates to:
  /// **'Check sharpness, lighting, and framing issues.'**
  String get visionToolQualityDesc;

  /// No description provided for @visionToolOcrTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart OCR'**
  String get visionToolOcrTitle;

  /// No description provided for @visionToolOcrDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract printed text accurately in multiple scripts.'**
  String get visionToolOcrDesc;

  /// No description provided for @visionToolHandwritingTitle.
  ///
  /// In en, this message translates to:
  /// **'Handwriting Reader'**
  String get visionToolHandwritingTitle;

  /// No description provided for @visionToolHandwritingDesc.
  ///
  /// In en, this message translates to:
  /// **'Digitize clear handwritten notes and lines.'**
  String get visionToolHandwritingDesc;

  /// No description provided for @visionToolReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt Scanner'**
  String get visionToolReceiptTitle;

  /// No description provided for @visionToolReceiptDesc.
  ///
  /// In en, this message translates to:
  /// **'Capture totals, dates, and merchant details.'**
  String get visionToolReceiptDesc;

  /// No description provided for @visionToolTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Table Extractor'**
  String get visionToolTableTitle;

  /// No description provided for @visionToolTableDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn photographed tables into structured rows.'**
  String get visionToolTableDesc;

  /// No description provided for @visionToolProductEnhanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Photo Enhancer'**
  String get visionToolProductEnhanceTitle;

  /// No description provided for @visionToolProductEnhanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Polish product shots for clean listings.'**
  String get visionToolProductEnhanceDesc;

  /// No description provided for @visionToolProductListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Listing Vision'**
  String get visionToolProductListingTitle;

  /// No description provided for @visionToolProductListingDesc.
  ///
  /// In en, this message translates to:
  /// **'Draft listing attributes from product photos.'**
  String get visionToolProductListingDesc;

  /// No description provided for @visionToolBgRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Background Remover'**
  String get visionToolBgRemoveTitle;

  /// No description provided for @visionToolBgRemoveDesc.
  ///
  /// In en, this message translates to:
  /// **'Isolate foreground subjects cleanly.'**
  String get visionToolBgRemoveDesc;

  /// No description provided for @visionToolBrandCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand Asset Checker'**
  String get visionToolBrandCheckTitle;

  /// No description provided for @visionToolBrandCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Review logo clarity and visual consistency.'**
  String get visionToolBrandCheckDesc;

  /// No description provided for @visionToolPortraitTitle.
  ///
  /// In en, this message translates to:
  /// **'Portrait Retoucher'**
  String get visionToolPortraitTitle;

  /// No description provided for @visionToolPortraitDesc.
  ///
  /// In en, this message translates to:
  /// **'Subtle lighting and clarity refinements.'**
  String get visionToolPortraitDesc;

  /// No description provided for @visionToolLightingTitle.
  ///
  /// In en, this message translates to:
  /// **'Lighting Fixer'**
  String get visionToolLightingTitle;

  /// No description provided for @visionToolLightingDesc.
  ///
  /// In en, this message translates to:
  /// **'Balance shadows, exposure, and contrast.'**
  String get visionToolLightingDesc;

  /// No description provided for @visionToolStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Style Transfer'**
  String get visionToolStyleTitle;

  /// No description provided for @visionToolStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Apply artistic visual styles to photos.'**
  String get visionToolStyleDesc;

  /// No description provided for @visionToolUpscaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Image Upscaler'**
  String get visionToolUpscaleTitle;

  /// No description provided for @visionToolUpscaleDesc.
  ///
  /// In en, this message translates to:
  /// **'Enhance resolution for sharper output.'**
  String get visionToolUpscaleDesc;

  /// No description provided for @visionToolAltTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Alt Text Generator'**
  String get visionToolAltTextTitle;

  /// No description provided for @visionToolAltTextDesc.
  ///
  /// In en, this message translates to:
  /// **'Create concise accessible image descriptions.'**
  String get visionToolAltTextDesc;

  /// No description provided for @visionToolCaptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Image Caption Studio'**
  String get visionToolCaptionTitle;

  /// No description provided for @visionToolCaptionDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate platform-ready visual captions.'**
  String get visionToolCaptionDesc;

  /// No description provided for @visionToolCropAdvisorTitle.
  ///
  /// In en, this message translates to:
  /// **'Social Crop Advisor'**
  String get visionToolCropAdvisorTitle;

  /// No description provided for @visionToolCropAdvisorDesc.
  ///
  /// In en, this message translates to:
  /// **'Suggest balanced crops for social ratios.'**
  String get visionToolCropAdvisorDesc;

  /// No description provided for @visionToolTranslatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Visual Translator'**
  String get visionToolTranslatorTitle;

  /// No description provided for @visionToolTranslatorDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract and translate text from images.'**
  String get visionToolTranslatorDesc;

  /// No description provided for @visionPickGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get visionPickGallery;

  /// No description provided for @visionTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get visionTakePhoto;

  /// No description provided for @visionReplaceImage.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get visionReplaceImage;

  /// No description provided for @visionRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get visionRemoveImage;

  /// No description provided for @visionProcessingImage.
  ///
  /// In en, this message translates to:
  /// **'Preparing image...'**
  String get visionProcessingImage;

  /// No description provided for @visionPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Selected images stay on your device until you start an AI action, which sends the optimized image to the configured AI provider.'**
  String get visionPrivacyNotice;

  /// No description provided for @visionOriginalSize.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get visionOriginalSize;

  /// No description provided for @visionOptimizedSize.
  ///
  /// In en, this message translates to:
  /// **'Optimized'**
  String get visionOptimizedSize;

  /// No description provided for @visionOriginalLabel.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get visionOriginalLabel;

  /// No description provided for @visionResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get visionResultLabel;

  /// No description provided for @visionSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by Side'**
  String get visionSideBySide;

  /// No description provided for @visionBeforeAfterSlider.
  ///
  /// In en, this message translates to:
  /// **'Slider'**
  String get visionBeforeAfterSlider;

  /// No description provided for @visionComparisonSliderLabel.
  ///
  /// In en, this message translates to:
  /// **'Compare original and result image'**
  String get visionComparisonSliderLabel;

  /// No description provided for @visionZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom'**
  String get visionZoomHint;

  /// No description provided for @visionPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you want to analyze or generate...'**
  String get visionPromptHint;

  /// No description provided for @visionLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Output Language'**
  String get visionLanguageLabel;

  /// No description provided for @visionAspectRatioLabel.
  ///
  /// In en, this message translates to:
  /// **'Aspect Ratio'**
  String get visionAspectRatioLabel;

  /// No description provided for @visionRunAction.
  ///
  /// In en, this message translates to:
  /// **'Analyze / Generate'**
  String get visionRunAction;

  /// No description provided for @visionCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get visionCancelAction;

  /// No description provided for @visionDownloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get visionDownloadAction;

  /// No description provided for @visionFollowUpHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a follow-up question about this image...'**
  String get visionFollowUpHint;

  /// No description provided for @visionShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Shortcuts'**
  String get visionShortcutsTitle;

  /// No description provided for @visionHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get visionHistoryTitle;

  /// No description provided for @visionFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get visionFavoritesTitle;

  /// No description provided for @visionHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved vision results yet.'**
  String get visionHistoryEmpty;

  /// No description provided for @visionFavoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Starred vision tools and results will appear here.'**
  String get visionFavoritesEmpty;

  /// No description provided for @visionReceiptDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get visionReceiptDate;

  /// No description provided for @visionReceiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt #'**
  String get visionReceiptNumber;

  /// No description provided for @visionReceiptPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get visionReceiptPayment;

  /// No description provided for @visionReceiptDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get visionReceiptDiscount;

  /// No description provided for @visionExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export & Share'**
  String get visionExportTitle;

  /// No description provided for @visionHistoryDateAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get visionHistoryDateAll;

  /// No description provided for @visionHistoryDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get visionHistoryDateToday;

  /// No description provided for @visionHistoryDateWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get visionHistoryDateWeek;

  /// No description provided for @visionHistoryDateMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get visionHistoryDateMonth;

  /// No description provided for @visionHistoryClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get visionHistoryClearAll;

  /// No description provided for @visionHistoryClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cached Files'**
  String get visionHistoryClearCache;

  /// No description provided for @visionHistoryClearCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Cleared unreferenced cached files.'**
  String get visionHistoryClearCacheDone;

  /// No description provided for @visionHistoryRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Retention Policy'**
  String get visionHistoryRetentionTitle;

  /// No description provided for @visionHistoryRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'Text results: 90 days. Generated & edited images: 30 days. Sensitive OCR & receipts: 7 days (not saved unless requested). Original uploaded images are never retained by default. Favorites stay until removed.'**
  String get visionHistoryRetentionBody;

  /// No description provided for @visionHistoryDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this history item and any unreferenced local files?'**
  String get visionHistoryDeleteConfirm;

  /// No description provided for @visionHistoryClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear all saved Vision Studio history for this account?'**
  String get visionHistoryClearConfirm;

  /// No description provided for @visionHistoryNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No items match your current filters.'**
  String get visionHistoryNoMatches;

  /// No description provided for @visionHistoryStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get visionHistoryStatusCompleted;

  /// No description provided for @visionHistoryStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get visionHistoryStatusFailed;

  /// No description provided for @visionHistoryStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get visionHistoryStatusPending;

  /// No description provided for @visionTypeAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get visionTypeAnalysis;

  /// No description provided for @visionTypeCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get visionTypeCaption;

  /// No description provided for @visionTypeOcr.
  ///
  /// In en, this message translates to:
  /// **'OCR'**
  String get visionTypeOcr;

  /// No description provided for @visionTypeTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get visionTypeTranslation;

  /// No description provided for @visionTypeProduct.
  ///
  /// In en, this message translates to:
  /// **'Product Description'**
  String get visionTypeProduct;

  /// No description provided for @visionTypeReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get visionTypeReceipt;

  /// No description provided for @visionTypeGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated Image'**
  String get visionTypeGenerated;

  /// No description provided for @visionTypeEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited Image'**
  String get visionTypeEdited;

  /// No description provided for @productivityPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning & Goals'**
  String get productivityPlanning;

  /// No description provided for @productivityDailyPlanner.
  ///
  /// In en, this message translates to:
  /// **'Daily Planner'**
  String get productivityDailyPlanner;

  /// No description provided for @productivityWeeklyPlanner.
  ///
  /// In en, this message translates to:
  /// **'Weekly Planner'**
  String get productivityWeeklyPlanner;

  /// No description provided for @productivityGoalPlanner.
  ///
  /// In en, this message translates to:
  /// **'Goal Planner'**
  String get productivityGoalPlanner;

  /// No description provided for @productivityProjectPlanner.
  ///
  /// In en, this message translates to:
  /// **'Project Planner'**
  String get productivityProjectPlanner;

  /// No description provided for @productivityTaskBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Task Breakdown'**
  String get productivityTaskBreakdown;

  /// No description provided for @productivityMeetings.
  ///
  /// In en, this message translates to:
  /// **'Meeting Assistant'**
  String get productivityMeetings;

  /// No description provided for @productivityMeetingAgenda.
  ///
  /// In en, this message translates to:
  /// **'Meeting Agenda'**
  String get productivityMeetingAgenda;

  /// No description provided for @productivityMeetingSummary.
  ///
  /// In en, this message translates to:
  /// **'Meeting Summary'**
  String get productivityMeetingSummary;

  /// No description provided for @productivityActionItemExtractor.
  ///
  /// In en, this message translates to:
  /// **'Action Item Extractor'**
  String get productivityActionItemExtractor;

  /// No description provided for @productivityMeetingFollowupPlanner.
  ///
  /// In en, this message translates to:
  /// **'Meeting Follow-up Planner'**
  String get productivityMeetingFollowupPlanner;

  /// No description provided for @productivityDecisions.
  ///
  /// In en, this message translates to:
  /// **'Decision & Problem Solving'**
  String get productivityDecisions;

  /// No description provided for @productivityDecisionMatrix.
  ///
  /// In en, this message translates to:
  /// **'Decision Matrix'**
  String get productivityDecisionMatrix;

  /// No description provided for @productivityProsConsAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Pros & Cons Analyzer'**
  String get productivityProsConsAnalyzer;

  /// No description provided for @productivitySwotAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'SWOT Analyzer'**
  String get productivitySwotAnalyzer;

  /// No description provided for @productivityRootCauseAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Root Cause Analyzer'**
  String get productivityRootCauseAnalyzer;

  /// No description provided for @productivityExecution.
  ///
  /// In en, this message translates to:
  /// **'Execution & Focus'**
  String get productivityExecution;

  /// No description provided for @productivityPriorityMatrix.
  ///
  /// In en, this message translates to:
  /// **'Priority Matrix'**
  String get productivityPriorityMatrix;

  /// No description provided for @productivityTimeBlockPlanner.
  ///
  /// In en, this message translates to:
  /// **'Time Block Planner'**
  String get productivityTimeBlockPlanner;

  /// No description provided for @productivityFocusSessionPlanner.
  ///
  /// In en, this message translates to:
  /// **'Focus Session Planner'**
  String get productivityFocusSessionPlanner;

  /// No description provided for @productivitySopGenerator.
  ///
  /// In en, this message translates to:
  /// **'SOP Generator'**
  String get productivitySopGenerator;

  /// No description provided for @productivityChecklistGenerator.
  ///
  /// In en, this message translates to:
  /// **'Checklist Generator'**
  String get productivityChecklistGenerator;

  /// No description provided for @productivityWorkflowOptimizer.
  ///
  /// In en, this message translates to:
  /// **'Workflow Optimizer'**
  String get productivityWorkflowOptimizer;

  /// No description provided for @productivityHabitPlanner.
  ///
  /// In en, this message translates to:
  /// **'Habit Planner'**
  String get productivityHabitPlanner;

  /// No description provided for @productivityTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Productivity Lab'**
  String get productivityTitle;

  /// No description provided for @productivityIntro.
  ///
  /// In en, this message translates to:
  /// **'Plan your week, organize meetings and make decisions.'**
  String get productivityIntro;

  /// No description provided for @productivitySoon.
  ///
  /// In en, this message translates to:
  /// **'Tools are in development. Save favorites now. No credits will be used.'**
  String get productivitySoon;

  /// No description provided for @productivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks will appear here.'**
  String get productivityEmpty;

  /// No description provided for @productivityError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this section.'**
  String get productivityError;

  /// No description provided for @productivitySaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save favorites.'**
  String get productivitySaveError;

  /// No description provided for @productivityRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get productivityRecent;

  /// No description provided for @productivityOffline.
  ///
  /// In en, this message translates to:
  /// **'Showing the offline catalog. Connect to refresh availability.'**
  String get productivityOffline;

  /// No description provided for @productivityPin.
  ///
  /// In en, this message translates to:
  /// **'Save to favorites'**
  String get productivityPin;

  /// No description provided for @productivityUnpin.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get productivityUnpin;

  /// No description provided for @planDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get planDate;

  /// No description provided for @planStart.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get planStart;

  /// No description provided for @planEnd.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get planEnd;

  /// No description provided for @planTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks and priorities'**
  String get planTasks;

  /// No description provided for @planPreferences.
  ///
  /// In en, this message translates to:
  /// **'Work or study preferences'**
  String get planPreferences;

  /// No description provided for @planBreakMinutes.
  ///
  /// In en, this message translates to:
  /// **'Break time in minutes'**
  String get planBreakMinutes;

  /// No description provided for @planBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy times'**
  String get planBusy;

  /// No description provided for @planConstraints.
  ///
  /// In en, this message translates to:
  /// **'Constraints'**
  String get planConstraints;

  /// No description provided for @planWeek.
  ///
  /// In en, this message translates to:
  /// **'Week starting'**
  String get planWeek;

  /// No description provided for @planGoals.
  ///
  /// In en, this message translates to:
  /// **'Weekly goals'**
  String get planGoals;

  /// No description provided for @planHours.
  ///
  /// In en, this message translates to:
  /// **'Free hours after commitments · 0 for rest'**
  String get planHours;

  /// No description provided for @planCommitments.
  ///
  /// In en, this message translates to:
  /// **'Existing commitments'**
  String get planCommitments;

  /// No description provided for @planGoal.
  ///
  /// In en, this message translates to:
  /// **'Describe your goal'**
  String get planGoal;

  /// No description provided for @planTarget.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get planTarget;

  /// No description provided for @planProgress.
  ///
  /// In en, this message translates to:
  /// **'Current progress'**
  String get planProgress;

  /// No description provided for @planResources.
  ///
  /// In en, this message translates to:
  /// **'Available resources'**
  String get planResources;

  /// No description provided for @planName.
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get planName;

  /// No description provided for @planObjective.
  ///
  /// In en, this message translates to:
  /// **'Objective'**
  String get planObjective;

  /// No description provided for @planScope.
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get planScope;

  /// No description provided for @planTeam.
  ///
  /// In en, this message translates to:
  /// **'Team size · 1 for solo'**
  String get planTeam;

  /// No description provided for @planDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get planDeadline;

  /// No description provided for @planBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get planBudget;

  /// No description provided for @planDescription.
  ///
  /// In en, this message translates to:
  /// **'Task or feature'**
  String get planDescription;

  /// No description provided for @planGranularity.
  ///
  /// In en, this message translates to:
  /// **'Level of detail'**
  String get planGranularity;

  /// No description provided for @planStack.
  ///
  /// In en, this message translates to:
  /// **'Technology stack'**
  String get planStack;

  /// No description provided for @planCoarse.
  ///
  /// In en, this message translates to:
  /// **'High level'**
  String get planCoarse;

  /// No description provided for @planStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get planStandard;

  /// No description provided for @planFine.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get planFine;

  /// No description provided for @planSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get planSchedule;

  /// No description provided for @planPriorities.
  ///
  /// In en, this message translates to:
  /// **'Priorities'**
  String get planPriorities;

  /// No description provided for @planBreaks.
  ///
  /// In en, this message translates to:
  /// **'Recommended breaks'**
  String get planBreaks;

  /// No description provided for @planWarnings.
  ///
  /// In en, this message translates to:
  /// **'Workload warnings'**
  String get planWarnings;

  /// No description provided for @planChecklist.
  ///
  /// In en, this message translates to:
  /// **'Completion checklist'**
  String get planChecklist;

  /// No description provided for @planDays.
  ///
  /// In en, this message translates to:
  /// **'Seven-day plan'**
  String get planDays;

  /// No description provided for @planMilestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get planMilestones;

  /// No description provided for @planReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get planReview;

  /// No description provided for @planStatement.
  ///
  /// In en, this message translates to:
  /// **'Goal statement'**
  String get planStatement;

  /// No description provided for @planActions.
  ///
  /// In en, this message translates to:
  /// **'Action plan'**
  String get planActions;

  /// No description provided for @planMetrics.
  ///
  /// In en, this message translates to:
  /// **'Success metrics'**
  String get planMetrics;

  /// No description provided for @planMitigation.
  ///
  /// In en, this message translates to:
  /// **'Risks and mitigation'**
  String get planMitigation;

  /// No description provided for @planNextAction.
  ///
  /// In en, this message translates to:
  /// **'First next action'**
  String get planNextAction;

  /// No description provided for @planPhases.
  ///
  /// In en, this message translates to:
  /// **'Project phases'**
  String get planPhases;

  /// No description provided for @planWork.
  ///
  /// In en, this message translates to:
  /// **'Tasks and estimates'**
  String get planWork;

  /// No description provided for @planRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get planRoles;

  /// No description provided for @planRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get planRisks;

  /// No description provided for @planDeliverables.
  ///
  /// In en, this message translates to:
  /// **'Deliverables'**
  String get planDeliverables;

  /// No description provided for @planParent.
  ///
  /// In en, this message translates to:
  /// **'Parent task'**
  String get planParent;

  /// No description provided for @planSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Ordered subtasks'**
  String get planSubtasks;

  /// No description provided for @planDone.
  ///
  /// In en, this message translates to:
  /// **'Definition of done'**
  String get planDone;

  /// No description provided for @planDependsOn.
  ///
  /// In en, this message translates to:
  /// **'Depends on'**
  String get planDependsOn;

  /// No description provided for @planAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Acceptance criteria'**
  String get planAcceptance;

  /// No description provided for @planMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get planMinutes;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit inputs'**
  String get planEdit;

  /// No description provided for @planAgain.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get planAgain;

  /// No description provided for @planOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get planOptional;

  /// No description provided for @planInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check required fields, dates and time limits.'**
  String get planInvalid;

  /// No description provided for @planOverlap.
  ///
  /// In en, this message translates to:
  /// **'Check for overlapping times or insufficient availability.'**
  String get planOverlap;

  /// No description provided for @planFailed.
  ///
  /// In en, this message translates to:
  /// **'No usable result. Check credits and activity before retrying.'**
  String get planFailed;

  /// No description provided for @planDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already processed or price changed. Refresh activity and credits.'**
  String get planDuplicate;

  /// No description provided for @planLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit or request limit reached.'**
  String get planLimit;

  /// No description provided for @planUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Generation unavailable. Refresh to check availability.'**
  String get planUnavailable;

  /// No description provided for @planHistory.
  ///
  /// In en, this message translates to:
  /// **'Saved plans on this device · latest 20'**
  String get planHistory;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved'**
  String get planSaved;

  /// No description provided for @planInfo.
  ///
  /// In en, this message translates to:
  /// **'Review estimates before acting. Each generation uses the displayed credits.'**
  String get planInfo;

  /// No description provided for @planNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get planNone;

  /// No description provided for @planUsed.
  ///
  /// In en, this message translates to:
  /// **'Credits used'**
  String get planUsed;

  /// No description provided for @planRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get planRemaining;

  /// No description provided for @planExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get planExport;

  /// No description provided for @planTooLong.
  ///
  /// In en, this message translates to:
  /// **'Shorten your inputs to fit the server limit.'**
  String get planTooLong;

  /// No description provided for @meetingLabParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants and roles'**
  String get meetingLabParticipants;

  /// No description provided for @meetingLabDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes (5–480)'**
  String get meetingLabDuration;

  /// No description provided for @meetingLabTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get meetingLabTopics;

  /// No description provided for @meetingLabOutcomes.
  ///
  /// In en, this message translates to:
  /// **'Desired outcomes'**
  String get meetingLabOutcomes;

  /// No description provided for @meetingLabMeetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting title'**
  String get meetingLabMeetingTitle;

  /// No description provided for @meetingLabMeetingDate.
  ///
  /// In en, this message translates to:
  /// **'Meeting date'**
  String get meetingLabMeetingDate;

  /// No description provided for @meetingLabAgenda.
  ///
  /// In en, this message translates to:
  /// **'Timed agenda'**
  String get meetingLabAgenda;

  /// No description provided for @meetingLabDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Discussion points'**
  String get meetingLabDiscussion;

  /// No description provided for @meetingLabPreparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get meetingLabPreparation;

  /// No description provided for @meetingLabExpectedDecisions.
  ///
  /// In en, this message translates to:
  /// **'Expected decisions'**
  String get meetingLabExpectedDecisions;

  /// No description provided for @meetingLabClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing actions'**
  String get meetingLabClosing;

  /// No description provided for @meetingLabNotes.
  ///
  /// In en, this message translates to:
  /// **'Meeting notes, transcript or task discussion'**
  String get meetingLabNotes;

  /// No description provided for @meetingLabDetail.
  ///
  /// In en, this message translates to:
  /// **'Summary detail'**
  String get meetingLabDetail;

  /// No description provided for @meetingLabBrief.
  ///
  /// In en, this message translates to:
  /// **'Brief'**
  String get meetingLabBrief;

  /// No description provided for @meetingLabDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get meetingLabDetailed;

  /// No description provided for @meetingLabLanguage.
  ///
  /// In en, this message translates to:
  /// **'Output language'**
  String get meetingLabLanguage;

  /// No description provided for @meetingLabExecutive.
  ///
  /// In en, this message translates to:
  /// **'Executive summary'**
  String get meetingLabExecutive;

  /// No description provided for @meetingLabDecisions.
  ///
  /// In en, this message translates to:
  /// **'Decisions made'**
  String get meetingLabDecisions;

  /// No description provided for @meetingLabQuestions.
  ///
  /// In en, this message translates to:
  /// **'Open questions'**
  String get meetingLabQuestions;

  /// No description provided for @meetingLabActionItems.
  ///
  /// In en, this message translates to:
  /// **'Action items'**
  String get meetingLabActionItems;

  /// No description provided for @meetingLabNextTopics.
  ///
  /// In en, this message translates to:
  /// **'Next meeting topics'**
  String get meetingLabNextTopics;

  /// No description provided for @meetingLabOwner.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get meetingLabOwner;

  /// No description provided for @meetingLabDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get meetingLabDue;

  /// No description provided for @meetingLabPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get meetingLabPriority;

  /// No description provided for @meetingLabHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get meetingLabHigh;

  /// No description provided for @meetingLabMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get meetingLabMedium;

  /// No description provided for @meetingLabLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get meetingLabLow;

  /// No description provided for @meetingLabUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get meetingLabUnknown;

  /// No description provided for @meetingLabEvidence.
  ///
  /// In en, this message translates to:
  /// **'Source excerpt'**
  String get meetingLabEvidence;

  /// No description provided for @meetingLabSummary.
  ///
  /// In en, this message translates to:
  /// **'Meeting summary'**
  String get meetingLabSummary;

  /// No description provided for @meetingLabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Suggested timeline'**
  String get meetingLabTimeline;

  /// No description provided for @meetingLabReminders.
  ///
  /// In en, this message translates to:
  /// **'Suggested reminders'**
  String get meetingLabReminders;

  /// No description provided for @meetingLabPendingDecisions.
  ///
  /// In en, this message translates to:
  /// **'Pending decisions'**
  String get meetingLabPendingDecisions;

  /// No description provided for @meetingLabCheckpoints.
  ///
  /// In en, this message translates to:
  /// **'Review checkpoints'**
  String get meetingLabCheckpoints;

  /// No description provided for @meetingLabPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Generating sends your text to the AI provider. Only submit notes you have permission to share. Remove sensitive details. Inputs are not saved in history. Saved results omit source excerpts. Copy, share and export include visible excerpts.'**
  String get meetingLabPrivacy;

  /// No description provided for @meetingLabReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Check assignments and decisions against the original notes. No messages or calendar events are created.'**
  String get meetingLabReviewNote;

  /// No description provided for @meetingLabSavedMeetings.
  ///
  /// In en, this message translates to:
  /// **'Saved meeting results on this device'**
  String get meetingLabSavedMeetings;

  /// No description provided for @decisionLabAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Alternatives'**
  String get decisionLabAlternatives;

  /// No description provided for @decisionLabCriteria.
  ///
  /// In en, this message translates to:
  /// **'Criteria'**
  String get decisionLabCriteria;

  /// No description provided for @decisionLabWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get decisionLabWeight;

  /// No description provided for @decisionLabScore.
  ///
  /// In en, this message translates to:
  /// **'Your score'**
  String get decisionLabScore;

  /// No description provided for @decisionLabTotal.
  ///
  /// In en, this message translates to:
  /// **'Weighted mean'**
  String get decisionLabTotal;

  /// No description provided for @decisionLabMatrix.
  ///
  /// In en, this message translates to:
  /// **'Comparison matrix'**
  String get decisionLabMatrix;

  /// No description provided for @decisionLabRule.
  ///
  /// In en, this message translates to:
  /// **'Tap a score to edit it. Use 0–10, with 10 best. Weights are 1–100 and default to 1. The weighted mean is the sum of score × weight divided by total weight. Missing scores leave the mean blank.'**
  String get decisionLabRule;

  /// No description provided for @decisionLabManual.
  ///
  /// In en, this message translates to:
  /// **'User ratings only. Local edits update the calculation, not the AI commentary.'**
  String get decisionLabManual;

  /// No description provided for @decisionLabUnique.
  ///
  /// In en, this message translates to:
  /// **'Enter distinct names for all alternatives and criteria.'**
  String get decisionLabUnique;

  /// No description provided for @decisionLabAdvantages.
  ///
  /// In en, this message translates to:
  /// **'Possible advantages'**
  String get decisionLabAdvantages;

  /// No description provided for @decisionLabAssumptions.
  ///
  /// In en, this message translates to:
  /// **'Assumptions to verify'**
  String get decisionLabAssumptions;

  /// No description provided for @decisionLabSituation.
  ///
  /// In en, this message translates to:
  /// **'Decision or situation'**
  String get decisionLabSituation;

  /// No description provided for @decisionLabPros.
  ///
  /// In en, this message translates to:
  /// **'Possible benefits'**
  String get decisionLabPros;

  /// No description provided for @decisionLabCons.
  ///
  /// In en, this message translates to:
  /// **'Possible drawbacks'**
  String get decisionLabCons;

  /// No description provided for @decisionLabShortTerm.
  ///
  /// In en, this message translates to:
  /// **'Short-term implications'**
  String get decisionLabShortTerm;

  /// No description provided for @decisionLabLongTerm.
  ///
  /// In en, this message translates to:
  /// **'Long-term implications'**
  String get decisionLabLongTerm;

  /// No description provided for @decisionLabTradeoffs.
  ///
  /// In en, this message translates to:
  /// **'Trade-offs'**
  String get decisionLabTradeoffs;

  /// No description provided for @decisionLabMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing information'**
  String get decisionLabMissing;

  /// No description provided for @decisionLabSubject.
  ///
  /// In en, this message translates to:
  /// **'Business, product, project or idea'**
  String get decisionLabSubject;

  /// No description provided for @decisionLabStrengths.
  ///
  /// In en, this message translates to:
  /// **'Internal strengths'**
  String get decisionLabStrengths;

  /// No description provided for @decisionLabWeaknesses.
  ///
  /// In en, this message translates to:
  /// **'Internal weaknesses'**
  String get decisionLabWeaknesses;

  /// No description provided for @decisionLabOpportunities.
  ///
  /// In en, this message translates to:
  /// **'External opportunities'**
  String get decisionLabOpportunities;

  /// No description provided for @decisionLabThreats.
  ///
  /// In en, this message translates to:
  /// **'External threats'**
  String get decisionLabThreats;

  /// No description provided for @decisionLabMarket.
  ///
  /// In en, this message translates to:
  /// **'Market context'**
  String get decisionLabMarket;

  /// No description provided for @decisionLabStrategy.
  ///
  /// In en, this message translates to:
  /// **'Strategic actions'**
  String get decisionLabStrategy;

  /// No description provided for @decisionLabSupplied.
  ///
  /// In en, this message translates to:
  /// **'Provided by you'**
  String get decisionLabSupplied;

  /// No description provided for @decisionLabInferred.
  ///
  /// In en, this message translates to:
  /// **'Inferred · verify before use'**
  String get decisionLabInferred;

  /// No description provided for @decisionLabProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem description'**
  String get decisionLabProblem;

  /// No description provided for @decisionLabSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get decisionLabSymptoms;

  /// No description provided for @decisionLabFacts.
  ///
  /// In en, this message translates to:
  /// **'Facts supplied by you'**
  String get decisionLabFacts;

  /// No description provided for @decisionLabIncident.
  ///
  /// In en, this message translates to:
  /// **'Incident timeline'**
  String get decisionLabIncident;

  /// No description provided for @decisionLabFactors.
  ///
  /// In en, this message translates to:
  /// **'Possible contributing factors'**
  String get decisionLabFactors;

  /// No description provided for @decisionLabProblemStatement.
  ///
  /// In en, this message translates to:
  /// **'Problem statement'**
  String get decisionLabProblemStatement;

  /// No description provided for @decisionLabWhys.
  ///
  /// In en, this message translates to:
  /// **'Five Whys · hypotheses'**
  String get decisionLabWhys;

  /// No description provided for @decisionLabHypotheses.
  ///
  /// In en, this message translates to:
  /// **'Possible causes · unconfirmed'**
  String get decisionLabHypotheses;

  /// No description provided for @decisionLabGaps.
  ///
  /// In en, this message translates to:
  /// **'Evidence gaps'**
  String get decisionLabGaps;

  /// No description provided for @decisionLabCorrective.
  ///
  /// In en, this message translates to:
  /// **'Corrective actions'**
  String get decisionLabCorrective;

  /// No description provided for @decisionLabPreventive.
  ///
  /// In en, this message translates to:
  /// **'Preventive actions'**
  String get decisionLabPreventive;

  /// No description provided for @decisionLabSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested next step'**
  String get decisionLabSuggested;

  /// No description provided for @decisionLabNotice.
  ///
  /// In en, this message translates to:
  /// **'Decision support only. These suggestions are uncertain and are not professional advice. No external research was performed.'**
  String get decisionLabNotice;

  /// No description provided for @decisionLabEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited locally'**
  String get decisionLabEdited;

  /// No description provided for @decisionLabEditResult.
  ///
  /// In en, this message translates to:
  /// **'Edit result'**
  String get decisionLabEditResult;

  /// No description provided for @decisionLabSavedResults.
  ///
  /// In en, this message translates to:
  /// **'Saved analyses on this device'**
  String get decisionLabSavedResults;

  /// No description provided for @decisionLabSavedAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis saved'**
  String get decisionLabSavedAnalysis;

  /// No description provided for @decisionLabAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get decisionLabAdd;

  /// No description provided for @decisionLabRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get decisionLabRemove;

  /// No description provided for @decisionLabClear.
  ///
  /// In en, this message translates to:
  /// **'Clear score'**
  String get decisionLabClear;

  /// No description provided for @executionTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get executionTask;

  /// No description provided for @executionImportance.
  ///
  /// In en, this message translates to:
  /// **'Importance'**
  String get executionImportance;

  /// No description provided for @executionEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort in minutes'**
  String get executionEffort;

  /// No description provided for @executionDoNow.
  ///
  /// In en, this message translates to:
  /// **'Urgent and important'**
  String get executionDoNow;

  /// No description provided for @executionPlanLater.
  ///
  /// In en, this message translates to:
  /// **'Important, not urgent'**
  String get executionPlanLater;

  /// No description provided for @executionDelegate.
  ///
  /// In en, this message translates to:
  /// **'Urgent, lower value'**
  String get executionDelegate;

  /// No description provided for @executionDefer.
  ///
  /// In en, this message translates to:
  /// **'Defer or eliminate'**
  String get executionDefer;

  /// No description provided for @executionRanked.
  ///
  /// In en, this message translates to:
  /// **'Ranked next actions'**
  String get executionRanked;

  /// No description provided for @executionMove.
  ///
  /// In en, this message translates to:
  /// **'Move task'**
  String get executionMove;

  /// No description provided for @executionUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get executionUp;

  /// No description provided for @executionDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get executionDown;

  /// No description provided for @executionEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy and focus preferences'**
  String get executionEnergy;

  /// No description provided for @executionBlocks.
  ///
  /// In en, this message translates to:
  /// **'Time blocks'**
  String get executionBlocks;

  /// No description provided for @executionPause.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get executionPause;

  /// No description provided for @executionFocusBlock.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get executionFocusBlock;

  /// No description provided for @executionWorkBlock.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get executionWorkBlock;

  /// No description provided for @executionOverflow.
  ///
  /// In en, this message translates to:
  /// **'Options for unfinished work'**
  String get executionOverflow;

  /// No description provided for @executionDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Available minutes (5–480)'**
  String get executionDurationMinutes;

  /// No description provided for @executionFocusMinutes.
  ///
  /// In en, this message translates to:
  /// **'Focus interval in minutes (5–180)'**
  String get executionFocusMinutes;

  /// No description provided for @executionRestMinutes.
  ///
  /// In en, this message translates to:
  /// **'Break in minutes (0–60)'**
  String get executionRestMinutes;

  /// No description provided for @executionIntervals.
  ///
  /// In en, this message translates to:
  /// **'Session timeline'**
  String get executionIntervals;

  /// No description provided for @executionDistractions.
  ///
  /// In en, this message translates to:
  /// **'Managing distractions'**
  String get executionDistractions;

  /// No description provided for @executionCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion criteria'**
  String get executionCompletion;

  /// No description provided for @executionProcess.
  ///
  /// In en, this message translates to:
  /// **'Process name'**
  String get executionProcess;

  /// No description provided for @executionRole.
  ///
  /// In en, this message translates to:
  /// **'Responsible role'**
  String get executionRole;

  /// No description provided for @executionResourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Tools or resources'**
  String get executionResourcesLabel;

  /// No description provided for @executionProcessNotes.
  ///
  /// In en, this message translates to:
  /// **'Existing process notes'**
  String get executionProcessNotes;

  /// No description provided for @executionPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get executionPurpose;

  /// No description provided for @executionPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get executionPrerequisites;

  /// No description provided for @executionProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get executionProcedure;

  /// No description provided for @executionQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality checks'**
  String get executionQuality;

  /// No description provided for @executionExceptions.
  ///
  /// In en, this message translates to:
  /// **'Handling exceptions'**
  String get executionExceptions;

  /// No description provided for @executionChecklistType.
  ///
  /// In en, this message translates to:
  /// **'Checklist type'**
  String get executionChecklistType;

  /// No description provided for @executionDetailLabel.
  ///
  /// In en, this message translates to:
  /// **'Level of detail'**
  String get executionDetailLabel;

  /// No description provided for @executionContext.
  ///
  /// In en, this message translates to:
  /// **'Additional context'**
  String get executionContext;

  /// No description provided for @executionGroups.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get executionGroups;

  /// No description provided for @executionRequiredItem.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get executionRequiredItem;

  /// No description provided for @executionLocal.
  ///
  /// In en, this message translates to:
  /// **'Edits and checkmarks are free. Save to keep changes on this device.'**
  String get executionLocal;

  /// No description provided for @executionSessions.
  ///
  /// In en, this message translates to:
  /// **'The last interval may be shorter to fit the available time.'**
  String get executionSessions;

  /// No description provided for @executionPolicy.
  ///
  /// In en, this message translates to:
  /// **'Draft only. Verify local procedures and policies before adoption.'**
  String get executionPolicy;

  /// No description provided for @executionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get executionSaved;

  /// No description provided for @executionBreakTotal.
  ///
  /// In en, this message translates to:
  /// **'Total break minutes (0–720)'**
  String get executionBreakTotal;

  /// No description provided for @executionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Existing commitments'**
  String get executionBlocked;

  /// No description provided for @executionTaskList.
  ///
  /// In en, this message translates to:
  /// **'Tasks to schedule'**
  String get executionTaskList;

  /// No description provided for @executionRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number in range.'**
  String get executionRange;

  /// No description provided for @labWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Current workflow'**
  String get labWorkflow;

  /// No description provided for @labDependencies.
  ///
  /// In en, this message translates to:
  /// **'Steps and dependencies'**
  String get labDependencies;

  /// No description provided for @labBottlenecks.
  ///
  /// In en, this message translates to:
  /// **'Where work slows down'**
  String get labBottlenecks;

  /// No description provided for @labOutcome.
  ///
  /// In en, this message translates to:
  /// **'Desired outcome'**
  String get labOutcome;

  /// No description provided for @labLimits.
  ///
  /// In en, this message translates to:
  /// **'Time and cost constraints'**
  String get labLimits;

  /// No description provided for @labOverview.
  ///
  /// In en, this message translates to:
  /// **'Current workflow summary'**
  String get labOverview;

  /// No description provided for @labObstacles.
  ///
  /// In en, this message translates to:
  /// **'Identified bottlenecks'**
  String get labObstacles;

  /// No description provided for @labRedundant.
  ///
  /// In en, this message translates to:
  /// **'Potentially redundant steps'**
  String get labRedundant;

  /// No description provided for @labOptimized.
  ///
  /// In en, this message translates to:
  /// **'Suggested workflow'**
  String get labOptimized;

  /// No description provided for @labImplementation.
  ///
  /// In en, this message translates to:
  /// **'Implementation plan'**
  String get labImplementation;

  /// No description provided for @labEstimates.
  ///
  /// In en, this message translates to:
  /// **'Estimated benefits · not guaranteed'**
  String get labEstimates;

  /// No description provided for @labManualActions.
  ///
  /// In en, this message translates to:
  /// **'Manual next actions'**
  String get labManualActions;

  /// No description provided for @labDays.
  ///
  /// In en, this message translates to:
  /// **'Available days'**
  String get labDays;

  /// No description provided for @labAvailableMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes per selected day (1–720)'**
  String get labAvailableMinutes;

  /// No description provided for @labPreferred.
  ///
  /// In en, this message translates to:
  /// **'Preferred schedule'**
  String get labPreferred;

  /// No description provided for @labRoutine.
  ///
  /// In en, this message translates to:
  /// **'Existing routine'**
  String get labRoutine;

  /// No description provided for @labStartingAction.
  ///
  /// In en, this message translates to:
  /// **'Small first step'**
  String get labStartingAction;

  /// No description provided for @labHabitSchedule.
  ///
  /// In en, this message translates to:
  /// **'Suggested habit schedule'**
  String get labHabitSchedule;

  /// No description provided for @labProgression.
  ///
  /// In en, this message translates to:
  /// **'Flexible weekly progression'**
  String get labProgression;

  /// No description provided for @labHabitChecks.
  ///
  /// In en, this message translates to:
  /// **'Completion checklist'**
  String get labHabitChecks;

  /// No description provided for @labRecovery.
  ///
  /// In en, this message translates to:
  /// **'After a missed day'**
  String get labRecovery;

  /// No description provided for @labChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Select at least one day.'**
  String get labChooseDay;

  /// No description provided for @labWeekNumber.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get labWeekNumber;

  /// No description provided for @labLog.
  ///
  /// In en, this message translates to:
  /// **'Local completion log'**
  String get labLog;

  /// No description provided for @labMark.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get labMark;

  /// No description provided for @labUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo completion'**
  String get labUndo;

  /// No description provided for @labGentle.
  ///
  /// In en, this message translates to:
  /// **'Resume whenever you’re ready. Reminders are suggestions only.'**
  String get labGentle;

  /// No description provided for @labManualOnly.
  ///
  /// In en, this message translates to:
  /// **'Suggestions only. No external actions are performed.'**
  String get labManualOnly;

  /// No description provided for @labSavedTools.
  ///
  /// In en, this message translates to:
  /// **'Saved results on this device'**
  String get labSavedTools;

  /// No description provided for @labUiDailyPlanner.
  ///
  /// In en, this message translates to:
  /// **'Fit tasks and breaks around your commitments.'**
  String get labUiDailyPlanner;

  /// No description provided for @labUiWeeklyPlanner.
  ///
  /// In en, this message translates to:
  /// **'Balance goals, commitments and rest across seven days.'**
  String get labUiWeeklyPlanner;

  /// No description provided for @labUiGoalPlanner.
  ///
  /// In en, this message translates to:
  /// **'Turn a goal into milestones and a first step.'**
  String get labUiGoalPlanner;

  /// No description provided for @labUiProjectPlanner.
  ///
  /// In en, this message translates to:
  /// **'Map phases, responsibilities and effort for your team.'**
  String get labUiProjectPlanner;

  /// No description provided for @labUiTaskBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Split a task into steps with dependencies and acceptance criteria.'**
  String get labUiTaskBreakdown;

  /// No description provided for @labUiMeetingAgenda.
  ///
  /// In en, this message translates to:
  /// **'Allocate time for discussion, decisions and closing actions.'**
  String get labUiMeetingAgenda;

  /// No description provided for @labUiMeetingSummary.
  ///
  /// In en, this message translates to:
  /// **'Find decisions, open questions and actions in your notes.'**
  String get labUiMeetingSummary;

  /// No description provided for @labUiActionItemExtractor.
  ///
  /// In en, this message translates to:
  /// **'Identify tasks and any stated owners or deadlines.'**
  String get labUiActionItemExtractor;

  /// No description provided for @labUiMeetingFollowupPlanner.
  ///
  /// In en, this message translates to:
  /// **'Plan follow-ups and review points without sending messages.'**
  String get labUiMeetingFollowupPlanner;

  /// No description provided for @labUiDecisionMatrix.
  ///
  /// In en, this message translates to:
  /// **'Compare alternatives using your criteria, scores and weights.'**
  String get labUiDecisionMatrix;

  /// No description provided for @labUiProsConsAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Explore trade-offs and short- and long-term effects.'**
  String get labUiProsConsAnalyzer;

  /// No description provided for @labUiSwotAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Separate known factors from assumptions in four areas.'**
  String get labUiSwotAnalyzer;

  /// No description provided for @labUiRootCauseAnalyzer.
  ///
  /// In en, this message translates to:
  /// **'Explore five whys and the evidence you still need.'**
  String get labUiRootCauseAnalyzer;

  /// No description provided for @labUiPriorityMatrix.
  ///
  /// In en, this message translates to:
  /// **'Sort tasks by urgency and importance, then rank them.'**
  String get labUiPriorityMatrix;

  /// No description provided for @labUiTimeBlockPlanner.
  ///
  /// In en, this message translates to:
  /// **'Reserve time for focused work, breaks and commitments.'**
  String get labUiTimeBlockPlanner;

  /// No description provided for @labUiFocusSessionPlanner.
  ///
  /// In en, this message translates to:
  /// **'Divide the time you have into work and rest intervals.'**
  String get labUiFocusSessionPlanner;

  /// No description provided for @labUiSopGenerator.
  ///
  /// In en, this message translates to:
  /// **'Draft a procedure with checks and exception handling.'**
  String get labUiSopGenerator;

  /// No description provided for @labUiChecklistGenerator.
  ///
  /// In en, this message translates to:
  /// **'Group required and optional items and track completion.'**
  String get labUiChecklistGenerator;

  /// No description provided for @labUiWorkflowOptimizer.
  ///
  /// In en, this message translates to:
  /// **'Find bottlenecks and plan practical changes.'**
  String get labUiWorkflowOptimizer;

  /// No description provided for @labUiHabitPlanner.
  ///
  /// In en, this message translates to:
  /// **'Start small with a flexible routine and a local log.'**
  String get labUiHabitPlanner;

  /// No description provided for @labUiAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get labUiAdvanced;

  /// No description provided for @labUiSaved.
  ///
  /// In en, this message translates to:
  /// **'Recent saved plans'**
  String get labUiSaved;

  /// No description provided for @labUiEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save a result to reopen it here.'**
  String get labUiEmpty;

  /// No description provided for @labUiLoading.
  ///
  /// In en, this message translates to:
  /// **'Generating your result…'**
  String get labUiLoading;

  /// No description provided for @labUiRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh tools and credits'**
  String get labUiRefresh;

  /// No description provided for @labUiClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get labUiClear;

  /// No description provided for @labUiInputs.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get labUiInputs;

  /// No description provided for @labUiResult.
  ///
  /// In en, this message translates to:
  /// **'Your result'**
  String get labUiResult;

  /// No description provided for @labUiBack.
  ///
  /// In en, this message translates to:
  /// **'Back to results'**
  String get labUiBack;

  /// No description provided for @labUiNoAction.
  ///
  /// In en, this message translates to:
  /// **'No action items were identified in these notes.'**
  String get labUiNoAction;

  /// No description provided for @labUiEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get labUiEn;

  /// No description provided for @labUiBn.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get labUiBn;

  /// No description provided for @labUiHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get labUiHi;

  /// No description provided for @labUiSubmit.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get labUiSubmit;

  /// No description provided for @labUiCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields.'**
  String get labUiCheck;

  /// No description provided for @labUiCopied.
  ///
  /// In en, this message translates to:
  /// **'Result copied'**
  String get labUiCopied;

  /// No description provided for @labUiSaveBefore.
  ///
  /// In en, this message translates to:
  /// **'Save edits before generating a new result.'**
  String get labUiSaveBefore;

  /// No description provided for @labUiCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare scores'**
  String get labUiCompare;

  /// No description provided for @labStoreFind.
  ///
  /// In en, this message translates to:
  /// **'Search titles and content'**
  String get labStoreFind;

  /// No description provided for @labStoreTools.
  ///
  /// In en, this message translates to:
  /// **'All tools'**
  String get labStoreTools;

  /// No description provided for @labStoreOld.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get labStoreOld;

  /// No description provided for @labStoreNew.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get labStoreNew;

  /// No description provided for @labStoreClear.
  ///
  /// In en, this message translates to:
  /// **'Delete all saved plans and their favorites for this account on this device? Drafts and server activity will remain.'**
  String get labStoreClear;

  /// No description provided for @labStoreDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this saved plan?'**
  String get labStoreDelete;

  /// No description provided for @labStoreSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save planning draft'**
  String get labStoreSaveDraft;

  /// No description provided for @labStoreRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore draft'**
  String get labStoreRestore;

  /// No description provided for @labStoreRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get labStoreRemove;

  /// No description provided for @labStoreDraftHint.
  ///
  /// In en, this message translates to:
  /// **'Save these inputs in secure storage on this device? This replaces the previous draft for this tool.'**
  String get labStoreDraftHint;

  /// No description provided for @labStoreReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace the current input?'**
  String get labStoreReplace;

  /// No description provided for @labStoreDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device.'**
  String get labStoreDraftSaved;

  /// No description provided for @labStoreDocs.
  ///
  /// In en, this message translates to:
  /// **'Paste copied Document Lab meeting notes'**
  String get labStoreDocs;

  /// No description provided for @labStoreWriting.
  ///
  /// In en, this message translates to:
  /// **'Paste copied Writing Lab text'**
  String get labStoreWriting;

  /// No description provided for @labStoreVision.
  ///
  /// In en, this message translates to:
  /// **'Paste copied Vision Studio OCR text'**
  String get labStoreVision;

  /// No description provided for @labStoreReview.
  ///
  /// In en, this message translates to:
  /// **'Review before generating. Only Generate sends this text to the provider.'**
  String get labStoreReview;

  /// No description provided for @labStorePasteError.
  ///
  /// In en, this message translates to:
  /// **'Copy plain text within the field limit and try again.'**
  String get labStorePasteError;

  /// No description provided for @labStoreLocal.
  ///
  /// In en, this message translates to:
  /// **'Save to keep changes on this device. The latest 20 saved plans are retained, including favorites.'**
  String get labStoreLocal;

  /// No description provided for @labStoreStar.
  ///
  /// In en, this message translates to:
  /// **'Favorite plan'**
  String get labStoreStar;

  /// No description provided for @labStoreUnstar.
  ///
  /// In en, this message translates to:
  /// **'Remove plan from favorites'**
  String get labStoreUnstar;

  /// No description provided for @labStoreOriginal.
  ///
  /// In en, this message translates to:
  /// **'Generated result'**
  String get labStoreOriginal;

  /// No description provided for @labStoreStorage.
  ///
  /// In en, this message translates to:
  /// **'Secure storage unavailable or unreadable. No new result was saved.'**
  String get labStoreStorage;

  /// No description provided for @labStoreEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get labStoreEdit;

  /// No description provided for @labInputSize.
  ///
  /// In en, this message translates to:
  /// **'Shorten the input. The limit including field names and formatting is {limit} characters.'**
  String labInputSize(int limit);

  /// No description provided for @labFieldSize.
  ///
  /// In en, this message translates to:
  /// **'Use at most {limit} characters in this field.'**
  String labFieldSize(int limit);

  /// No description provided for @labTaskLines.
  ///
  /// In en, this message translates to:
  /// **'Use at most {limit} nonempty task lines.'**
  String labTaskLines(int limit);

  /// No description provided for @labDateRange.
  ///
  /// In en, this message translates to:
  /// **'Choose a planning date within {limit} days of today (UTC).'**
  String labDateRange(int limit);

  /// No description provided for @exploreToolsHeading.
  ///
  /// In en, this message translates to:
  /// **'Explore Tools'**
  String get exploreToolsHeading;

  /// No description provided for @quickAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccessTitle;

  /// No description provided for @categoryDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Category Details'**
  String get categoryDetailsTitle;

  /// No description provided for @availableToolsCount.
  ///
  /// In en, this message translates to:
  /// **'Available Tools'**
  String get availableToolsCount;

  /// No description provided for @categoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This category is unavailable or has no tools.'**
  String get categoryNotFound;

  /// No description provided for @aiLabsTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Labs'**
  String get aiLabsTitle;

  /// No description provided for @toolUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This tool is no longer available.'**
  String get toolUnavailableMessage;

  /// No description provided for @monetizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium & AI Credits'**
  String get monetizationTitle;

  /// No description provided for @monetizationFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free Plan'**
  String get monetizationFreePlan;

  /// No description provided for @monetizationPremiumPlan.
  ///
  /// In en, this message translates to:
  /// **'TechHub+ Premium'**
  String get monetizationPremiumPlan;

  /// No description provided for @monetizationInternalTester.
  ///
  /// In en, this message translates to:
  /// **'Internal Tester'**
  String get monetizationInternalTester;

  /// No description provided for @monetizationFreeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade for Premium tools or buy AI credits anytime.'**
  String get monetizationFreeSubtitle;

  /// No description provided for @monetizationPremiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Premium tools and monthly AI credits active.'**
  String get monetizationPremiumSubtitle;

  /// No description provided for @monetizationTesterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Server-verified tester access active.'**
  String get monetizationTesterSubtitle;

  /// No description provided for @monetizationAvailableCreditsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} AI credits available'**
  String monetizationAvailableCreditsLabel(int count);

  /// No description provided for @monetizationPremiumPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium Plans'**
  String get monetizationPremiumPlansTitle;

  /// No description provided for @monetizationPremiumPlansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly & yearly Google Play subscriptions'**
  String get monetizationPremiumPlansSubtitle;

  /// No description provided for @monetizationBuyCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy AI Credits'**
  String get monetizationBuyCreditsTitle;

  /// No description provided for @monetizationBuyCreditsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One-time packs — no subscription required'**
  String get monetizationBuyCreditsSubtitle;

  /// No description provided for @monetizationCreditHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit Usage History'**
  String get monetizationCreditHistoryTitle;

  /// No description provided for @monetizationCreditHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View grants, AI usage, and refunds'**
  String get monetizationCreditHistorySubtitle;

  /// No description provided for @monetizationPurchaseHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase History'**
  String get monetizationPurchaseHistoryTitle;

  /// No description provided for @monetizationPurchaseHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View your AI credit recharge purchases'**
  String get monetizationPurchaseHistorySubtitle;

  /// No description provided for @monetizationManageSubscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Subscription'**
  String get monetizationManageSubscriptionTitle;

  /// No description provided for @monetizationManageSubscriptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play subscription settings'**
  String get monetizationManageSubscriptionSubtitle;

  /// No description provided for @monetizationNoCreditTransactions.
  ///
  /// In en, this message translates to:
  /// **'No credit transactions yet.'**
  String get monetizationNoCreditTransactions;

  /// No description provided for @monetizationNoPurchases.
  ///
  /// In en, this message translates to:
  /// **'No AI credit purchases yet.'**
  String get monetizationNoPurchases;

  /// No description provided for @monetizationUnableToLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Unable to load history right now.'**
  String get monetizationUnableToLoadHistory;

  /// No description provided for @monetizationTxDailyReset.
  ///
  /// In en, this message translates to:
  /// **'Daily Free Credits'**
  String get monetizationTxDailyReset;

  /// No description provided for @monetizationTxGrant.
  ///
  /// In en, this message translates to:
  /// **'Credit Grant'**
  String get monetizationTxGrant;

  /// No description provided for @monetizationTxReserved.
  ///
  /// In en, this message translates to:
  /// **'AI Credit Reserved'**
  String get monetizationTxReserved;

  /// No description provided for @monetizationTxUsed.
  ///
  /// In en, this message translates to:
  /// **'AI Credit Used'**
  String get monetizationTxUsed;

  /// No description provided for @monetizationTxRefund.
  ///
  /// In en, this message translates to:
  /// **'Credit Refund'**
  String get monetizationTxRefund;

  /// No description provided for @monetizationTxExpired.
  ///
  /// In en, this message translates to:
  /// **'Credits Expired'**
  String get monetizationTxExpired;

  /// No description provided for @monetizationTxActivity.
  ///
  /// In en, this message translates to:
  /// **'Credit Activity'**
  String get monetizationTxActivity;

  /// No description provided for @monetizationStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get monetizationStatusCompleted;

  /// No description provided for @monetizationStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get monetizationStatusPending;

  /// No description provided for @monetizationStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing (Pending Completion)'**
  String get monetizationStatusProcessing;

  /// No description provided for @monetizationStatusCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get monetizationStatusCanceled;

  /// No description provided for @monetizationStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Refunded / Revoked'**
  String get monetizationStatusRevoked;

  /// No description provided for @adsWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch Ad'**
  String get adsWatchAd;

  /// No description provided for @adsEarnBonusCredits.
  ///
  /// In en, this message translates to:
  /// **'Earn Bonus AI Credits'**
  String get adsEarnBonusCredits;

  /// No description provided for @adsRewardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Rewarded video ads are currently unavailable.'**
  String get adsRewardUnavailable;

  /// No description provided for @adsRewardOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Watch an optional video ad (verified server-side).'**
  String get adsRewardOptionalHint;

  /// No description provided for @adsRewardVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Verifying your reward with the server…'**
  String get adsRewardVerificationPending;

  /// No description provided for @adsRewardCredited.
  ///
  /// In en, this message translates to:
  /// **'Bonus AI credits added.'**
  String get adsRewardCredited;

  /// No description provided for @adsRewardDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily reward limit reached.'**
  String get adsRewardDailyLimit;

  /// No description provided for @adsRewardExpired.
  ///
  /// In en, this message translates to:
  /// **'Reward attempt expired.'**
  String get adsRewardExpired;

  /// No description provided for @adsPrivacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Privacy Options'**
  String get adsPrivacyOptions;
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
      <String>['bn', 'en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
